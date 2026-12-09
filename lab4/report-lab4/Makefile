# SPSoC WS 2026 -- Lab 4: Caches
#   make          build report.pdf
#   make watch    rebuild automatically on every save
#   make view     build, then open the PDF
#   make clean    remove build artefacts (keeps the PDF)
#   make distclean  remove build artefacts and the PDF

MAIN    := report
LATEXMK := latexmk
FLAGS   := -pdf -interaction=nonstopmode -halt-on-error -file-line-error
VIEWER  := xdg-open

.PHONY: all watch view clean distclean

all: $(MAIN).pdf

$(MAIN).pdf: $(MAIN).tex $(wildcard *.tex) $(wildcard figures/*)
	$(LATEXMK) $(FLAGS) $(MAIN).tex

watch:
	$(LATEXMK) $(FLAGS) -pvc $(MAIN).tex

view: $(MAIN).pdf
	$(VIEWER) $(MAIN).pdf >/dev/null 2>&1 &

clean:
	$(LATEXMK) -c $(MAIN).tex
	rm -f *.bbl *.run.xml *.synctex.gz

distclean:
	$(LATEXMK) -C $(MAIN).tex
	rm -f *.bbl *.run.xml *.synctex.gz
