shader_type spatial;
render_mode cull_disabled;

// A local finish for the sealed Frame 19 art. Both textures are the original
// embedded maps. Never scroll the detail with the camera or use emission.
uniform sampler2D pigment : source_color, filter_linear_mipmap_anisotropic;
uniform sampler2D relief : hint_normal, filter_linear_mipmap_anisotropic;
uniform bool crown_review = false;
uniform float bake_depth = 0.93;
varying vec3 point;
varying vec3 axis;

void vertex() {
    point = VERTEX;
    axis = NORMAL;
}

// Distance and outward gradient for a rounded patch of finish on a flat face.
vec3 patch_edge(vec2 uv, vec2 extent, float radius) {
    vec2 q = abs(uv) - extent + radius;
    vec2 outside = max(q, vec2(0.0));
    float len = length(outside);
    vec2 direction = len > 0.00001 ? outside / len :
        (q.x > q.y ? vec2(1.0, 0.0) : vec2(0.0, 1.0));
    return vec3(len + min(max(q.x, q.y), 0.0) - radius, direction * sign(uv));
}

float band(float distance_to_line, float width, float aa) {
    return 1.0 - smoothstep(width - aa, width + aa, abs(distance_to_line));
}

void fragment() {
    vec3 n = normalize(axis);
    vec3 p = point;
    float pixel = max(length(dFdx(p)), length(dFdy(p)));
    float aa = clamp(pixel * 0.62, 0.002, 0.024);
    float resolve = 1.0 - smoothstep(0.014, 0.055, pixel);
    vec3 color = texture(pigment, UV).rgb;
    vec3 baked = texture(relief, UV).rgb;
    // Author the graphite tints in display color for either renderer.
    if (!OUTPUT_IS_SRGB) {
        color = pow(max(color, vec3(0.0)), vec3(1.0 / 2.2));
    }

    float top = smoothstep(1.40, 1.447, p.y) * smoothstep(0.12, 0.85, n.y);
    float bottom = smoothstep(0.26, 0.92, -n.y);
    float heel = (1.0 - smoothstep(-2.51, -2.37, p.y)) * bottom;
    float guard = (1.0 - smoothstep(-0.25, -0.11, p.y)) *
                  (1.0 - smoothstep(0.35, 0.74, p.x)) * bottom;
    float apron = (1.0 - smoothstep(-1.66, -1.32, p.x)) *
                  (1.0 - smoothstep(0.91, 0.97, p.y)) * bottom;
    float lower = max(max(heel, guard), apron);

    vec3 crown = patch_edge(p.xz - vec2(0.026, 0.0), vec2(3.192, 0.291), 0.085);
    vec3 sole = patch_edge(p.xz - vec2(2.428, 0.0), vec2(0.710, 0.251), 0.175);
    float field = top * (1.0 - smoothstep(-0.052, -0.010, crown.x));
    float foot = heel * (1.0 - smoothstep(-0.056, -0.010, sole.x));
    float shoulder = band(crown.x - 0.027, 0.014, aa) * top;
    float lip = band(sole.x - 0.032, 0.018, aa) * heel;
    float crease = band(crown.x + 0.014, 0.017, aa) * top
                 + band(sole.x + 0.008, 0.017, aa) * heel;
    // The narrow bevel rolls across each underside and fades before corners.
    float rim = guard * band(abs(p.z) - 0.170, 0.020, aa)
              + apron * band(abs(p.z) - 0.362, 0.024, aa);
    float bevel = clamp(shoulder + lip + rim, 0.0, 1.0) * resolve;
    float molded = max(top, lower);
    float grain = (baked.x + baked.y - 1.0) * resolve;
    vec3 graphite = vec3(0.144, 0.154, 0.165);
    color = mix(color, graphite * (1.0 + 0.23 * grain), 0.74 * field);
    color = mix(color, graphite * (0.86 + 0.25 * grain), 0.84 * foot);
    color *= 1.0 + 0.12 * top + 0.19 * lower + 0.24 * bevel - 0.36 * crease * resolve;
    // Tilt only the polished shoulder. The center stays matte and retains
    // a broad low-contrast reflection instead of a uniformly black fill.
    vec2 slope = -0.32 * crown.yz * shoulder - 0.33 * sole.yz * lip;
    slope.y += sign(p.z) * (0.29 * rim + p.z * sign(p.z) * 0.28 * (field + foot));
    // Optional study. Let the inner panel roll into the existing edge.
    // Limit the gradient to the top and filter the grain at a distance.
    vec3 up = normalize((VIEW_MATRIX * MODEL_MATRIX * vec4(0.0,1.0,0.0,0.0)).xyz);
    float detail = field * smoothstep(.60,.95,n.y) * smoothstep(.02,.38,dot(up,VIEW));
    if (crown_review && detail > 0.0) {
        float roll = smoothstep(-0.14, -0.045, crown.x);
        float inner = band(crown.x + 0.087, 0.010, aa) * resolve;
        vec2 cell = floor(p.xz * 86.0);
        vec3 h = fract(cell.xyx * vec3(.1031, .1030, .0973));
        h += dot(h, h.yzx + 33.33);
        float fleck = (fract((h.x + h.y) * h.z) - .5)
                    * (1.0 - smoothstep(.007, .019, pixel));
        color *= 1.0 + detail * (.18 - .32 * roll + .16 * inner + .094 * fleck);
        slope += detail * (.27 * roll * crown.yz + vec2(0.0, p.z * .32));
        grain += detail * fleck;
    }
    vec3 tilt = normalize((VIEW_MATRIX * MODEL_MATRIX * vec4(1.0, 0.0, 0.0, 0.0)).xyz) * slope.x
              + normalize((VIEW_MATRIX * MODEL_MATRIX * vec4(0.0, 0.0, 1.0, 0.0)).xyz) * slope.y;
    NORMAL = normalize(NORMAL + tilt * resolve);
    NORMAL_MAP = baked;
    NORMAL_MAP_DEPTH = bake_depth * (1.0 - 0.38 * molded);
    ALBEDO = OUTPUT_IS_SRGB ? color : pow(max(color, vec3(0.0)), vec3(2.2));
    METALLIC = 0.0;
    // Broaden the grazing reflection on the back and the individual grip
    // cells. Keep the short highlight on the top and heel bevels.
    float grazing = 1.0 - smoothstep(0.08, 0.55, abs(dot(NORMAL, VIEW)));
    float satin = mix(0.612, 0.652, molded) + 0.091 * grazing;
    SPECULAR = mix(0.335, 0.295, molded);
    ROUGHNESS = clamp(satin - 0.214 * bevel + 0.03 * grain, 0.41, 0.76);
}
