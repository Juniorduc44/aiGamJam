shader_type spatial;
render_mode cull_disabled;
uniform float tactile_zone = 0.0;
varying vec3 local_pos;
void vertex() { local_pos = VERTEX; }
float hash3(vec3 p) {
    vec3 a = fract(p * vec3(.1031,.11369,.13787));
    a += dot(a, a.yxz + 19.19);
    return fract((a.x+a.y)*a.z);
}
float noise3(vec3 p) {
    vec3 i = floor(p);
    vec3 f = fract(p);
    f = f*f*(3.0-2.0*f);
    return mix(mix(mix(hash3(i),hash3(i+vec3(1,0,0)),f.x),
                   mix(hash3(i+vec3(0,1,0)),hash3(i+vec3(1,1,0)),f.x),f.y),
               mix(mix(hash3(i+vec3(0,0,1)),hash3(i+vec3(1,0,1)),f.x),
                   mix(hash3(i+vec3(0,1,1)),hash3(i+vec3(1,1,1)),f.x),f.y),f.z);
}
void fragment() {
    float footprint = length(fwidth(local_pos));
    float freq = mix(58.0,24.0,tactile_zone);
    float fade = 1.0-smoothstep(.45,1.25,footprint*freq);
    float pebble = (noise3(local_pos*freq)-.5)*fade;
    float micro = (noise3(local_pos*161.0)-.5)*(1.0-smoothstep(.45,1.25,footprint*161.0));
    float mottling = (noise3(local_pos*3.8)-.5);
    float h = pebble*mix(.0012,.0021,tactile_zone)+micro*.00025;
    // Screen derivatives of height create shading relief, not physical geometry.
    vec3 dpdx = dFdx(VERTEX);
    vec3 dpdy = dFdy(VERTEX);
    vec3 r1 = cross(dpdy,NORMAL);
    vec3 r2 = cross(NORMAL,dpdx);
    float det = dot(dpdx,r1);
    vec3 gradient = sign(det)*(dFdx(h)*r1+dFdy(h)*r2);
    NORMAL = normalize(abs(det)*NORMAL-gradient+NORMAL*0.0000001);
    vec3 base = mix(vec3(.132,.139,.143),vec3(.088,.094,.098),tactile_zone);
    ALBEDO = base*(1.0+.10*mottling+.26*pebble+.065*micro);
    METALLIC = 0.0;
    ROUGHNESS = clamp(mix(.72,.82,tactile_zone)+.12*pebble+.09*mottling,.45,.88);
    SPECULAR = .22;
}
