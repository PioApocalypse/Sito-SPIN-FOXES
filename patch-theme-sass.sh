#!/bin/sh
# Uso: sh patch-theme-sass.sh /percorso/a/assets/scss   (NON la cartella bootstrap)
set -e
cd "$1"
for f in $(grep -rlE '\b(lighten|darken)\(' --include='*.scss' . | grep -v '^./bootstrap/'); do
  sed -i -E 's/\blighten\(([^,()]+), *([0-9.]+%)\)/color.adjust(\1, $lightness: \2)/g;
             s/\bdarken\(([^,()]+), *([0-9.]+%)\)/color.adjust(\1, $lightness: -\2)/g' "$f"
  sed -i '1i @use "sass:color";' "$f"
  echo "patchato: $f"
done
