PANDOC ?= pandoc
PAGES := index news publications teaching talks activities links editing

.PHONY: website $(PAGES)
website: $(PAGES)

$(PAGES):
	@mkdir -p website/$(if $(filter index,$@),,$@)
	$(PANDOC) --standalone --wrap=none --from=commonmark_x+alerts+implicit_figures --to=html5 --mathml \
		--output=website/$(if $(filter index,$@),,$@/)index.html \
		--template=pandoc/template.html4 --css=/style.css \
		--metadata-file=src/profile.yaml --metadata=page:$@ \
		--lua-filter=pandoc/paper.lua --lua-filter=pandoc/site.lua \
		--lua-filter=pandoc/date.lua $(if $(filter editing,$@),README.md,src/$@.md)
