#!/usr/bin/env bash
set -eu
cd "$(dirname "$0")"
SRC="$PWD"

link() {
    dest="$HOME/$1"
    mkdir -p "$(dirname "$dest")"
    # real file/dir already there: back it up instead of overwriting
    if [ -e "$dest" ] && [ ! -L "$dest" ]; then
        mv "$dest" "$dest.bak.$(date +%s)"
    fi
    ln -sfn "$SRC/$1" "$dest"
    echo "linked: ~/$1"
}

# Link every item INSIDE these folders (the folders themselves stay real)
for dir in .config .local; do
    [ -d "$dir" ] || continue
    for item in "$dir"/* "$dir"/.[!.]*; do
        [ -e "$item" ] && link "$item"
    done
done

# Top-level files in ~
for f in .bashrc .xinitrc; do
    [ -e "$f" ] && link "$f"
done
