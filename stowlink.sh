#!/usr/bin/env bash
cd "$(dirname "$0")"
find . -type f ! -path './.git/*' ! -name update.sh ! -name README.md ! -name .gitignore | while read -r f; do
    mkdir -p ~/"$(dirname "$f")"
    ln -sf "$PWD/$f" ~/"$f"
done
