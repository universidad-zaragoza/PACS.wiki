
[ $# -eq 1 ] || exit 1

file_name="${1%.*}"

cat - "${1}" << EOF |
---
papersize: a4
lang: en
date: \today
urlcolor: blue
fontsize: 10pt
mainfont: Fira Sans
monofont: Fira Code
monofontoptions: 'Scale=0.9'
link-citations: true
---

EOF
pandoc --verbose -s --pdf-engine=xelatex -f markdown-smart -o "${file_name}.pdf"
