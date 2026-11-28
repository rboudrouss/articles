#!/usr/bin/env sh

set -eu
cd "$(dirname "$0")"

rsvg-convert -f pdf -o imgs/hexaglobe.pdf imgs/hexaglobe.svg

pandoc src/*.md \
  -t beamer \
  --pdf-engine=xelatex \
  --slide-level=2 \
  --filter pandoc-plot \
  -o slides.pdf
