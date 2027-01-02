"""Bake one solid display sculpt in the studio's arbitrary art coordinates."""
import json
import os
from pathlib import Path
import struct

os.environ["VTK_SMP_MAX_THREADS"] = "1"
import numpy as np
from PIL import Image, ImageDraw
from scipy import ndimage
from scipy.interpolate import CubicSpline
from vtkmodules.util.numpy_support import numpy_to_vtk, vtk_to_numpy
from vtkmodules.vtkCommonDataModel import vtkImageData
from vtkmodules.vtkFiltersCore import vtkFlyingEdges3D, vtkQuadricDecimation

# Artist's silhouettes, sampled as masks. The two strokes fuse into one skin.
BODY = [
    (-3.26,1.345),(-3.2,1.37),(-3.04,1.37),(-2.8,1.37),(-2,1.37),(-.8,1.37),(.6,1.37),
    (1.7,1.37),(2.8,1.37),(3.06,1.37),(3.2,1.37),(3.38,1.34),(3.44,1.23),
    (3.4,1.14),(3.15,1.08),(2.87,.98),(2.68,.8),(2.62,.55),
    (2.68,.22),(2.9,-.42),(3.13,-1.02),(3.33,-1.59),
    (3.46,-2.07),(3.49,-2.36),(3.43,-2.50),(3.22,-2.54),
    (2.72,-2.58),(1.92,-2.63),(1.67,-2.63),(1.58,-2.58),
    (1.55,-2.36),(1.47,-2.11),(1.35,-1.93),(1.25,-1.86),
    (1.22,-1.78),(1.23,-1.62),(1.17,-1.43),(1.06,-1.30),
    (.98,-1.24),(.95,-1.15),(.96,-.98),(.88,-.76),(.74,-.61),
    (.68,-.54),(.69,-.40),(.65,-.22),(.54,.12),(.48,.52),
    (.37,.73),(.12,.82),(-.62,.845),(-1.47,.835),(-2.38,.82),
    (-2.99,.82),(-3.19,.86),(-3.29,.97),(-3.31,1.21),(-3.30,1.30)]
LOOP = [
    (-1.43,1.12),(-1.25,1.14),(-1.25,.82),(-1.28,.36),(-1.23,.04),
    (-1.09,-.105),(-.83,-.15),(-.26,-.156),(.10,-.13),(.35,-.045),
    (.49,.14),(.47,.58),(.4,.79),(.73,.65),(.87,.10),
    (.84,-.24),(.58,-.30),(.22,-.399),(-.20,-.39),(-.83,-.38),
    (-1.12,-.394),(-1.33,-.432),(-1.46,-.4),(-1.45,-.23),
    (-1.42,.1),(-1.43,.48),(-1.45,.86)]
STEP = .016
ORIGIN = np.array([-3.6,-2.8,-.64])
NX, NY, NZ = 456, 276, 81


def mask(points):
    # Supersampling prevents facets where a contour runs nearly parallel to the grid.
    p = np.asarray(points+[points[0]])
    t = np.r_[0., np.cumsum(np.linalg.norm(np.diff(p, axis=0),axis=1))]
    poly = CubicSpline(t,p,bc_type="periodic")(np.arange(0,t[-1],.003))
    ss = 4
    img = Image.new("L",(NX*ss,NY*ss))
    ImageDraw.Draw(img).polygon([tuple(x) for x in (poly-ORIGIN[:2])*ss/STEP],fill=1)
    inside = np.asarray(img,dtype=bool)
    dist = ndimage.distance_transform_edt
    signed = (dist(~inside)-dist(inside))*STEP/ss
    return ndimage.gaussian_filter(signed,4.1)[::ss,::ss].astype('f')


def ramp(a,b,s):
    t=np.clip((s-a)/(b-a),0,1)
    return t*t*(3-2*t)


