#!/usr/bin/env bash
# Merender diagram acuan Sport Space ke docs/uml/png/.
#
#   bash docs/uml/render.sh              -> semua diagram
#   bash docs/uml/render.sh ad1-*.dot    -> hanya berkas tertentu
#
# Berkas .puml dirender PlantUML. Berkas .dot (Activity Diagram dan flowchart)
# dirender Graphviz bawaan PlantUML ke SVG, lalu difoto Chrome headless ke PNG,
# karena Graphviz bawaan itu hanya bisa menghasilkan SVG.
#
# Butuh: Java, plantuml.jar (v1.2026.10, SHA-256 e9bc9e6b...86688), Google Chrome.
set -euo pipefail
cd "$(dirname "$0")"

JAR="${PLANTUML_JAR:-/c/Users/galih/tools/plantuml/plantuml-1.2026.10.jar}"
CHROME="${CHROME:-/c/Program Files/Google/Chrome/Application/chrome.exe}"
SKALA="${SKALA:-1.5}"   # perbesaran PNG hasil Chrome
mkdir -p png

if [ "$#" -gt 0 ]; then berkas=("$@"); else berkas=(*.puml *.dot); fi

puml=(); dot=()
for f in "${berkas[@]}"; do
  case "$f" in
    *.puml) puml+=("$f") ;;
    *.dot)  dot+=("$f") ;;
  esac
done

# PlantUML sekaligus mengekstrak Graphviz ke %TEMP%\_graphviz, jadi selalu jalan dulu.
if [ "${#puml[@]}" -gt 0 ]; then
  # Batas ukuran dinaikkan supaya diagram besar (ERD, Sequence) tidak terpotong di 4096 px.
  java -DPLANTUML_LIMIT_SIZE=16384 -jar "$JAR" -charset UTF-8 -tpng -o png "${puml[@]}"
else
  java -jar "$JAR" -testdot > /dev/null
fi

DOT="$(cygpath -u "$TEMP")/_graphviz/dot.exe"
for f in "${dot[@]}"; do
  nama="${f%.dot}"
  "$DOT" -Tsvg "$f" -o "png/$nama.svg"
  # Ukuran SVG dalam pt -> piksel (96/72), ditambah sedikit ruang.
  read -r w h < <(grep -o '<svg width="[0-9.]*pt" height="[0-9.]*pt"' "png/$nama.svg" \
    | sed -E 's/.*width="([0-9.]+)pt" height="([0-9.]+)pt"/\1 \2/')
  lebar=$(awk -v x="$w" 'BEGIN{printf "%d", x*4/3+4}')
  tinggi=$(awk -v x="$h" 'BEGIN{printf "%d", x*4/3+4}')
  "$CHROME" --headless=new --disable-gpu --hide-scrollbars \
    --force-device-scale-factor="$SKALA" --default-background-color=FFFFFFFF \
    --window-size="$lebar,$tinggi" \
    --screenshot="$(cygpath -m "$PWD/png/$nama.png")" \
    "file:///$(cygpath -m "$PWD/png/$nama.svg")" > /dev/null 2>&1
  echo "png/$nama.png"
done
