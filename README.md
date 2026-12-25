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
- .config/gh, .config/karabiner
	- ディレクトリごとリンクする。`hosts.yml` と Karabiner の `automatic_backups/` はマシンごとのファイルなので `.gitignore` で除外している
- iterm2
	- iTerm2 の Settings → General → Settings で「Load settings from a custom folder or URL」にこのフォルダを指定する。`~` にはリンクしない
- .codex/AGENTS.md
	- Claude Code と Codex の共通ルール。Codex は `~/.codex/AGENTS.md` を直接読み、Claude Code は CLAUDE.md から `@` で読み込む
