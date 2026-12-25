dotfiles
====

dotfiles

## Description

新しい環境作ったらとりあえずクローンしておけば自分にとって最低限オッケーな環境を提供します。

## Install

1. ホームディレクトリでリポジトリをクローン `git clone https://github.com/tuki9ko/dotfiles.git`
2. インストーラ実行 `bash dotfiles/install.sh`（submodule の取得もここでやる）
3. git の email を聞かれるので入力する。`~/.gitconfig.local` に保存される

## Note

- .gitconfig
	- email はマシンごとに `~/.gitconfig.local` に書き、`.gitconfig` から include する
- .config/claude
	- Claude Code の設定。`~/.config/claude` には Claude Code が実行時のファイルを書くので、ディレクトリごとではなく中身を1つずつリンクする
	- `settings.json` や仕事用のスキルは入れていない
