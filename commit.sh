#!/bin/sh
set -e

cd "$(dirname "$0")"
git add -A

if git diff --cached --quiet; then
    printf '%s\n' 'Nenhuma alteração para commitar.'
    exit 0
fi

git commit -m "${*:-Atualiza arquivos do repositório}"

git push