def field():
    y,x = np.mgrid[:NY,:NX].astype('f')*STEP
    x+=ORIGIN[0]
    y+=ORIGIN[1]
    z=np.abs(np.arange(NZ,dtype='f')*STEP+ORIGIN[2])[:,None,None]
    u=x+.34*y-1.78
    lower=ramp(.88,-.35,y)
    # The crown catches a wide reflection. Feather the upper transition and heel.
    depth=.443+.034*lower-.121*lower*u*u
    depth-=.028*ramp(-2.26,-2.61,y)
    depth-=.040*ramp(.0,-2.3,x)
    depth-=.085*np.exp(-((x-1.5)/.73)**4-((y-.56-.12*(x-1.5))/.258)**2)
    depth-=.036*np.exp(-((x-.79)/.29)**2-((y-.25)/.48)**2)
    depth-=.016*np.exp(-((y+2.42+.06*u)/.042)**2)
    depth+=.023*np.exp(-((y-1.06)/.19)**2)
    depth-=.039*np.exp(-((x-2.84)/.4)**2-((y-.88)/.27)**2)
    depth-=.034*ramp(1.0,.82,y)*ramp(.5,-.6,x)
    # Soft graphic sweep in the upper skin.
    depth-=.028*ramp(.09,.03,np.abs(y-1.103))*ramp(-3.23,-3.1,x)*ramp(-1.58,-1.78,x)

    def pad(path, half, bevel):
        a=mask(path)+bevel
        b=z-half+bevel
        return np.minimum(0,np.maximum(a,b))+np.hypot(np.maximum(0,a),np.maximum(0,b))-bevel

    body=pad(BODY,depth,.078+.18*lower+.026*ramp(.1,-2.9,x))
    loop=pad(LOOP,.239+.055*ramp(-.3,.65,x),.058)
    join=.125
    return np.minimum(body,loop)-.25/join*np.maximum(0,join-np.abs(body-loop))**2


def bake():
    sdf=field().astype('f')
    grid=vtkImageData()
    grid.SetDimensions(NX,NY,NZ)
    grid.SetSpacing(STEP,STEP,STEP)
    grid.SetOrigin(*ORIGIN)
    grid.GetPointData().SetScalars(numpy_to_vtk(sdf.ravel(),deep=True))
    iso=vtkFlyingEdges3D()
    iso.SetInputData(grid)
    iso.SetValue(0,0.)
    iso.ComputeNormalsOff()
    iso.Update()
    reduce=vtkQuadricDecimation()
    reduce.SetInputConnection(iso.GetOutputPort())
    reduce.SetTargetReduction(1-19000/iso.GetOutput().GetNumberOfCells())
    reduce.Update()
    mesh=reduce.GetOutput()
    pos=vtk_to_numpy(mesh.GetPoints().GetData()).copy()
    faces=vtk_to_numpy(mesh.GetPolys().GetConnectivityArray()).reshape(-1,3).copy()
    # Resample the original smooth shading after simplification.
    coords=((pos-ORIGIN)/STEP).T[::-1]
    normal=np.stack([ndimage.map_coordinates(ndimage.gaussian_filter(sdf,1.,order=o),
                     coords,order=1) for o in np.eye(3,dtype=int)[::-1]],axis=1)
    normal/=np.linalg.norm(normal,axis=1,keepdims=True)
    a,b,c=pos[faces].transpose(1,0,2)
    dots=(np.cross(b-a,c-a)*normal[faces].mean(axis=1)).sum(axis=1)
    if np.median(dots)<0:
        faces=faces[:,::-1]
        dots=-dots
    edges=np.sort(np.vstack([faces[:,[0,1]],faces[:,[1,2]],faces[:,[2,0]]]),axis=1)
    _,counts=np.unique(edges,axis=0,return_counts=True)
    if (len(pos)>=65536 or not np.isfinite(normal).all() or np.any(counts!=2)
            or np.any(dots<=0) or len(faces)>20000):
        raise ValueError((len(pos),len(faces),sum(counts!=2),sum(dots<=0)))
    return pos,normal,faces


def glb(pos,normal,faces):
    data=bytearray()
    views,accessors=[],[]
    for arr,typ in [(pos,"VEC3"),(normal,"VEC3"),(faces.ravel(),"SCALAR")]:
        idx=typ=="SCALAR"
        buf=arr.astype("<u2" if idx else "<f4").tobytes()
        accessors.append(dict(bufferView=len(views),componentType=5123 if idx else 5126,
                              count=len(arr),type=typ))
        views.append(dict(buffer=0,byteOffset=len(data),byteLength=len(buf)))
        data.extend(buf)
        data.extend(bytes(-len(data)%4))
    accessors[0].update(min=pos.min(axis=0).tolist(),max=pos.max(axis=0).tolist())
    model=dict(asset=dict(version="2.0"),scene=0,scenes=[dict(nodes=[0])],
               nodes=[dict(mesh=0,name="DisplayShell")],
               meshes=[dict(primitives=[dict(attributes=dict(POSITION=0,NORMAL=1),indices=2)])],
               accessors=accessors,bufferViews=views,buffers=[dict(byteLength=len(data))])
    header=json.dumps(model,separators=(',',':')).encode()
    header+=b' '*(-len(header)%4)
    return (struct.pack('<4sIII4s',b'glTF',2,28+len(header)+len(data),len(header),b'JSON')
            +header+struct.pack('<I4s',len(data),b'BIN\0')+data)


if __name__=="__main__":
    p,n,f=bake()
    Path(__file__).with_suffix(".glb").write_bytes(glb(p,n,f))
    print(f"Frame OK: {len(p)} vertices, {len(f)} triangles, paired edges and consistent normals")
