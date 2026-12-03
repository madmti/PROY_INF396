.PHONY: help sync data eda baselines NN_FF precision lab lint report final clean

REPORT_DIR := report
REPORT := main

# macOS puede marcar como ocultos los .pth del venv y Python los ignora;
# con PYTHONPATH el paquete inf396 se importa igual.
export PYTHONPATH := $(CURDIR)/src

help:
	@echo "make sync    - instalar dependencias (uv sync)"
	@echo "make data    - descargar el dataset a data/"
	@echo "make eda     - ejecutar notebooks/00_EDA.ipynb in-place"
	@echo "make baselines - ejecutar notebooks/01_baselines.ipynb in-place"
	@echo "make NN_FF   - ejecutar notebooks/02_NN_FF.ipynb in-place"
	@echo "make precision - ejecutar notebooks/03_precision.ipynb in-place"
	@echo "make lab     - abrir JupyterLab"
	@echo "make lint    - ruff check"
	@echo "make report  - compilar report/main.pdf (pdflatex + bibtex)"
	@echo "make final   - compilar report/final.pdf (informe final)"
	@echo "make clean   - borrar archivos auxiliares de LaTeX"

sync:
	uv sync

data: sync
	uv run python scripts/download_data.py

eda: data
	uv run jupyter nbconvert --to notebook --execute --inplace notebooks/00_EDA.ipynb

baselines: data
	uv run jupyter nbconvert --to notebook --execute --inplace notebooks/01_baselines.ipynb

NN_FF: data
	uv run jupyter nbconvert --to notebook --execute --inplace notebooks/02_NN_FF.ipynb

precision: data
	uv run jupyter nbconvert --to notebook --execute --inplace notebooks/03_precision.ipynb

lab: sync
	uv run jupyter lab

lint: sync
	uv run ruff check .

report:
	cd $(REPORT_DIR) && pdflatex -interaction=nonstopmode $(REPORT).tex \
		&& bibtex $(REPORT) \
		&& pdflatex -interaction=nonstopmode $(REPORT).tex \
		&& pdflatex -interaction=nonstopmode $(REPORT).tex

final:
	$(MAKE) report REPORT=final

clean:
	cd $(REPORT_DIR) && rm -f $(REPORT).aux $(REPORT).log $(REPORT).out $(REPORT).bbl $(REPORT).blg $(REPORT).toc $(REPORT).fls $(REPORT).fdb_latexmk $(REPORT).synctex.gz
