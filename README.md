# cool-shaders

Fragment shaders worth keeping. Each one is a single file in [Shadertoy](https://www.shadertoy.com) format: paste it into a new Shadertoy and press play (except where a shader says it needs native GL).

## Warped noise

![Warped noise](images/warped-noise.jpg)

[`shaders/warped-noise.glsl`](shaders/warped-noise.glsl)

Fractal noise fed through fractal noise twice, so smooth noise turns into swirls that look like marble, smoke or liquid metal. It drifts slowly, in deep blue and amber.

- **How it works:** domain warping. A point's lookup position is pushed around by two noise fields, and the pushed position is pushed again before the final sample. The colors come from the final value, tinted by how far each push moved the point. The idea is from Inigo Quilez's article [Domain warping](https://iquilezles.org/articles/warp/).
- **Cost:** 6-octave noise sampled 5 times per pixel. About 23 ms per frame at 1024×600 on a Raspberry Pi 5 (V3D 7.1); trivial on a desktop GPU.

### Warped noise, fast

![Warped noise, fast](images/warped-noise-fast.jpg)

[`shaders/warped-noise-fast.glsl`](shaders/warped-noise-fast.glsl)

The same look and motion (with a different random pattern) at about 3.5× the speed: 6.5 ms per frame on the Pi 5, so a steady 60 fps at full screen.

- **Where it runs:** native OpenGL ES 3.1 or desktop OpenGL 4.0+, not shadertoy.com. It uses `textureGather`, which WebGL2 doesn't have. On Shadertoy, use the original.
- **Needs:** a 256×256 RGBA texture of random bytes on `iChannel0` (like Shadertoy's "RGBA Noise Medium").
- **How:** the noise reads its values from that texture instead of computing them. One `textureGather` returns four neighboring values at once. The texture's R and G channels are two independent noises, so each pair of warp fields costs one pass instead of two.
- **Why not let the GPU blend the texture:** that's ~20% faster still, but it flickers. Hardware texture filtering blends in coarse steps, and the warping magnifies them until the swirls visibly jump. Blending in the shader, at full precision, moves more smoothly than even the original.

## Running the shaders outside a browser

The files use Shadertoy's `mainImage(out vec4 fragColor, in vec2 fragCoord)` and its `iResolution` (a `vec3`), `iTime`, `iTimeDelta`, `iFrame`, `iMouse` and `iDate` uniforms. Any host that provides those, with a `main()` calling `mainImage(fragColor, gl_FragCoord.xy)`, can run them. They compile as GLSL ES 3.00 (`#version 300 es`) unless the file starts with its own `#version` line, which the host should put first (before its uniforms).

## License

MIT, see [LICENSE](LICENSE).
