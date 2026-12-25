<p align="center">
  <img src="screenshots/store/renderer-sonar.png" width="360" alt="Renderer Sonar">
</p>

<p align="center">
  <strong>Godot 4.8 · Development preview</strong> · <a href="#レンダラーソナー">日本語</a> · <a href="docs/snapshot.md#english-quick-start">Setup guide</a>
</p>

Press **F2** while testing your game from the Godot editor. Renderer Sonar saves the game view and sampled rendering settings together so you can investigate what you saw.

![The SONAR Ready notice appears in the game. Press F2 to capture the view.](screenshots/store/01-ready.png)

| [One capture, three files](screenshots/store/02-folder.png) | [Reading a snapshot](screenshots/store/03-settings.png) |
| --- | --- |
| [![One folder contains the PNG, Markdown summary and JSON observations.](screenshots/store/02-folder.png)](screenshots/store/02-folder.png) | [![3D MSAA appears as 4x in the summary and 2 in the JSON. Actual use is unverified.](screenshots/store/03-settings.png)](screenshots/store/03-settings.png) |

The lighthouse scene illustrates a capture. It is not included in the repository sample.

## Take your first snapshot

1. Copy [`addons/renderer_sonar`](addons/renderer_sonar) from this repository into the same location in your project, including the hidden files in `local/`.
2. In **Project Settings → Globals → Autoload**, add `res://addons/renderer_sonar/renderer_sonar.gd` as `RendererSonar`.
3. Run your game from the editor. When **SONAR | Ready** appears, focus the game and press **F2**. The game also receives the key.

Look in **Pictures → Renderer Sonar → your project name** by default. See the [snapshot guide](docs/snapshot.md#english-quick-start) to change the key or destination, or remove Sonar.

Each capture folder contains:

- `screenshot.png` — an ordinary image file
- `summary.md` — a short overview for people
- `settings.json` — the full sampled observations for people or tools

You can open these files after removing Sonar. **Configured values** describe the settings Sonar read. For example, `4x` in the summary and `viewport.msaa_3d = 2` in the JSON describe the same setting. Neither confirms that the renderer applied it. Check Godot's warnings from the same run.

## Reference scene

Open `project.godot` at the root of this repository in Godot 4.8 and run the main scene to explore seven rendering topics. It is reference material, separate from the snapshot installation path. Use its [Japanese checklist](docs/checklist_ja.md) or [English summary](docs/checklist_en_summary.md), and [view the scene across three renderers](screenshots/redesign/comparison_3renderers.png). Its unsafe `pow` toggle is off by default. Enabling it can cause flashing.

## Scope

Renderer Sonar is for editor-launched development runs in Godot 4.8. It has been exercised on Windows with an NVIDIA GeForce RTX 2060 using Forward+, Mobile and Compatibility. Exported builds, consoles, real mobile hardware, performance measurement and automatic diagnosis are outside the current scope.

Materials, shader parameters, Light2D and server-only lights are outside a snapshot. Light counts do not establish which lights affected the saved image.

## Source and feedback

The source is available under the [MIT license](LICENSE). The store listing and release package are in preparation.

When reporting an issue, include the Godot version, renderer, graphics driver if known and a short description. Check the image, project name, scene and node paths for private information before sharing a capture.

AI assisted with code, documentation, illustrations and verification under human direction.

---

# レンダラーソナー

**Godot 4.8向け開発プレビュー版です。** エディタからゲームを実行中、調べたい瞬間にF2を押すと、PNG・人間向けの概要・取得した描画設定を1つのフォルダに保存します。観測値とその限界を残すツールです。原因の断定、点数化、描画設定の書き換え、自動修正は行いません。

## 自分のプロジェクトを撮影する

[① 撮影の合図](screenshots/store/01-ready.png) · [② 保存フォルダ](screenshots/store/02-folder.png) · [③ 設定の読み方](screenshots/store/03-settings.png)

1. このリポジトリの [`addons/renderer_sonar`](addons/renderer_sonar) を、`local/` 内の隠しファイルごと自分のプロジェクトの同じ位置にコピーします。
2. 「プロジェクト設定 → グローバル → 自動読み込み」で `res://addons/renderer_sonar/renderer_sonar.gd` を `RendererSonar` として登録します。
3. エディタからゲームを起動し、**SONAR | Ready** が表示されたらゲームにフォーカスを合わせて **F2** を押します。F2はゲーム側にも届きます。

既定の保存先は「ピクチャ → Renderer Sonar → プロジェクト名」です。キーや保存先の変更、撤去方法は[スナップショットの手順](docs/snapshot.md)をご覧ください。画像の灯台は撮影用の作例で、同梱の観測シーンとは別です。

1回の撮影では、次の3ファイルを同じフォルダに残します。

- `screenshot.png` — 一般的なPNG画像
- `summary.md` — 人間向けの概要
- `settings.json` — 人間やツールが読める全観測値

撤去後も通常の画像ビューアとテキストエディタで読めます。3枚目の例では、概要の3D MSAAの `4x` とJSONの `viewport.msaa_3d = 2` は同じ設定を表します。実際に適用されたかは設定値だけでは分かりません。同じ起動時のGodotの警告も確認してください。

## 観測シーン

リポジトリの `project.godot` をGodot 4.8で開いてメインシーンを実行すると、7つの描画テーマを試せます。スナップショットの導入手順とは独立した参考資料です。[日本語チェックリスト](docs/checklist_ja.md)、[英語概要](docs/checklist_en_summary.md)、[3レンダラーの比較画像](screenshots/redesign/comparison_3renderers.png)を参照してください。危険版の `pow` 切り替えは既定でOFFです。有効にすると点滅する可能性があります。

## 範囲

Renderer Sonarは、Godot 4.8のエディタから起動した開発中のゲームを対象とします。Windows・NVIDIA GeForce RTX 2060で、Forward+、Mobile、Compatibilityを確認しています。書き出し済みビルド、コンソール、実機モバイル、性能測定、自動診断は現在の対象外です。

スナップショットはMaterial、Shaderパラメータ、Light2D、RenderingServerだけで作られたライトを収集しません。ライト数から、どのライトが画像へ寄与したかは判断できません。

## ソースとフィードバック

ソースは[MITライセンス](LICENSE)です。配布パッケージとストア公開は準備中です。

不具合を報告する際は、Godotの版、レンダラー、分かればドライバー、短い説明を添えてください。撮影フォルダを共有する前に、画像、プロジェクト名、シーンやノードのパスに非公開情報が含まれていないか確認してください。

コード・文書・イラストの制作と検証には、人間の指示のもとでAIの補助を使用しました。
