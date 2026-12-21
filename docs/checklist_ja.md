# レンダラー診断ソナー

Godotでレンダラーを変えたら、3Dシーンの見た目が変わってしまったときの原因を切り分けるためのチェックリストです。
前提バージョン：Godot 4.8。バージョンが違う場合は、機能の有無が変わっていることがあります。機能一覧は公式資料による項目も含み、個別実測と未検証項目は[検証概要](verification_log.md)に記載しています。

## 対象
すでにGodotで3Dシーンを作っていて、Forward+／Mobile／Compatibilityのどれかで見た目が崩れた経験がある人。

## 範囲外
パフォーマンス、エクスポート、コンソール、実機の保証は含みません。エディタ内の見た目の差だけが対象です。

## 診断チェックリスト

同じシーン、同じカメラ、同じ解像度で、レンダラーを変えて比べること。1つずつ確認してください。
プロジェクトがGodot 4.8で新規作成したものか、旧バージョンから移行したものかも記録してください。マルチバウンスAOの既定が違うため、同じ4.8でも見た目が変わることがあります。

1. **使えない機能・実装が違う機能がないか（グロー含む）**
   - Forward+のみ：SSIL、SSR、SDFGI、VoxelGI、ボリューメトリックフォグ／FogVolume、TAA、FSR2、コンタクトシャドウ。
   - SSAOはForward+とCompatibility（簡易版、調整項目が少ない）にあるが、Mobileには無い。
   - グローは全対応だが実装が違う。Compatibilityは別実装でブレンド常時Screen、Mobileはレンジが低く見え方が変わる。4.6で既定値が変わったため、古い調整値は疑う。
   - FXAA／SMAAはCompatibilityに無い。Decalは4.8からCompatibilityでも出るが枚数上限がある。

2. **シェーダーの土台が違うか**
   - Forward+／MobileはRenderingDevice（Vulkan／Direct3D 12／Metal）、CompatibilityはOpenGL。
   - コンピュートシェーダー、RenderingDevice、CompositorEffectはCompatibilityで使えない。GPUパーティクルのトレイル／SDF衝突も無い。
   - 意図せずCompatibilityへ自動フォールバックしていないか確認する。Forward+とMobileでも、カスタムCompositorが参照できるバッファは異なる場合がある（罠3）。

3. **深度を使っているか**
   - NDCのz範囲が違う（Vulkan系[0,1]、OpenGL[-1,1]）。Compatibilityでは深度を `depth * 2.0 - 1.0` 側に変換しないと、ワールド位置の復元がずれる。例：水の泡が全面真っ白になる。`CURRENT_RENDERER` で分岐できる。
   - 全レンダラーがreverse Zを採用（近い面が1、遠い面が0）。NDCの範囲・深度バッファの精度・カメラのnear/farを確認する。
   - 深度を読む `CompositorEffect` では、3D MSAAのON/OFF、callback stage、描画開始前の `access_resolved_depth`、実際に読める深度値を確認する。有効なテクスチャハンドルでも深度値が有効とは限らない。他のバッファ要求で結果が変わることがあるため、比較中は固定する。
   - [Godot 4.8のデスクトップD3D12検証](verification_log.md#s48-c1--independent-depth-resolve-retest)では、Forward+のMSAA 2xは深度解決要求で深度が復帰した。MobileのMSAA 2xはCompositor向け深度解決が非対応と警告され、要求の有無にかかわらず深度が0だった。MSAA OFFでは有効深度を取得できた。Forward+の4xでは `needs_normal_roughness` でも深度が取得できた。自分のrenderer・stageと実際の読み取り値を確認すること。

4. **色が変換されているか**
   - Compatibilityは内部HDRを使わず、Forward+／Mobileと色の扱いが異なる。色入力はColor、色テクスチャと色uniformは `source_color` を指定する。変換の重複や欠落が疑わしい場合はunshadedの材質で入力色を比較し、トーンマッピング・照明・フォグを個別に切り分ける。

5. **フォグと環境光が違うか**
   - 同じ設定でもフォグの効きや空の環境光が違って見える実例がある。対策の考え方：共有の環境の上に、レンダラー別の倍率（空光、彩度、コントラスト、フォグ）を載せる。
   - ボリューメトリックフォグは4.6でブレンドが変わり明るくなった（Forward+のみ）。4.8でフォグが空の反射にも効く。

6. **頂点色とライトが違うか**
   - Compatibilityでは頂点色や影付きライトが明るく見えることがある。ライトを隠して比べると、ライティングの扱いの差かどうか切り分けられる。
   - 非整数の指数を使う `pow()` に負の値が入ると結果が未定義（NaNなど）になり得る。HDR＋グローで異常が広がる場合や、低精度のバッファで症状が目立たない場合がある。`max(..., 0.0)` で潰す。
   - ライト数の上限がレンダラーで違う。

7. **影が違うか**
   - PSSM設定、シャドウアトラス上限やフィルタリングを調べる。4.8ではDirectionalLightのPCSSとコンタクトシャドウはForward+のみ、OmniLight／SpotLightのPCSSはForward+とMobileで使える。
   - 中距離のシャープさ、接触部の濃さ、柔らかさの距離変化を見る。

## 反応の送り先

再現した診断項目や観測結果は [GitHub Issues](https://github.com/HotSpudLab/godot-renderer-diagnosis-sonar/issues) へお知らせください。配布先は [Godot Asset Store](https://store.godotengine.org/asset/hotspudlab/renderer-diagnosis-sonar/) です。

## 返信の型

「自分のシーンでも同じ現象が出た」ときは、次の型で教えてください。スクリーンショットは任意です。

- レンダラーの組み合わせ（例：Forward+ → Compatibility）
- Godotのバージョン（プロジェクトが新規作成か移行かも分かれば）
- 当たった罠の番号（下の対応表の1〜7）
- 一言（「同じ現象が出た」だけでもよい）

### 罠の番号対応表

- 1：使えない機能・実装が違う機能（グロー含む）
- 2：シェーダーの土台
- 3：深度
- 4：tint・色変換
- 5：フォグ・環境光
- 6：頂点色・ライト
- 7：影

## 明記する制限
- エディタ内の見た目の差だけを対象とする。実機やコンソールでの動作は保証しない。
- 自動で全部直すものではない。「ここが違う、ここをこう調整する」を示すもの。
- 実例に基づく項目は、すべてのシーンで同じように起こるとは限らない。
