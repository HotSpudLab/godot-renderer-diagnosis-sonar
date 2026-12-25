# Changelog

## Unreleased

- Renamed Renderer Diagnosis Sonar to Renderer Sonar. Godot now uses the new project name for its default user-data folder. Earlier outputs remain in the old folder.
- Added the manual F2 snapshot preview for editor-launched development runs. Each capture stores a PNG, Markdown overview and full JSON observations together.
- Added explicit limits to the snapshot overview and guide. Sampled settings do not establish renderer support or effect application, and light counts do not establish image contribution.

## 0.1.2

- Corrected the publisher attribution in the MIT copyright notice. Runtime behavior and diagnostic evidence are unchanged.

## 0.1.1

- Redesigned the seven-station observation scene as a compact 3D platform with readable labels, a clearer renderer/driver display and stronger visual contrast.
- Kept the same diagnostic shaders and safe toggle defaults, with fixed 1280x720 viewport scaling for comparisons.
- Reverified the updated scene and its controlled observation examples on Godot 4.8 desktop Forward+, Mobile and Compatibility.

## 0.1.0 (first candidate, not a separate GitHub release)

- Initial seven-topic observation scene, Japanese checklist, English summary, and independent compositor-depth CLI probe.
- Verified on Godot 4.8 Windows with D3D12 and OpenGL; see the verification log.
