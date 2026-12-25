#!/bin/bash
set -eu

DOTFILES="$HOME/dotfiles"

# 既存のファイルは日時付きの .bak に退避してからリンクする
link() {
	local src=$1 dest=$2
	if [ -L "$dest" ];
	then
		[ "$(readlink "$dest")" = "$src" ] && return
		rm "$dest"
	elif [ -e "$dest" ];
	then
		mv "$dest" "$dest.bak.$(date +%Y%m%d%H%M%S)"
	fi
	mkdir -p "$(dirname "$dest")"
	ln -s "$src" "$dest"
	echo "linked: $dest"
}

cd "$DOTFILES"
git submodule update --init

for file in .[!.]* *;
do
	case "$file" in
		.git|.gitmodules|.config|.codex|iterm2|install.sh|README.md) continue ;;
	esac
	link "$DOTFILES/$file" "$HOME/$file"
done

# ~/.config/claude と ~/.codex には実行時のファイルが書かれるので、ディレクトリごとはリンクしない
for file in .config/*;
do
	[ "$file" = .config/claude ] && continue
	link "$DOTFILES/$file" "$HOME/$file"
done
for file in .config/claude/CLAUDE.md .config/claude/agents/* .config/claude/skills/* .codex/AGENTS.md;
do
	link "$DOTFILES/$file" "$HOME/$file"
done

# email はリポジトリに含めず、.gitconfig から include するマシンごとのファイルに置く
if [ ! -e "$HOME/.gitconfig.local" ];
then
	read -r -p "git user.email: " email
	if [ -n "$email" ];
	then
		printf '[user]\n\temail = %s\n' "$email" > "$HOME/.gitconfig.local"
	else
		echo "skipped. set email in ~/.gitconfig.local later."
	fi
fi

echo enjoy!
