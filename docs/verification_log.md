# Verification summary

Godot 4.8 stable (`6b1d9928d`), Windows 10, NVIDIA GeForce RTX 2060 (621.01). Forward+ and Mobile used D3D12; Compatibility used OpenGL. The desktop observation scene was tested at 1280 × 720, and the independent depth probe at 640 × 360. These tests describe the stated configurations.

## Observation scene (0.1.1)

The redesigned observation platform ran successfully under Forward+, Mobile and Compatibility with identical project settings and 3D MSAA 4x at 1280 × 720. See the [three-renderer comparison](../screenshots/redesign/comparison_3renderers.png) and [retest runtime evidence](evidence/S48-B3/runtime.log). All seven labels and actual renderer/driver displays appeared. The forward renderer's viewport was checked at three window sizes (1280 × 720, 960 × 540, 1024 × 768); each retained the same logical 1280 × 720 viewport and pixel-identical render.

| Diagnostic topic | Verified observation and limitation |
|---|---|
| 1 Features | Glow-off and decal-hide controls changed all three renderers. SSAO-off changes Forward+ and subtly Compatibility; Mobile reports unavailability and its control does not change the sampled region. Feature limits are not all independently tested. |
| 2 Rendering foundation | Actual renderer and driver appear in the scene and match runtime logs. The reference object does not exercise every shader feature or fallback. |
| 3 Depth | Compatibility renderer-branch OFF turns the water nearly white; ON restores the original water and local foam exactly. Forward+ and Mobile basin pixels do not change during this toggle. All three use reverse Z. See the separate compositor probe for another depth access path. |
| 4 Colour | A neutral-tint control changes the tinted sphere on all renderers. Lighting and fog also contribute to the scene. Duplicate conversion or rounding mechanisms have not been established. |
| 5 Fog and ambient | Fog-off and ambient-off change the selected pillar region in all three. Sky and volumetric fog are not part of this sample. |
| 6 Vertex colour and lights | The safe pow gradient rendered in all three; disabling the direct light changes it. The intentionally unsafe optional pow toggle stayed OFF. Undefined pow and light-count limits were not tested. |
| 7 Shadows | Directional shadow-off controls show a visible contribution across all three. Individual split, PCSS, atlas and contact-shadow mechanisms were not independently isolated. |

The earlier sample and all revised controls preserve the same diagnostic scope. The 0.1.1 scene changes improve legibility; the diagnostic shaders are unchanged. The selected compositor regression below confirms that the main scene scaling does not alter the separate probe's 640 × 360 render. The included runtime log records the actual measured regions, numeric differences, and the known environment and Mobile availability warnings.
## Practical field observations

Independent controls in real projects demonstrated useful diagnostic approaches:

- A minimal CanvasItem reading the screen texture and adding a constant reproduced a small renderer-dependent colour-step difference.
- Disabling shadows and direct lighting in a matched, effect-OFF comparison substantially reduced a renderer difference. A separate control isolated ambient lighting as a major contributor.
- A depth-dependent effect stopped working with MSAA in one configuration and recovered after resolved depth was requested. In another configuration, requesting the normal/roughness buffer made usable depth available even with the explicit resolve flag disabled.

Some engine-version, Web-export and same-renderer state-history differences could not be explained by the checklist. They are outside Sonar's current editor-renderer diagnosis scope. Their internal mechanisms and product compatibility decisions are not established by Sonar.

## S48-C1 — independent depth-resolve retest

The [fixture script](../scripts/depth_resolve_probe.gd) constructs three opaque boxes in a separate scene and copies sampled depth from a custom compositor callback into a float texture. GPU readback measures each depth value; a regular scene image and a scaled grayscale depth image provide visible evidence. All 14 planned/additional runs completed successfully under the stated conditions. The older version controls used Godot 4.7.2.

| Test | MSAA | Resolve false / true (nonzero depth samples) |
|---|---|---|
| 4.8 Forward+, POST_TRANSPARENT | OFF | 7,710 / 7,710 |
| 4.8 Forward+, POST_TRANSPARENT | 2x | 0 / 7,866 |
| 4.8 Mobile, POST_TRANSPARENT | OFF | 7,710 / 7,710 |
| 4.8 Mobile, POST_TRANSPARENT | 2x | 0 / 0 (unsupported compositor-depth resolve warning) |
| 4.8 Forward+, POST_OPAQUE | 2x | 0 / 7,866 |
| 4.7.2 Forward+, POST_TRANSPARENT | 2x | 7,866 / 7,866 |

Two additional Forward+ 4x controls held resolved-depth request false and alternated the normal/roughness request false/true: 0 / 7,939 nonzero depth samples.


For 0.1.1, the independent probe explicitly disables the main observation scene's fixed viewport scaling. Six additional fresh 4.8 runs at 640 × 360, POST_TRANSPARENT, reproduced the earlier controls: Forward+ MSAA OFF (no request) 7,710, 2x false/true 0/7,866; Mobile OFF (no request) 7,710, 2x false/true 0/0. All 230,400 samples per run were finite. See [0.1.1 runtime regression evidence](evidence/S48-B3/runtime.log).
Evidence: [all images](evidence/S48-C1/comparison.png), [conditions and measurements](evidence/S48-C1/conditions.json), [runtime log](evidence/S48-C1/runtime.log).

For the main renderer comparison, run these as fresh processes, choosing separate writable output directories. Commands assume the Godot 4.8 CLI is available, and the current directory is the project root.

```text
godot --path . --script res://scripts/depth_resolve_probe.gd --rendering-method forward_plus --rendering-driver d3d12 --resolution 640x360 -- <output-directory> --msaa2 --resolve
```

Change the rendering method to `mobile` for the other renderer. Omit `--resolve` for a no-request comparison and `--msaa2` for MSAA OFF. Other fixture options: `--post-opaque`, `--msaa4`, `--normals`.

The actual renderer, stage, buffer requests, callback execution, depth values and file results are recorded in JSON. The tests establish a conditional difference between the two rendering methods, with a normal control and visible opaque geometry in each failure case. Other drivers, real mobile devices and additional stages/MSAA levels remain unverified.

The documented API and rendering method reference can be found in [CompositorEffect](https://docs.godotengine.org/en/4.8/classes/class_compositoreffect.html), [RenderSceneBuffersRD](https://docs.godotengine.org/en/4.8/classes/class_renderscenebuffersrd.html), and [the renderer overview](https://docs.godotengine.org/en/4.8/tutorials/rendering/renderers.html).
