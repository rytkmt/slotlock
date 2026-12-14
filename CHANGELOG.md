# Changelog

このファイルは slotlock の主な変更を記録します。
形式は [Keep a Changelog](https://keepachangelog.com/ja/1.1.0/) に、
バージョニングは [Semantic Versioning](https://semver.org/lang/ja/) に従います。

## [Unreleased]

## [0.5.0] - 2026-12-14

### Added

- Release に linux/arm64、darwin/amd64、darwin/arm64 のバイナリを添付
  （資産名 `slotlock_<os>_<arch>`）
- Release に `checksums.txt`（sha256sum 形式）を添付

### Changed

- Release のビルドを linux/amd64 のみから4プラットフォーム（linux/darwin × amd64/arm64）に拡張。
  従来の資産名 `slotlock`（= `slotlock_linux_amd64`）と `slotlock-herdr` も引き続き添付する
- README の「インストール」節に、対応プラットフォームと資産名の表、`uname` から資産名を組み立てる例を追加

## [0.4.0] - 2026-10-17

### Added

- `force-release` サブコマンドを追加。`--scope S --slot N` で番号を指定して割り当てを
  強制解放する。key がわからなくなったときの復旧用（`release` は key 指定）

### Changed

- README のリリース手順のタグ例を `<version>` プレースホルダ表記に変更

## [0.3.0] - 2026-10-16

### Added

- `acquire` サブコマンドを追加。`(scope, key)` にスロット番号を確保（永続割り当て）して
  番号を1行出力する。`run` と違い flock は掴まずコマンドも実行しない。`get`（参照のみ）と
  違い、未割り当てなら新規に確保する

## [0.2.1] - 2026-10-15

### Changed

- `slotlock-herdr` が任意のサブコマンドを受け付けるようになった。`list` / `help` は
  key を使わないため `--key` の自動補完を行わない

## [0.2.0] - 2026-10-15

### Added

- `get` サブコマンドを追加。`(scope, key)` に割り当て済みの番号を1行出力する（参照のみ）

### Changed

- README を初見の読み手向けに全面的に書き直し

## [0.1.0] - 2026-10-15

### Added

- 初版。`run` でスロットを確保し `SLOT_NUMBER` を入れてコマンドを実行する
- 割り当ての永続化（SQLite）と同時実行の排他（flock）の2層構造
- TTL による古い割り当ての遅延再利用
- `list` / `release` サブコマンド
- `slotlock-herdr` ラッパースクリプト
- `v*` タグ push でバイナリをビルドし Release に添付する GitHub Actions ワークフロー

[Unreleased]: https://github.com/rytkmt/slotlock/compare/v0.4.0...HEAD
[0.4.0]: https://github.com/rytkmt/slotlock/compare/v0.3.0...v0.4.0
[0.3.0]: https://github.com/rytkmt/slotlock/compare/v0.2.1...v0.3.0
[0.2.1]: https://github.com/rytkmt/slotlock/compare/v0.2.0...v0.2.1
[0.2.0]: https://github.com/rytkmt/slotlock/compare/v0.1.0...v0.2.0
[0.1.0]: https://github.com/rytkmt/slotlock/releases/tag/v0.1.0
