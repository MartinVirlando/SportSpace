#!/usr/bin/env bash
# Membuat 10 diagram UML Sport Space di Visual Paradigm CE lewat plugin Open API.
#
#   bash docs/uml/vp/jalankan.sh                      -> semua diagram + proyek .vpp
#   bash docs/uml/vp/jalankan.sh ad1-mencari-lapangan -> hanya diagram tertentu (untuk uji)
#
# Visual Paradigm harus TERTUTUP. Hasil ditulis ke folder KELUAR (bawaan: %TEMP%/vp-sport-space).
# Plugin hanya terpasang selama perintah ini berjalan, lalu dicabut lagi.
set -uo pipefail
cd "$(dirname "$0")"; SINI="$PWD"
VP="${VP:-$(cygpath "$LOCALAPPDATA")/Programs/Visual Paradigm CE 18.1}"
JAR="${PLANTUML_JAR:-/c/Users/galih/tools/plantuml/plantuml-1.2026.10.jar}"
KELUAR="${KELUAR:-$(cygpath "$TEMP")/vp-sport-space}"; mkdir -p "$KELUAR/svg" "$KELUAR/kelas"
SEMUA="3.4-use-case,ad1-mencari-lapangan,ad2-bergabung-aktivitas,ad3-reservasi,3.7a-class-model,3.7b-class-mvvm,sd1-mencari-lapangan,sd2-bergabung-aktivitas,sd3-reservasi,3.20-erd"
DAFTAR="${1:-$SEMUA}"

if tasklist | grep -qi "visual paradigm"; then echo "Tutup Visual Paradigm dulu."; exit 1; fi

# 1. Koordinat dari gambar acuan (hanya bila sumbernya berubah), lalu data/*.tsv
for p in ../*.puml ../gaya.iuml; do if [ "$p" -nt "$KELUAR/svg/3.4-use-case.svg" ]; then cp ../*.puml ../gaya.iuml "$KELUAR/svg/"; (cd "$KELUAR/svg" && java -DPLANTUML_LIMIT_SIZE=16384 -jar "$JAR" -charset UTF-8 -tsvg ./*.puml); break; fi; done
ACUAN_SVG="$(cygpath -m "$KELUAR/svg")" node siapkan-data.js > "$KELUAR/data.log" || { cat "$KELUAR/data.log"; exit 1; }
node siapkan-erd.js || exit 1   # ERD bentuk tabel, menggantikan data ERD Chen dari siapkan-data.js
node gaya-lama.js > "$KELUAR/gaya.log" || { cat "$KELUAR/gaya.log"; exit 1; }   # letak dan garis seperti diagram lama di naskah _7

# 2. Kompilasi plugin
rm -f "$KELUAR"/kelas/*.class
javac -encoding UTF-8 --release 11 -Xlint:none -cp "$(cygpath -m "$VP/lib/openapi.jar")" -d "$(cygpath -m "$KELUAR/kelas")" src/BuatDiagram.java 2>&1 | grep -v "^Note"
[ -f "$KELUAR/kelas/BuatDiagram.class" ] || { echo "Kompilasi gagal"; exit 1; }

# 3. Jalankan di salinan proyek dasar
cp "${DASAR:-$SINI/../uji-xml.vpp}" "$KELUAR/dasar.vpp"
printf 'data=%s\nkeluar=%s\nproyek=%s\nskala=%s\ndaftar=%s\n' "$(cygpath -m "$SINI/data")" "$(cygpath -m "$KELUAR")" "$(cygpath -m "$KELUAR/sport-space-uml.vpp")" "${SKALA:-2}" "$DAFTAR" > "$KELUAR/atur.properties"
PLUGIN="$(cygpath "$APPDATA")/VisualParadigm/plugins"; TUJUAN="$PLUGIN/acuan.sportspace"
cabut() { rm -rf "$TUJUAN"; rmdir "$PLUGIN" 2>/dev/null; }
trap cabut EXIT
mkdir -p "$TUJUAN/classes"; cp plugin.xml "$TUJUAN/"; cp "$KELUAR"/kelas/*.class "$TUJUAN/classes/"
cd "$VP/bin"
CP=".;$(ls ../lib/*.jar | tr '\n' ';')../ormlib/orm.jar;../ormlib/orm-core.jar"
timeout "${BATAS:-240}" ../jre/bin/java.exe -Xmx2g -cp "$CP" com.vp.cmd.Plugin -project "$(cygpath -m "$KELUAR/dasar.vpp")" -pluginid acuan.sportspace -pluginargs "$(cygpath -m "$KELUAR/atur.properties")" > "$KELUAR/vp.log" 2>&1 < /dev/null
echo "kode keluar VP: $?"
grep -E "^(SELESAI|GAGAL|Simpan|  |   )" "$KELUAR/vp.log" | cut -c1-300
