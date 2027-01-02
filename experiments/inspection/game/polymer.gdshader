shader_type spatial;

// All paint lives in object space, including the soft boundary of the grip finish.
varying vec3 p;
varying vec3 object_n;
void vertex() {
    p = VERTEX;
    object_n = NORMAL;
}

float hash3(vec3 v) {
    vec3 a = fract(v * vec3(.1031,.11369,.13787));
    a += dot(a, a.yxz + 19.19);
    return fract((a.x+a.y)*a.z);
}
float noise3(vec3 v) {
    vec3 i = floor(v);
    vec3 f = fract(v);
    f = f*f*(3.0-2.0*f);
    return mix(mix(mix(hash3(i),hash3(i+vec3(1,0,0)),f.x),
                   mix(hash3(i+vec3(0,1,0)),hash3(i+vec3(1,1,0)),f.x),f.y),
               mix(mix(hash3(i+vec3(0,0,1)),hash3(i+vec3(1,0,1)),f.x),
                   mix(hash3(i+vec3(0,1,1)),hash3(i+vec3(1,1,1)),f.x),f.y),f.z);
}
// Value and analytic gradient at the fragment. The highlight follows the object
// even when the view rotates. No height differences between adjacent pixel quads.
vec4 relief(vec3 v) {
    vec3 i=floor(v), f=fract(v), w=f*f*(3.-2.*f);
    vec4 lo=vec4(hash3(i),hash3(i+vec3(1,0,0)),hash3(i+vec3(0,1,0)),hash3(i+vec3(1,1,0)));
    vec4 hi=vec4(hash3(i+vec3(0,0,1)),hash3(i+vec3(1,0,1)),hash3(i+vec3(0,1,1)),hash3(i+1.));
    vec4 q=mix(lo,hi,w.z);
    vec2 rows=mix(q.xz,q.yw,w.x);
    vec4 dz=hi-lo;
    vec2 zrows=mix(dz.xz,dz.yw,w.x);
    vec3 slope=vec3(mix(q.y-q.x,q.w-q.z,w.y),rows.y-rows.x,mix(zrows.x,zrows.y,w.y));
    return vec4(slope*6.*f*(1.-f),mix(rows.x,rows.y,w.y)-.5);
}
float rounded(vec2 uv,vec2 size,float r) {
    vec2 d=abs(uv)-size+r;
    return length(max(d,vec2(0.)))+min(max(d.x,d.y),0.)-r;
}
float circle_marks(vec2 uv) {
    return min(length(uv-vec2(.17,.986))-.085,
           min(length(uv-vec2(2.44,.635))-.052,length(uv-vec2(-.12,1.12))-.052));
}
float mask(float d,float w) {
    return 1.0-smoothstep(-w,w,d);
}
void fragment() {
    vec3 an=abs(normalize(object_n));
    float footprint=max(length(dFdx(p)),length(dFdy(p)));
    float aa=max(.004,min(.05,footprint*.58));
    float broad=noise3(p*3.4);
    float speck=noise3(p*31.)-.5;
    float fine=(noise3(p*87.)-.5)*(1.-smoothstep(.008,.023,footprint));
    float fade=1.-smoothstep(.011,.031,footprint);
    float flank=smoothstep(.18,.32,abs(p.z));
    // An arched transition wraps across the rounded surface, without a second panel.
    float u=p.x+.34*p.y-1.78;
    float roll=.40-.36*u*u+.075*u;
    float zone=max(p.y-roll,max(-2.405-.067*u-p.y,abs(u-.035)-.809));
    float grain=mask(zone+.042*speck,.062+aa)*smoothstep(.35,.75,p.x);
    vec4 pebble=relief(p*49.+.47*speck);
    float stipple=pebble.a;
    vec4 tooth=relief(p*65.);
    float patina=smoothstep(.31,.76,an.z)*(1.-smoothstep(.8,.99,an.z));
    float shoulder=exp(-pow(abs((p.x-1.5)/.73),4.)-pow(abs((p.y-.56-.12*(p.x-1.5))/.26),2.))*flank;
    // Shallow graphic relief only. A recessed maker's cartouche carries three bars.
    vec2 badge=vec2(p.x-2.40,p.y+1.815);
    badge.y-=badge.x*.065;
    float plate=rounded(badge,vec2(.254,.128),.053);
    float stamp=mask(plate,aa)*flank;
    vec2 ink=vec2(badge.x-badge.y*.44,badge.y);
    ink.x-=clamp(round(ink.x/.088),-1.,1.)*.088;
    float bars=mask(rounded(ink,vec2(.024,.069),.009),aa)*stamp;
    grain*=1.-stamp;
    float pip=circle_marks(p.xy);
    float dark=mask(pip,aa)*flank;
    float edge=mask(abs(pip)-.012,aa)*flank;
    float line=rounded(p.xy-vec2(-2.408,1.105),vec2(.749,.046),.025);
    float stripe=mask(line,aa)*flank;
    float pinstripe=mask(abs(p.y-1.291)-.009,aa)*flank*mask(abs(p.x+.46)-2.685,aa*2.);
    float grooves=mask(abs(p.x+1.44)-.061,aa)*mask(abs(p.y-.31)-.286,aa);
    float rib=grooves*smoothstep(.06,.86,sin(p.y*71.))*(1.-smoothstep(.012,.035,footprint));

    vec3 n=normalize(object_n);
    vec3 slope=fade*(.053*tooth.xyz+.169*grain*pebble.xyz);
    vec3 bump=mat3(VIEW_MATRIX)*MODEL_NORMAL_MATRIX*(slope-n*dot(slope,n));
    bump/=max(length(MODEL_NORMAL_MATRIX*n),.0001);
    float h=.0027*bars-.0035*stamp-.010*dark+.001*edge-.002*stripe-.0008*pinstripe-.004*rib;
    vec3 dx=dFdx(VERTEX),dy=dFdy(VERTEX);
    vec3 a=cross(dy,NORMAL),b=cross(NORMAL,dx);
    float det=dot(dx,a);
    vec3 grad=sign(det)*(dFdx(h)*a+dFdy(h)*b)/max(abs(det),.0000001);
    NORMAL=normalize(NORMAL-bump-grad/max(1.,length(grad)*2.0));

    vec3 base=mix(vec3(.164,.164,.162),vec3(.132,.132,.129),grain);
    float wear=patina*(.42+.58*broad);
    base*=1.+.085*(broad-.5)+.102*speck*fade+.18*fine+.43*stipple*grain*fade;
    base*=1.+.17*wear-.33*shoulder-.62*dark-.28*edge-.42*stripe-.31*pinstripe-.23*rib;
    base*=1.-.28*stamp+.37*bars-.2*flank*mask(abs(plate)-.009,aa);
    ALBEDO=base;
    ROUGHNESS=clamp(.63+.12*grain+.082*speck-.09*wear+.1*dark,.39,.84);
    SPECULAR=.265;
    METALLIC=0.;
}
