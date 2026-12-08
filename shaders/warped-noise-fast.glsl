#version 310 es
// Warped noise, fast: the same domain-warped fractal noise as warped-noise.glsl,
// about 3.5x faster on a small GPU (6 ms instead of 23 ms a frame at 1024x600 on
// a Raspberry Pi 5). Same look and motion, different random pattern.
//
// Needs, unlike warped-noise.glsl:
// - GLSL ES 3.10 or desktop GL 4.0+ for textureGather. WebGL2 (and so
//   shadertoy.com) has no textureGather: use warped-noise.glsl there.
// - iChannel0: a 256x256 RGBA texture of independent random bytes (like
//   Shadertoy's "RGBA Noise Medium"), wrap mode repeat.
// - Shadertoy-style uniforms (iResolution, iTime) and a main() that calls
//   mainImage; shadertest supplies all of it: shadertest --file warped-noise-fast.glsl
//
// Where the speed comes from:
// - Value noise reads its corner values from the noise texture instead of
//   hashing them: one textureGather returns all four corners of one channel.
// - The R and G channels are two independent noises, so the two warp fields
//   (q.x and q.y, r.x and r.y) cost one fbm each instead of two.
// - The corners are blended here, at full precision. Letting the texture unit
//   filter (one fetch, ~20% faster still) makes the swirls flicker: hardware
//   filter weights move in coarse steps, and the warping magnifies them.
//
// The technique is domain warping, as described by Inigo Quilez:
// https://iquilezles.org/articles/warp/

// Two independent value noises (R and G) at x.
vec2 noise2(vec2 x) {
    vec2 p = floor(x), f = fract(x);
    f = f * f * (3.0 - 2.0 * f);
    vec2 uv = (p + 1.0) / 256.0;  // the corner shared by the four texels around p
    vec4 r = textureGather(iChannel0, uv, 0), g = textureGather(iChannel0, uv, 1);
    // gather order: x (0,1)  y (1,1)  z (1,0)  w (0,0)
    return mix(mix(vec2(r.w, g.w), vec2(r.z, g.z), f.x),
               mix(vec2(r.x, g.x), vec2(r.y, g.y), f.x), f.y);
}

// One value noise (R only): a single gather.
float noise(vec2 x) {
    vec2 p = floor(x), f = fract(x);
    f = f * f * (3.0 - 2.0 * f);
    vec4 r = textureGather(iChannel0, (p + 1.0) / 256.0, 0);
    return mix(mix(r.w, r.z, f.x), mix(r.x, r.y, f.x), f.y);
}

// Six octaves; each one is rotated and scaled up so the layers don't line up.
vec2 fbm2(vec2 p) {
    vec2 v = vec2(0.0);
    float a = 0.5;
    mat2 m = mat2(1.6, 1.2, -1.2, 1.6);
    for (int i = 0; i < 6; i++) { v += a * noise2(p); p = m * p; a *= 0.5; }
    return v;
}

float fbm(vec2 p) {
    float v = 0.0, a = 0.5;
    mat2 m = mat2(1.6, 1.2, -1.2, 1.6);
    for (int i = 0; i < 6; i++) { v += a * noise(p); p = m * p; a *= 0.5; }
    return v;
}

void mainImage(out vec4 fragColor, in vec2 fragCoord) {
    vec2 uv = fragCoord / iResolution.y * 3.0;
    float t = iTime * 0.12;

    // First warp: two noise fields offset the lookup...
    vec2 q = fbm2(uv + vec2(t, -t * 0.7));
    // ...second warp: noise sampled at the warped point warps it again.
    vec2 r = fbm2(uv + 4.0 * q + vec2(1.7, 9.2) + vec2(t * 1.5, -t));
    float f = fbm(uv + 4.0 * r);

    // Color from the final value, then tinted by how far each warp moved.
    vec3 c = mix(vec3(0.10, 0.18, 0.35), vec3(0.95, 0.75, 0.45), clamp(f * f * 2.2, 0.0, 1.0));
    c = mix(c, vec3(0.04, 0.05, 0.12), clamp(length(q), 0.0, 1.0) * 0.5);
    c = mix(c, vec3(0.90, 0.95, 1.0), clamp(r.x * r.x, 0.0, 1.0) * 0.5);

    fragColor = vec4((f * f * f + 0.6 * f * f + 0.5 * f) * c * 1.3, 1.0);
}
