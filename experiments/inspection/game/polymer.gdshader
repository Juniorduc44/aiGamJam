shader_type spatial;
render_mode cull_disabled;
varying vec3 local_pos;
void vertex() {
    local_pos = VERTEX;
}
float grain(vec3 p) {
    vec3 a = fract(p * vec3(.1031,.11369,.13787));
    a += dot(a, a.yxz + 19.19);
    return fract((a.x+a.y)*a.z);
}
void fragment() {
    float noise = grain(floor(local_pos * 131.0)) - .5;
    float fine = grain(floor(local_pos * 355.0)) - .5;
    float fade = 1.0 - smoothstep(.012,.042,length(fwidth(local_pos)));
    float g = (noise + .45*fine)*fade;
    ALBEDO = vec3(.148,.157,.163) * (1.0 + .32*g);
    ROUGHNESS = .62 + .14*g;
    SPECULAR = .29;
    NORMAL = normalize(NORMAL + vec3(g, fine*fade, -g)*.064);
}
