# `nanai-ghost`

伺か（Ukagaka）ベースウェア **SSP** および互換ベースウェア **[Nanai Android Mascot (`nam`)](https://github.com/nanaisisi/nanai-android-mascot)** の動作確認・表現実験・ベンチマークを目的としたオリジナルゴースト・追加シェル資産リポジトリです。

## 収録コンテンツ

| パス | 種別 | 概要 |
| :--- | :--- | :--- |
| `mock_nanai/` | リファレンスゴースト | `nam` 標準・動作確認用ゴースト（ちぇっか／てすた、里々辞書・シェル・SVG ソース付き）。 |
| `ai_desktop/` | 追加シェル / ゴースト | `mock_nanai` 互換サーフェス構成の SIMPLE 2000 シリーズ「AI」試作。 |
| `simple2000/concent/` | 追加シェル / ゴースト | 壁面コンセント・電源タップ（`bindgroup` 着せ替え構成）。 |
| `simple2000/nae/` | 追加シェル / ゴースト | 植木鉢の燕麦（成長段階・分岐サーフェス構成）。 |
| `simple2000/pc/` | 追加シェル / ゴースト | デスクトップ PC（UOS、ケース・パーツ `bindgroup` 構成）。 |
| `simple2000/server_rack/` | 追加シェル / ゴースト | 16U サーバーラック（ユニット・UPS `bindgroup` 構成）。 |
| `simple2000/terminal/` | 追加シェル / ゴースト | レトロ CRT / モダン / テレタイプ端末シェル。 |
| `docs/` | 設計メモ | `nae` 設計・SHIORI 選定比較・`Bad Apple!!` ベンチマーク計画。 |

## ライセンス・第三者権利表記

### 1. 本リポジトリのオリジナル資産

本リポジトリに含まれるオリジナルのゴースト辞書・シェル画像（SVG / PNG）・設定ファイル・スクリプト・ドキュメントは、以下のデュアルライセンスのもとで公開されています。

- [Apache License, Version 2.0](LICENSE-APACHE)
- [MIT License](LICENSE-MIT)

### 2. SHIORI エンジン（里々 / `satori.dll`）

本リポジトリのゴースト群は SHIORI として **里々（`satoriya-shiori`）** を使用します（`satori.dll` 本体は `.gitignore` によりリポジトリへ直接コミットせず、CI および配布パッケージ構築時に取得します）。

- **リポジトリ**: [ukatech/satoriya-shiori](https://github.com/ukatech/satoriya-shiori) / [ukatech/satori-docs](https://github.com/ukatech/satori-docs)
- **ライセンス**: **BSD 2-Clause License**（全文は `mock_nanai/ghost/master/satori_license.txt`）
- **著作権表示**:
  - Copyright (c) 2001-2005, Kusigahama Yagi.
  - Copyright (c) 2006-, SEIBIHAN.
- **配布時の注意**: `satori.dll` を同梱して `.nar` 等を配布する際は、`satori_license.txt`（BSD 2-Clause 全文）を必ず同梱してください。

### 3. 参照仕様書・公式ドキュメント

- **UKADOC（伺か仕様書 `ukadoc-spec` / SSP の使い方ヘルプ `ukadoc-ssp`）**:
  - **原著作者クレジット**: **UKADOC project**（[UKADOC Spec](https://ukatech.shillest.net/ukadoc-spec/) / [SSP ヘルプ (`ukadoc-ssp`)](https://ukatech.shillest.net/ukadoc-ssp/)）
  - **ライセンス**: [クリエイティブ・コモンズ 表示 4.0 国際（CC BY 4.0）](https://creativecommons.org/licenses/by/4.0/deed.ja)
  - **SSP 本体**: 著作権は C.Ponapalt / DOIchan! に帰属するフリーウェア（[SSP の基本情報](https://github.com/ukatech/ukadoc-ssp/blob/main/about/ssp.md)）。
- **開発支援スキル**: [ukatech/ukagaka-developer](https://github.com/ukatech/ukagaka-developer)（The Unlicense）
