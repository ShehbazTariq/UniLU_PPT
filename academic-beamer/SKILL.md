---
name: academic-beamer
description: Use when creating, editing, compiling, or reviewing UniLU/SnT Beamer decks from ShehbazTariq/UniLU_PPT — conference talks, seminars, defenses, lab meetings, paper-to-slide conversions, example.tex, Sections/*.tex, beamerthemeblei.sty, title/closing slides, citations, figures, and TikZ diagrams.
---

# Academic Beamer Skill (UniLU/SnT Template)

Create, revise, compile, and audit University of Luxembourg / SnT Beamer decks while preserving the institutional visual system.

## 1. Template Source & Workspace Discipline

- Treat `ShehbazTariq/UniLU_PPT` as the canonical template; copy or instantiate it for each new talk rather than committing talk-specific content back to the template repo.
- If `academic-beamer/local.config.yaml` exists (gitignored), read it for machine-specific paths or Python commands; never require it in public documentation.
- Keep talk-local scratch in `content/`, `figures/`, and `output/` (all gitignored). Keep all LaTeX build output inside `build/`.

## 2. Theme Architecture & Options

`beamerthemeblei.sty` is the single source of truth for the institutional design:

- **Default (`\usetheme{blei}`)**: Fira Sans (`lining,tabular,scale=0.92`) + Fira Mono (`scale=0.86`) paired with standard LaTeX math fonts (aligned with `UniLU_MD` v0.2.0 WCAG AA tokens), lightweight white-canvas current section / subsection hairline header (no redundant outline/section-divider slides), cached logos, modern left-accent callouts, and zero `biblatex` overhead.
- **Optional flags**:
  - `\usetheme[serif]{blei}` — XCharter serif body text with Fira Sans headings.
  - `\usetheme[montserrat]{blei}` — Legacy Montserrat headings/body option.
  - `\usetheme[biblatex]{blei}` — enables `biblatex` / `biber` and `\insertreferences` (pass `-Biber` to `build.ps1`).
  - `\usetheme[allsections]{blei}` — displays all deck sections horizontally across the top hairline bar.
  - `\usetheme[sectioncards]{blei}` — opts into automatic `\AtBeginSection` divider cards (off by default).
  - `\usetheme[notopbar]{blei}` — suppresses the top hairline bar.

### Built-In Structural Macros & Environments

| Construct | Purpose |
|---|---|
| `\agendaslide` / `\agendaslide[hideallsubsections]` | Beamer top-titled Outline slide (`\tableofcontents` over subtle Belval skyline) |
| `\thankyouslide[Heading]{Subtitle}` | Mirrored navy closing slide (defaults to `Thank you for your attention`) |
| `\begin{compactblock}{Title}...\end{compactblock}` | Left-accent navy callout card (required in stacked or `<= 0.45\textwidth` columns) |
| `\begin{alertcallout}{Title}...\end{alertcallout}` | Left-accent red callout card for boundaries, caveats, or constraints |
| `\begin{slidequote}...\end{slidequote}` | Shaded periwinkle-accent quotation block |
| `\slidecaption{...}` | Secondary muted figure or table caption |
| `\begin{speclist} \specitem{K}{V} \end{speclist}` | Clean horizontal-rule key-value specification list |
| `\takeaway{...}` | Thin red rule + bold navy bottom takeaway strip |
| `\framecite[row]{...}` | Unnumbered footer citation in the safe band between the logos (`row` = 1..4) |
| `\deckcite{1,2}` + `\slidefootcite[row]{1}{...}` | Numbered blue superscript marker + left-aligned footer source beside the uni.lu logo |
| `\notes{item 1; item 2}` | Structured bullet speaker notes |
| `\colorboxed{accentred}{...}` | Colored equation highlight box |

## 3. Decision Table — Change X → Edit Y

| Want to change | Edit |
|---|---|
| Title, author, institute, date, event, contact email/web, QR paths | `Sections/01_metadata.tex` |
| Theme colours, typography, header/footer chrome, callouts, section cards | `beamerthemeblei.sty` |
| Document class options, `\usetheme[...]{blei}`, talk-specific math macros | `Sections/00_preamble.tex` |
| Cover slide geometry or logos | `Sections/02_title_slide.tex` |
| Contact slide layout or single/dual QR cards | `Sections/09_closing.tex` |
| Add, remove, or reorder talk sections | Edit `Sections/NN_*.tex` and update `\input` lines in `example.tex` |

## 4. Non-Negotiable Authoring Rules

1. **Action titles**: every content frame title states the takeaway as a crisp sentence (`\large`, flush-left, never hyphenated). Keep it to 1 line (typically <= 75 characters).
2. **Citation-free titles**: never put `\framecite`, `\cite`, or `\deckcite` inside a frame title. Cite beside the claim in the body; keep provenance in the footer safe band. Follow `references/presentation_rules.md`.
3. **Progressive reveals**: use `\begin{itemize}[<+->]` / `\begin{enumerate}[<+->]` by default. Use `% audit: allow-static-list` only for intentional compact legends or requested handouts.
4. **Hard footer boundary**: content, equations, plots, tables, and captions must never cross into the uni.lu / SnT logo band. Split crowded frames rather than shrinking fonts with `\tiny`.
5. **Narrow callouts**: use `compactblock` / `alertcallout` whenever a callout is stacked or sits in a `<= 0.45\textwidth` column. Keep visible callout text to 1–2 short lines; place exact numbers and derivations in `\notes{...}` or backup frames.
6. **Sparse colour**: highlight at most 1–2 critical terms or numbers per slide (`accentblue` or `accentred`).
7. **Relative assets**: keep all `\includegraphics` paths relative to the deck root. Missing paths render as a clean labelled placeholder box during drafting. Clean opaque backgrounds on navy-slide logos/QRs with `scripts/clean_bg.py`.
8. **TikZ & figures**: follow `references/tikz_diagrams.md` for conceptual diagrams (fixed geometry across overlays) and `scripts/extract_pdf_figure.ps1` for cropped paper figures with SHA-256 provenance.

## 5. Build, Preview, and Verification Workflow

Always use `-LiteralPath` in PowerShell when paths contain square brackets.

```powershell
# 1. Fast isolated preview while drafting (writes build/_preview.pdf)
powershell -ExecutionPolicy Bypass -File academic-beamer/scripts/preview.ps1 -Source Sections/03_motivation_and_model.tex
powershell -ExecutionPolicy Bypass -File academic-beamer/scripts/preview.ps1 -Source Sections/03_motivation_and_model.tex -FrameLabel my-label

# 2. Full two-pass build (writes build/example.pdf, keeps root clean)
powershell -ExecutionPolicy Bypass -File academic-beamer/scripts/build.ps1

# 3. Deterministic source + TeX log + PDF geometry audit + rendered contact sheet
python academic-beamer/scripts/deck_audit.py example.tex --check-build --render-dir build/rendered

# 4. TikZ diagram QA (for edited TikZ slides)
python academic-beamer/scripts/tikz_slide_qa.py Sections/06_application.tex --pdf build/_preview.pdf --logic schematic --decision keep
```

### Delivery Gate (Must Pass Before Finishing)

- Two-pass `build.ps1` exits `0` with `0` TeX errors, `0` font warnings, and `0` `Overfull \vbox`.
- `deck_audit.py --check-build --render-dir build/rendered` reports `0` errors (`citation_in_title`, `column_width_overflow`, `overfull_vbox`, `blank_pdf_page`, `footer_band_intrusion`, `pdf_text_overlap`).
- Rendered `build/rendered/contact-sheet.png` and every edited slide PNG have been visually inspected.

## 6. Reference Index

Read only the reference needed for the current task:

- **Argument structure, density, equations, notes**: `content_guidelines.md`
- **Copy-paste LaTeX frame templates**: `slide_patterns.md`
- **Citation & provenance rules**: `references/presentation_rules.md`
- **New talk planning (ghost deck & timing)**: `references/create_workflow.md`
- **Structured review modes**: `references/review_workflow.md`
- **TikZ diagram grammar & overlay QA**: `references/tikz_diagrams.md`
