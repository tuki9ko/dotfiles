#!/bin/bash

cd $HOME

while read -d $'\0' file;
do
	if ! echo $file | grep \.git$;
	then
		ln -s $file -b -S .bak
	fi
done < <(find dotfiles -mindepth 1 -maxdepth 1 -print0)

unlink install.sh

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

