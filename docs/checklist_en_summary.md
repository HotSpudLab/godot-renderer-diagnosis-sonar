# Renderer Sonar 3D sample checklist

Use this checklist with the repository's sample scene. To capture your own game with F2, see the [snapshot guide](snapshot.md).

For Godot 4.8. Compare the same scene, same camera, same resolution across renderers, one item at a time. Record whether your project was newly created in 4.8 or migrated, because some defaults differ (for example multi-bounce AO).

The feature list includes information from Godot's official documentation. See the [verification summary](verification_log.md) for measured observations and untested details.

Scope: editor visual differences only. Performance, export, consoles and real-device behaviour are out of scope. This is not an automatic fixer.

1. **Unavailable or differently implemented features (including glow)**
   - Forward+ only: SSIL, SSR, SDFGI, VoxelGI, volumetric fog / FogVolume, TAA, FSR2, contact shadows.
   - SSAO exists in Forward+ and Compatibility (simplified, fewer settings) but not Mobile.
   - Glow exists everywhere but implementations differ. Compatibility always blends with Screen; Mobile has lower range. Defaults changed in 4.6, so old tuning values are suspect.
   - FXAA/SMAA are absent in Compatibility. Decals work in Compatibility since 4.8, with count limits.

2. **Shader foundation**
   - Forward+ / Mobile use RenderingDevice (Vulkan / Direct3D 12 / Metal); Compatibility uses OpenGL.
   - Compute shaders, RenderingDevice and CompositorEffects are unavailable in Compatibility. GPU particle trails and SDF collision are also absent.
   - Check that the project did not silently fall back to Compatibility. Forward+ and Mobile can also differ in which buffers a custom compositor can access (see trap 3).

3. **Depth**
   - NDC z range differs (Vulkan-based [0,1], OpenGL [-1,1]). On Compatibility, transform depth with `depth * 2.0 - 1.0` or world-position reconstruction shifts. Example: water foam covering the whole surface. Branch with `CURRENT_RENDERER`.
   - All three renderers use reverse Z (near = 1, far = 0). Check NDC range, depth-buffer precision and camera near/far settings.
   - For depth-reading `CompositorEffect`s, compare 3D MSAA OFF/ON, callback stage, `access_resolved_depth` set before rendering, and the actual sampled depth. A valid texture handle does not ensure usable samples. Other buffer requests can affect depth availability; keep them fixed during comparisons.
   - In the [Godot 4.8 desktop D3D12 probe](verification_log.md#s48-c1--independent-depth-resolve-retest), Forward+ with MSAA 2x returned usable depth when resolved depth was requested. Mobile with MSAA 2x warned about unsupported compositor-depth resolve and returned zero with either flag; disabling MSAA recovered usable depth. A separate Forward+ 4x test with `needs_normal_roughness` also made depth usable. This is a tested compositor-buffer case; check your own stage and renderer.

4. **Tint and colour conversion**
   - Compatibility does not use internal HDR; its colour handling differs from Forward+ and Mobile. Use Color for colour inputs and `source_color` for colour textures and uniforms. If conversion is suspected, use an unshaded material to compare inputs and isolate tonemapping, lighting and fog individually.

5. **Fog and ambient light**
   - There are observed examples of the same fog settings looking stronger, and sky ambient light differing, between renderers. A common approach is per-renderer multipliers (sky light, saturation, contrast, fog) on top of a shared environment.
   - Volumetric fog blending changed in 4.6 (Forward+ only). In 4.8, fog also affects sky reflections.

6. **Vertex colour and lights**
   - Vertex colour and shadowed lights can look brighter on Compatibility. Hiding lights helps isolate whether it is lighting treatment.
   - For a non-integer exponent, `pow()` with a negative base has an undefined result (which can include NaN). HDR + glow can spread the artefact, and lower-precision buffers may mask it. Clamp with `max(..., 0.0)`.
   - Light count limits differ per renderer.

7. **Shadows**
   - Check PSSM configuration, shadow atlas limits and filtering. In 4.8, directional-light PCSS and contact shadows are Forward+ only; omni/spot-light PCSS is available in Forward+ and Mobile.
   - Look at mid-distance sharpness, contact-area darkness, and whether softness changes with distance.

## Reporting back

Share observations from the sample in this repository's Issues.

- Renderer pair (e.g. Forward+ -> Compatibility)
- Godot version (newly created or migrated, if known)
- Trap number (1-7)
- One line
- Screenshot optional

Items based on observed examples may not occur in every scene.
