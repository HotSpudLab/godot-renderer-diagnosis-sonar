# Renderer Sonar · Godot 4.8

開発中のゲームで **F2** を押すと、ゲーム画面と描画設定を1フォルダに保存します。調査したい瞬間を選び、記録を画像ビューアやテキストエディタで開けます。比較したい場合は同じ場面を撮り直し、2組の記録を見比べてください。

## 導入

1. 対象の `project.godot` の隣に `addons` がなければ作成します。リポジトリまたは配布ZIPの `addons` 内から `renderer_sonar` フォルダだけをそこにコピーします。隠しファイルを含め、`local/.gdignore` と `local/.gitignore` を残してください。
2. Godotの「プロジェクト設定」→「グローバル」→「自動読み込み」（Autoload）で `res://addons/renderer_sonar/renderer_sonar.gd` を選び、未使用の名前（例 `RendererSonar`）で追加します。`project.godot` に登録が残ります。Pluginsタブでの有効化は不要です。
3. ゲームを実行し、起動時の **SONAR | Ready · F2** を確認します。表示がなければAutoloadの登録と出力ログを確認してください。Readyは起動時の確認結果です。キー競合や撮影時の空き容量は保証しません。
4. ゲームにフォーカスを合わせ、修飾キーを離してF2を押します。SONARの保存通知と出力ログの保存先を確認してください。

F2はゲームにも届きます。ゲームが先に入力を処理すると撮影できない場合があります。競合時はスクリプト冒頭の `CAPTURE_KEY` を、ゲームやエディタで使っていない単独キーに変更し、再起動してください。

保存画像への写り込みを防ぐため、SONARの通知は撮影時に一瞬消え、連続撮影ではちらついて見えることがあります。

## 保存先と記録

既定はOSのピクチャフォルダ内の `Renderer Sonar/<プロジェクト名>/` です。同期対象になっている場合があります。変更する場合だけ、OSのファイル管理画面から `addons/renderer_sonar/local/output.txt` を作り、プロジェクト外にある既存フォルダの絶対パスをUTF-8で1行、引用符なしで記入して再起動します。例は `D:/Captures/MyGame` です。ファイルがない場合と空の場合は既定に戻ります。指定先の入力ミスは自動修正しません。

- **Snapshot saved** で、UTC日時・レンダラー名・連番のフォルダに3ファイルが揃います。
- **Not ready** の場合は、設定と出力ログを確認してゲームを再起動してください。
- **Partial save / Save failed** の場合はログで成否を確認し、書き込み権限や空き容量を確認してください。失敗したファイルが残ることがあります。

`summary.md` は概要、`screenshot.png` はルートViewportの画像、`settings.json` は全観測記録です。フォルダごと移動・改名できます。AIに渡す場合は画像と全記録も含め、画面、プロジェクト名、シーンやノードのパスを共有してよいか確認してください。

## 読み方と制約

- 描画直前に設定を読み、描画後に画像を取得します。キーを押した時点の画面やGPU内部との完全な同期は保証しません。`Indeterminate` はシーンの不在や参照の切り替わりなどで対応を確認できなかった記録です。同じリソース内での値の変更は検知できない場合があります。
- **`Configured values` は撮影時に読み取った設定値です。** 例えば `MSAA 2D` が `4x` でも、そのレンダラーが対応し、実際に4xで描画したかは分かりません。対応を調べるときは `Render` 欄と同じ起動時のGodotの警告を照合してください。警告がなくても適用の証明にはなりません。
- `settings.json` ではプロジェクト設定（`project_settings_with_overrides`）と実行中の `viewport` を比較できます。概要のMSAAは後者です。World・Camera・フォールバックの設定も分けて記録します。JSONの列挙値はGodot 4.8の数値です。参照の `null` は未設定、`unavailable` は取得不能です。
- ライトはルートと同じWorld3DのLight3Dノードが対象です。非表示を含み、別Worldは件数だけ残します。2Dは主に画像と共通描画設定を扱います。Light2D、内部ノード、RenderingServerで直接作られた光源、個別の材質やシェーダーパラメータは収集しません。
- 手動撮影時に同期処理が走ります。大きな画像やシーン、遅い保存先では一時的にゲームが止まることがあります。

## 撤去・配布前

ゲームを止め、Autoloadの登録を解除してから、`addons/renderer_sonar` だけを削除します。ほかのアドオンを含む `addons` 自体は残してください。プロジェクト外の記録は残ります。書き出したDebug版・Release版では観測を開始しませんが、登録やスクリプトは配布物に残り得ます。既に追跡済みの個人設定、Gitの強制追加、フォルダの直接圧縮は除外ファイルで保護できません。

---

## English quick start

Create `addons` beside `project.godot` if needed. Copy only the `renderer_sonar` folder from the `addons/` directory in the repository or distribution ZIP into it, including the two hidden files under `local/`. Register `res://addons/renderer_sonar/renderer_sonar.gd` under Project Settings → Globals → Autoload using an unused name. No activation in the Plugins tab is required. Run the game from Godot 4.8, check for **SONAR | Ready**, then press **F2** in the game. If it conflicts, edit `CAPTURE_KEY` and restart. The game still receives the key. The notice may flicker during successive captures.

Look under Pictures → Renderer Sonar → project name, or check the Output panel. To change the destination, create `addons/renderer_sonar/local/output.txt` with one existing absolute directory outside the project, then restart. Check cloud sync before capturing. Review images, names and paths before sharing the folder.

Open `summary.md`, `screenshot.png` and `settings.json` together. Settings are sampled before drawing and the root viewport is read afterwards. Exact correspondence is unverified. Review timing warnings.

**Configured values** report settings sampled at capture time. For example, MSAA 2D can read `4x` even if the renderer does not support it. Check the `Render` line against Godot warnings from the same run. Silence does not confirm that the effect was applied. The summary uses the running `viewport` for MSAA. Compare it with `project_settings_with_overrides` in the JSON.

Light counts include hidden nodes and cannot establish which lights affected the image. Materials, shader parameters and Light2D are outside the scope.

Before distributing, stop the game, unregister the Autoload and remove only `addons/renderer_sonar`. Keep the parent `addons` folder. Exported games skip observation but may still contain the script. Existing snapshots remain outside the project.
