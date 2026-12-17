#!/bin/sh
# Uso: sh patch-bootstrap-sass.sh /percorso/a/scss/bootstrap
set -e
D="$1"
F="$D/_functions.scss"
R="$D/vendor/_rfs.scss"

# 1) @use in cima (prima di qualsiasi regola)
for f in "$F" "$R"; do
  sed -i '1i @use "sass:math";\n@use "sass:color";' "$f"
done

# 2) funzioni di colore globali -> color.channel (arrotondate)
sed -i -E 's/\b(red|green|blue)\(\$(value|color)\)/math.round(color.channel($\2, "\1", $space: rgb))/g' "$F"
sed -i 's/opacity(\$foreground)/color.channel($foreground, "alpha")/' "$F"

# 3) divide() -> math.div (corpo della funzione sostituito)
for f in "$F" "$R"; do
  python3 - "$f" <<'PY'
import re, sys
p = sys.argv[1]
s = open(p).read()
s = re.sub(r'(@function divide\(\$dividend, \$divisor, \$precision: 10\) \{).*?\n\}\n',
           r'\1\n  @return math.div($dividend, $divisor);\n}\n', s, count=1, flags=re.S)
open(p, 'w').write(s)
PY
done
