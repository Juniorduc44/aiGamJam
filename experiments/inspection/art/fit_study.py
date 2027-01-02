"""Fit the unitless, sealed game-art GLB to the existing G01 display composition.

Run with Python 3, NumPy and SciPy. The original study GLB is an optional input
for artists. No build step, Blender installation or download is needed to play.
"""
from pathlib import Path
import argparse
import hashlib
import json
import struct
import numpy as np
from scipy.interpolate import PchipInterpolator

SOURCE_SHA = "b7763c91102a8f0ca747d374fd26f149e1a8ae83c1f0488dec4cacd541bdec70"
DEST = Path(__file__).resolve().with_name("frame19.glb")

def smooth(t):
    t = np.clip(t, 0.0, 1.0)
    return t * t * (3 - 2*t)

# Screen-space art guides, in the coordinates of the original drawing.
# Use monotone curves so the front, cheek and flared heel keep their order.
high = PchipInterpolator([24,230,320,355,438,500,572,650,835,940,997],
                         [-3.32,-1.97,-1.43,-1.24,-.57,.14,.57,1.15,2.45,3.37,3.65])
middle = PchipInterpolator([24,320,355,518,573,614,645,828,868,997],
                           [-3.32,-1.43,-1.24,.09,.54,.85,1.12,2.45,2.68,3.49])
low = PchipInterpolator([24,320,355,518,573,614,700,852,962,997],
                        [-3.32,-1.43,-1.24,.09,.54,.78,1.55,2.60,3.30,3.50])
vertical = PchipInterpolator([347,361,378,400,439,489,531,564,591,718,827,852],
                             [1.49,1.464,1.247,1.005,.83,.59,.25,-.14,-.384,-1.52,-2.56,-2.65])

def canvas(p):
    u, v, z = 510 + 250*p[:,0], 600 - 250*p[:,1], p[:,2]
    a = smooth((v-412)/108)
    b = smooth((v-555)/286)
    x = (high(u)*(1-a)+middle(u)*a)*(1-b)+low(u)*b
    y = vertical(v)
    # Nudge the two shaded dimples under the existing independent detail pieces.
    center = np.exp(-((x-.125)/.30)**4 - ((y-1.02)/.166)**4)
    rear = np.exp(-((x-2.464)/.26)**4 - ((y-.58)/.22)**4)
    x += .047 * center
    y += -.038 * center + .052 * rear
    # Place the cheek below the existing decorative panels when assembled.
    depth = (1.59 - .27*smooth((v-411)/127) - .125*b)
    return np.column_stack((x, y, z*depth))

def normalize(a):
    return a/np.maximum(np.linalg.norm(a,axis=1,keepdims=True),1e-12)

def build(source):
    raw=source.read_bytes()
    if hashlib.sha256(raw).hexdigest()!=SOURCE_SHA:
        raise ValueError("Use the original Frame_19.glb from the 01 study archive")
    js=struct.unpack_from('<I',raw,12)[0]
    doc=json.loads(raw[20:20+js])
    data=bytearray(raw[28+js:])
    primitive=doc['meshes'][0]['primitives'][0]
    def view(name,components):
        acc=doc['accessors'][primitive['attributes'][name]]
        buf=doc['bufferViews'][acc['bufferView']]
        off=buf.get('byteOffset',0)+acc.get('byteOffset',0)
        assert acc['componentType']==5126 and 'byteStride' not in buf
        return np.frombuffer(data,dtype='<f4',offset=off,count=components*acc['count']).reshape(-1,components)
    position=view('POSITION',3)
    normal=view('NORMAL',3)
    tangent=view('TANGENT',4)
    points=position.astype(float)
    step=np.eye(3)*1e-5
    jac=np.stack([(canvas(points+d)-canvas(points-d))/2e-5 for d in step],axis=2)
    if np.any(np.linalg.det(jac)<=0):
        raise ValueError("Folded display overlay")
    position[:]=canvas(points)
    normal[:]=normalize(np.linalg.solve(jac.transpose(0,2,1),normal[:,:,None])[:,:,0])
    tangent[:,:3]=normalize((jac@tangent[:,:3,None])[:,:,0])
    bounds=doc['accessors'][primitive['attributes']['POSITION']]
    bounds.update(min=position.min(0).tolist(),max=position.max(0).tolist())
    doc['nodes'][0]['name']='Frame19_Studio'
    doc['asset']['extras']={'source':'Frame_19.glb','sourceSha256':SOURCE_SHA,'usage':'G01 display art only'}
    header=json.dumps(doc,separators=(',',':')).encode()
    header+=b' '*(-len(header)%4)
    payload=struct.pack('<4sIII4s',b'glTF',2,28+len(header)+len(data),len(header),b'JSON')
    payload+=header+struct.pack('<I4s',len(data),b'BIN\0')+data
    return payload

if __name__=='__main__':
    parser=argparse.ArgumentParser(description=__doc__)
    parser.add_argument('source',type=Path)
    parser.add_argument('--check',action='store_true')
    opts=parser.parse_args()
    out=build(opts.source)
    if opts.check:
        if DEST.read_bytes()!=out:
            raise SystemExit('Mismatch against published GLB')
    else:
        DEST.write_bytes(out)
    print('frame19.glb',hashlib.sha256(out).hexdigest())
