# cool-shaders

Fragment shaders worth keeping. Each one is a single file in [Shadertoy](https://www.shadertoy.com) format: paste it into a new Shadertoy and press play.

## Warped noise

![Warped noise](images/warped-noise.jpg)

[`shaders/warped-noise.glsl`](shaders/warped-noise.glsl)

Fractal noise fed through fractal noise twice, so smooth noise turns into swirls that look like marble, smoke or liquid metal. It drifts slowly, in deep blue and amber.

- **How it works:** domain warping. A point's lookup position is pushed around by two noise fields, and the pushed position is pushed again before the final sample. The colors come from the final value, tinted by how far each push moved the point. The idea is from Inigo Quilez's article [Domain warping](https://iquilezles.org/articles/warp/).
- **Cost:** 6-octave noise sampled 5 times per pixel. About 20 ms per frame at 1024×600 on a Raspberry Pi 5 (V3D 7.1); trivial on a desktop GPU.

## Running the shaders outside a browser

The files use Shadertoy's `mainImage(out vec4 fragColor, in vec2 fragCoord)` and its `iResolution` (a `vec3`), `iTime`, `iTimeDelta`, `iFrame`, `iMouse` and `iDate` uniforms. Any host that provides those, with a `main()` calling `mainImage(fragColor, gl_FragCoord.xy)`, can run them. They compile as GLSL ES 3.00 (`#version 300 es`).

## License

MIT, see [LICENSE](LICENSE).
