// Warped noise: domain-warped fractal noise (fbm fed through fbm twice),
// slowly drifting, in deep blue and amber.
//
// Shadertoy format: paste into shadertoy.com, or run with
//   shadertest --file warped-noise.glsl
//
// The technique is domain warping, as described by Inigo Quilez:
// https://iquilezles.org/articles/warp/

float hash(vec2 p) {
    p = fract(p * vec2(123.34, 456.21));
    p += dot(p, p + 45.32);
    return fract(p.x * p.y);
}

// Value noise with a smooth (Hermite) blend between the four lattice corners.
float noise(vec2 p) {
    vec2 i = floor(p), f = fract(p);
    vec2 u = f * f * (3.0 - 2.0 * f);
    return mix(mix(hash(i), hash(i + vec2(1, 0)), u.x),
               mix(hash(i + vec2(0, 1)), hash(i + vec2(1, 1)), u.x), u.y);
}

// Six octaves; each one is rotated and scaled up so the layers don't line up.
float fbm(vec2 p) {
    float v = 0.0, a = 0.5;
    mat2 m = mat2(1.6, 1.2, -1.2, 1.6);
    for (int i = 0; i < 6; i++) {
        v += a * noise(p);
        p = m * p;
        a *= 0.5;
    }
    return v;
}

void mainImage(out vec4 fragColor, in vec2 fragCoord) {
    vec2 uv = fragCoord / iResolution.y * 3.0;
    float t = iTime * 0.12;

    // First warp: two noise fields offset the lookup...
    vec2 q = vec2(fbm(uv + t), fbm(uv + vec2(5.2, 1.3) - t));
    // ...second warp: noise sampled at the warped point warps it again.
    vec2 r = vec2(fbm(uv + 4.0 * q + vec2(1.7, 9.2) + t * 1.5),
                  fbm(uv + 4.0 * q + vec2(8.3, 2.8) - t));
    float f = fbm(uv + 4.0 * r);

    // Color from the final value, then tinted by how far each warp moved.
    vec3 c = mix(vec3(0.10, 0.18, 0.35), vec3(0.95, 0.75, 0.45), clamp(f * f * 2.2, 0.0, 1.0));
    c = mix(c, vec3(0.04, 0.05, 0.12), clamp(length(q), 0.0, 1.0) * 0.5);
    c = mix(c, vec3(0.90, 0.95, 1.0), clamp(r.x * r.x, 0.0, 1.0) * 0.5);

    fragColor = vec4((f * f * f + 0.6 * f * f + 0.5 * f) * c * 1.3, 1.0);
}
