# Build the Typst CV into the four PDFs the site publishes.
#
# Run it from the repository root:
#
#     make -C cv            # all four PDFs (default goal)
#     make -C cv fr         # French only
#     make -C cv watch-fr   # live recompile while editing
#     make -C cv check      # verify whatever has been built
#
# or from this directory with a plain `make`.
#
# Each language has one source and two builds, chosen by a compile flag:
#
#     (no flag)               vertical timeline -- the default CV, named
#                             CV-Bouchut-Eric-<LANG>.pdf
#     --input timeline=false  plain flush-left list for applicant-tracking
#                             systems, named CV-Bouchut-Eric-<LANG>-ATS.pdf
#
# The plain name carries the CV you would hand someone; only the special case
# is labelled.
#
# The PDFs are written to root/cv/, which the publish workflow copies to the
# site root (`cp -R root/. site/`), so they are served from
# https://www.ericbouchut.com/cv/ without any change to publish.yml.

OUTDIR  := ../root/cv
FONTS   := $(wildcard fonts/*.ttf)

# --ignore-system-fonts is what makes a build machine-independent: only the
# faces in fonts/ are considered, so this laptop cannot quietly resolve the
# Helvetica and Arial fallbacks that a CI runner does not have. It leaves
# today's output byte-for-byte unchanged, and keeps it that way.
TYPST   := typst compile --ignore-system-fonts --font-path fonts

# Stamp every PDF with one fixed date rather than "now", so that rebuilding
# unchanged sources yields byte-identical files and leaves the working tree
# clean -- which is what makes committing the PDFs bearable.
#
# It has to be a constant. The obvious candidate, the source's own mtime, is
# not stable: a checkout, a stash, a rebase or a GitButler commit rewrites the
# working tree and moves it, and a fresh clone stamps every file with the
# clone time, so CI could never reproduce what was committed here.
#
# The cost is that the PDF metadata reports this date instead of the build
# date. The CV's real history is in the git log.
#
# 1792281600 = 2026-10-18T00:00:00Z, the day this pipeline landed.
STAMP   := --creation-timestamp 1792281600

FR := $(OUTDIR)/CV-Bouchut-Eric-FR.pdf $(OUTDIR)/CV-Bouchut-Eric-FR-ATS.pdf
EN := $(OUTDIR)/CV-Bouchut-Eric-EN.pdf $(OUTDIR)/CV-Bouchut-Eric-EN-ATS.pdf

.PHONY: cv fr en private check watch-fr watch-en clean
.DEFAULT_GOAL := cv

cv: fr en
fr: $(FR)
en: $(EN)

# The timeline build is the default one; the ATS build only adds the flag.
$(OUTDIR)/CV-Bouchut-Eric-FR.pdf: cv-fr.typ $(FONTS) | $(OUTDIR)
	$(TYPST) $(STAMP) $< $@

$(OUTDIR)/CV-Bouchut-Eric-FR-ATS.pdf: cv-fr.typ $(FONTS) | $(OUTDIR)
	$(TYPST) $(STAMP) --input timeline=false $< $@

$(OUTDIR)/CV-Bouchut-Eric-EN.pdf: cv-en.typ $(FONTS) | $(OUTDIR)
	$(TYPST) $(STAMP) $< $@

$(OUTDIR)/CV-Bouchut-Eric-EN-ATS.pdf: cv-en.typ $(FONTS) | $(OUTDIR)
	$(TYPST) $(STAMP) --input timeline=false $< $@

$(OUTDIR):
	mkdir -p $@

# The phone number never reaches a published build. $(OUTDIR) is committed and
# served from https://www.ericbouchut.com/cv/, so a number that lands there is
# public permanently -- and because $(STAMP) makes an unchanged rebuild
# byte-identical, a leaked number would look like any other rebuild in the diff.
#
# `private` is therefore the only recipe that passes --input phone, and it
# writes to $(PRIVDIR), which .gitignore excludes. The value comes from the
# environment, never from a file in the repository:
#
#     CV_PHONE="+33 6 12 34 56 78" make -C cv private
#
# No $(STAMP) here on purpose: these PDFs are not committed, so reproducibility
# buys nothing, and a CV handed to someone should carry its real build date.
PRIVDIR := private

# No order-only prerequisite on $(PRIVDIR): the directory and this target share
# the name `private`, so a rule for one would be a rule for the other and make
# drops it as a circular dependency. mkdir in the recipe sidesteps that.
private:
	@test -n "$(CV_PHONE)" || { \
	  echo 'CV_PHONE is empty -- CV_PHONE="+33 6 12 34 56 78" make -C cv private'; \
	  exit 1; }
	@mkdir -p $(PRIVDIR)
	$(TYPST) --input phone="$(CV_PHONE)" cv-fr.typ $(PRIVDIR)/CV-Bouchut-Eric-FR.pdf
	$(TYPST) --input phone="$(CV_PHONE)" --input timeline=false cv-fr.typ $(PRIVDIR)/CV-Bouchut-Eric-FR-ATS.pdf
	$(TYPST) --input phone="$(CV_PHONE)" cv-en.typ $(PRIVDIR)/CV-Bouchut-Eric-EN.pdf
	$(TYPST) --input phone="$(CV_PHONE)" --input timeline=false cv-en.typ $(PRIVDIR)/CV-Bouchut-Eric-EN-ATS.pdf

# Deliberately has no prerequisite: it checks whatever is in $(OUTDIR), so CI
# can build one language and check exactly that, and the command stays the
# same in both places. Run a build first.
#
# --no-project: the check needs pypdf, not the site's own dependencies.
check:
	uv run --quiet --no-project --with pypdf python -I check.py $(OUTDIR)/*.pdf

# Previews are scratch files, never the published PDFs, so that an editing
# session cannot leave a half-finished CV staged for commit.
watch-fr:
	typst watch --ignore-system-fonts --font-path fonts cv-fr.typ preview-fr.pdf

watch-en:
	typst watch --ignore-system-fonts --font-path fonts cv-en.typ preview-en.pdf

clean:
	rm -f $(FR) $(EN) preview-fr.pdf preview-en.pdf
	rm -rf $(PRIVDIR)
