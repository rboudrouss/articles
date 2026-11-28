rsvg-convert -f pdf -o imgs/hexaglobe.pdf imgs/hexaglobe.svg
pandoc *.md --filter pandoc-plot --pdf-engine=xelatex -o rapport.pdf
