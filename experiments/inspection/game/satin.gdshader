shader_type spatial;
render_mode cull_disabled;

// Broad reflected studio panels follow the camera as the prop rotates.
// Local grain stays on the artwork. Fade it below the pixel footprint.
varying vec3 local;
void vertex() {
    local = VERTEX;
}
float speck(vec3 p) {
    vec3 q = fract(p * vec3(.1031, .1030, .0973));
    q += dot(q, q.yxz + 33.33);
    return fract((q.x + q.y) * q.z) - .5;
}
void fragment() {
    float pixel = max(length(dFdx(local)), length(dFdy(local)));
    float grain = speck(floor(local * 68.0)) * (1.0 - smoothstep(.009, .025, pixel));
    vec3 r = reflect(-VIEW, NORMAL);
    float softbox = smoothstep(-.85, .85, r.y + .23 * r.x);
    float edge = pow(1.0 - abs(dot(NORMAL, VIEW)), 3.0);
    float roll = smoothstep(-.48, .52, local.y);
    vec3 tint = vec3(.211, .246, .280) * (.94 + .13 * roll + grain * .09);
    ALBEDO = OUTPUT_IS_SRGB ? tint : pow(tint, vec3(2.2));
    METALLIC = .46;
    ROUGHNESS = .475 + .048 * grain;
    SPECULAR = .36;
    vec3 reflection = vec3(.74,.85,1.) * (.033 + .060 * softbox + .035 * edge);
    EMISSION = OUTPUT_IS_SRGB ? reflection : pow(reflection, vec3(2.2));
}
