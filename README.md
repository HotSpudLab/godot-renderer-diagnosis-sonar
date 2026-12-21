# Renderer Diagnosis Sonar

Version 0.1.2. A free diagnostic checklist and small Godot 4.8 project for investigating visual differences when switching between Forward+, Mobile and Compatibility.

## Download and source

The [Godot Asset Store](https://store.godotengine.org/asset/hotspudlab/renderer-diagnosis-sonar/) is the primary distribution route. The official ZIP for each version is also attached to its [GitHub release](https://github.com/HotSpudLab/godot-renderer-diagnosis-sonar/releases). The Godot project source and documentation are available in this repository under the MIT license.

## How to use

1. Extract the ZIP into a separate directory, open its `project.godot` in Godot 4.8 and run the main scene.
2. Switch renderers in the editor, reopen the project and compare the same scene. The current renderer, graphics driver and Godot version appear at the top. The seven labelled stations use a fixed 1280 × 720 viewport for repeatable comparison, even when the window is resized.
3. Consult the [Japanese checklist](docs/checklist_ja.md) or [English summary](docs/checklist_en_summary.md).
4. Use the depth-branch toggle to compare Compatibility depth reconstruction. The intentionally unsafe pow toggle is OFF by default. Enabling it may cause flashing.

[Compare the actual observation scene across the three renderers](screenshots/redesign/comparison_3renderers.png). The project demonstrates seven diagnostic topics: feature availability, rendering foundations, depth, colour, fog/ambient light, vertex colour/lights and shadows.

An optional [compositor-depth CLI probe](docs/verification_log.md#s48-c1--independent-depth-resolve-retest) demonstrates how MSAA and buffer requests affect the depth available to a custom compositor effect.

## Verification and scope

Developed for Godot 4.8 and tested on Windows with an NVIDIA GeForce RTX 2060, D3D12 (Forward+ and Mobile) and OpenGL (Compatibility). The [verification summary](docs/verification_log.md) includes confirmed observations and limitations.

Sonar helps narrow down possible causes of visual differences in the editor. Performance, exports, game consoles and guarantees on real mobile hardware are outside its scope. Individual feature limits and other graphics drivers have not all been independently tested.

## Reporting

If you encounter a similar issue, share the renderer pair, Godot version, diagnostic item number and a brief description. A screenshot is optional. Report issues or diagnostic observations in [GitHub Issues](https://github.com/HotSpudLab/godot-renderer-diagnosis-sonar/issues). Include the actual rendering driver if known.

AI assisted with code, documentation and verification under human direction.

MIT license. See [LICENSE](LICENSE).

---

# レンダラー診断ソナー

Godot 4.8でForward+／Mobile／Compatibilityの間で見た目が変わる際に、原因調査に使用する無料のチェックリストと観測サンプルです。

[Godot Asset Store](https://store.godotengine.org/asset/hotspudlab/renderer-diagnosis-sonar/) または [GitHub Releases](https://github.com/HotSpudLab/godot-renderer-diagnosis-sonar/releases) から正式版ZIPを取得できます。ソースと文書はこのリポジトリで公開しています。

ZIPを独立したフォルダへ展開し、`project.godot`を開いてメインシーンを実行してください。レンダラーを切り替え、同じ条件で比較します。詳細は[日本語チェックリスト](docs/checklist_ja.md)をご覧ください。

Windows・RTX 2060・D3D12／OpenGLで検証しました。MSAA深度の独立CLIサンプル、観測結果、未検証範囲は[検証概要](docs/verification_log.md)にあります。

エディタ内の視覚差の原因調査が対象です。危険版powは既定OFFで、点滅を生じる可能性があります。

問題や観測結果は [GitHub Issues](https://github.com/HotSpudLab/godot-renderer-diagnosis-sonar/issues) へお寄せください。Godotの版、レンダラーの組み合わせ、可能ならドライバー、診断項目番号、現象の短い説明を添えてください。画像は任意です。

コード・文書・検証には、人間の指示のもとでAIの補助を使用しました。MITライセンス。
