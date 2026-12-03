# UniLU/SnT Academic Beamer Theme (`UniLU_PPT`)

A clean, fast, modern Beamer theme for academic presentations at the University of Luxembourg / SnT, extended from [mvsoom/beamerthemeblei](https://github.com/mvsoom/beamerthemeblei).

| Cover | Content | Thank You | Closing |
|---|---|---|---|
| ![Title slide](preview/01_title.png) | ![Content slide](preview/03_content.png) | ![Thank you slide](preview/02_section.png) | ![Closing slide](preview/04_closing.png) |

Compiled PDFs are build artifacts written to `build/` and intentionally excluded from Git.

## Features

- **Unified institutional theme (`beamerthemeblei.sty`)**: Fira Sans + Fira Mono typography (aligned with `UniLU_MD` v0.2.0; tabular figures, optional `[serif]` and `[montserrat]` modes) paired with crisp standard LaTeX math, WCAG AA tokens, cached logos, and fast two-pass `pdflatex` compilation.
- **Lightweight Beamer top outline bar**: minimal white-canvas horizontal section navigation with a crisp hairline rule and red active-section underline across every content slide — eliminating redundant outline and recurring section-divider slides (opt-in `[sectioncards]` or `\agendaslide` remain available if needed).
- **Left-aligned navy cover, thank-you, and mirrored contact slides**: 16:9 TikZ geometry on a shared horizontal grid with red accent rule, built-in `\thankyouslide[Thank you for your attention]{...}`, and single or dual (LinkedIn + Website) QR card support.
- **Modern academic components**: left-accent `compactblock` and `alertcallout` cards, `slidequote` shaded quotations, `\slidecaption{...}` figure/table captions, `speclist` key-value tables, `\takeaway{...}` strip, `\colorboxed`, `\missingfigure{}` drafting placeholders, and `\notes{...}` speaker notes.
- **Dual-mode footer citations**: unnumbered `\framecite[row]{...}` and numbered `\deckcite{n}` + `\slidefootcite[row]{n}{...}` strictly bounded inside the bottom logo safe band. Optional `[biblatex]` theme flag for `biblatex` / `biber`.
- **Deterministic quality gates**: `deck_audit.py` checks source structure, citation placement, TeX log errors/font warnings/overfull boxes, and rendered PDF footer clearance & text overlaps, plus generates a visual-review contact sheet.

## Quick Start

1. Clone the repository.
2. Edit `Sections/01_metadata.tex` with your title, author, affiliation, event, date, and contact details.
3. Replace `Sections/03_*.tex` through `Sections/07_*.tex` with your talk sections (update `example.tex` if you add or reorder files).
4. Build cleanly into `build/example.pdf`:
   ```powershell
   powershell -ExecutionPolicy Bypass -File academic-beamer/scripts/build.ps1
   # Pass -Open to launch the compiled PDF, or -Biber if \usetheme[biblatex]{blei} is enabled.
   ```
5. Run the deterministic audit and render the visual-review contact sheet:
   ```powershell
   python academic-beamer/scripts/deck_audit.py example.tex --check-build --render-dir build/rendered
   ```

## Fast Isolated Previews

Compile a single section or a single labeled frame (`\begin{frame}[label=my-slide]{...}`) into `build/_preview.pdf`:

```powershell
powershell -ExecutionPolicy Bypass -File academic-beamer/scripts/preview.ps1 -Source Sections/03_motivation_and_model.tex
powershell -ExecutionPolicy Bypass -File academic-beamer/scripts/preview.ps1 -Source Sections/03_motivation_and_model.tex -FrameLabel my-slide
```

Always run the full `build.ps1` before delivery to refresh global frame numbers, section cards, and navigation targets.

## Repository Structure

```text
UniLU_PPT/
  AGENTS.md                        authoritative AI agent contract & design gates
  beamerthemeblei.sty              unified UniLU/SnT theme (single source of truth)
  example.tex                      root driver (\input order)
  library.bib                      optional BibLaTeX database (opt-in via [biblatex])
  Assets/                          institutional logos, Belval skyline, QR card
  Sections/
    00_preamble.tex                document class, theme options, math macros, \notes
    01_metadata.tex                talk metadata & contact configuration (edit per talk)
    02_title_slide.tex             navy cover slide (TikZ)
    03_motivation_and_model.tex    example claim & compactblock frames
    04_prior_candidates.tex        example two-column + speclist frame
    05_derivation_and_properties.tex example equation + alertcallout frame
    06_application.tex             example native TikZ diagram frame
    07_summary.tex                 example summary + takeaway frame
    08_references.tex              optional manual references frame
    09_closing.tex                 mirrored contact slide (1 or 2 QR cards)
  academic-beamer/
    SKILL.md                       agent skill reference
    content_guidelines.md          argument, density, and citation standards
    slide_patterns.md              copy-paste Beamer frame templates
    prompts/                       reusable agent briefing prompt
    references/                    create, review, presentation rules, TikZ QA
    scripts/
      build.ps1                    fast two-pass build into build/ with log checks
      preview.ps1                  isolated section/frame preview into build/
      deck_audit.py                source, log, and rendered-PDF quality gate
      tikz_slide_qa.py             TikZ source lint and overlay geometry QA
      extract_pdf_figure.ps1       Poppler figure extraction with SHA-256 provenance
      clean_bg.py                  Pillow background cleaner for logos/QRs on navy
    tests/                         pytest suite for audit and TikZ QA scripts
```

## Decision Table

| Want to change | Edit |
|---|---|
| Title, author, institute, date, event, contact, QR paths | `Sections/01_metadata.tex` |
| Theme colours, typography, chrome, callouts, section cards | `beamerthemeblei.sty` |
| Theme options (`serif`, `biblatex`, `nosectioncards`) or math macros | `Sections/00_preamble.tex` |
| Cover slide geometry or logos | `Sections/02_title_slide.tex` |
| Closing/contact slide or QR card layout | `Sections/09_closing.tex` |
| Add or reorder slides | Edit `Sections/NN_*.tex` and update `\input` in `example.tex` |

## Credits

Base theme originally by [mvsoom](https://github.com/mvsoom/beamerthemeblei). Extended and redesigned with University of Luxembourg / SnT institutional identity, fast build tooling, and deterministic quality gates by Shehbaz Tariq.

Released under the MIT license.
