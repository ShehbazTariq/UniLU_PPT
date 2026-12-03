# Agent Instructions — UniLU/SnT Beamer Template (`UniLU_PPT`)

This repository is the canonical University of Luxembourg / SnT Beamer presentation template. Follow this contract strictly before editing or building slides.

## 1. Repository Map

| Path | Ownership | Edit per talk? |
|---|---|---|
| `beamerthemeblei.sty` | Institutional WCAG AA palette, Fira Sans + Fira Mono typography, chrome, callouts, section cards, outline, citations | Only when redesigning the theme |
| `Sections/00_preamble.tex` | Document class, `\usetheme{blei}` options, math macros, speaker-notes helper | Rarely (talk-specific macros only) |
| `Sections/01_metadata.tex` | Title, author, institute, event, date, contact info, QR paths | **Yes — always first** |
| `Sections/02_title_slide.tex` | Navy cover slide (16:9 TikZ geometry) | Preserve unless redesigning |
| `Sections/03_*.tex` .. `07_*.tex` | Talk content sections (disposable examples) | **Yes — replace freely** |
| `Sections/08_references.tex` | Optional end references frame | Only if requested or required |
| `Sections/09_closing.tex` | Mirrored navy contact slide (1 or 2 QR cards) | Preserve unless redesigning |
| `example.tex` | Driver (`\input` order, optional `\agendaslide` / `\thankyouslide`) | Update `\input` list as needed |
| `Assets/` | Institutional logos, Belval outline background, QR card assets | Preserve |
| `academic-beamer/` | Detailed skill (`SKILL.md`), guidelines, slide patterns, scripts, tests | Maintenance only |

## 2. Non-Negotiable Design Gates

1. **Action titles only**: every content frame title must be a concise, complete sentence stating the takeaway (never generic labels like `Introduction`, `Method`, `Results`, or `Summary`).
2. **Citation-free titles**: never place `\framecite`, `\cite`, `\deckcite`, or footnote markers inside a frame title. Cite beside the supported claim in the slide body and keep full provenance in the footer safe band.
3. **Progressive overlays by default**: use `\begin{itemize}[<+->]` / `\begin{enumerate}[<+->]` for visible bullet lists unless the user asks for a static handout or the list is a compact legend (mark intentional exceptions with `% audit: allow-static-list`).
4. **Hard footer boundary**: no body text, equations, figures, tables, or captions may enter the uni.lu / SnT logo band. Split crowded frames instead of shrinking text with `\tiny`.
5. **Callout discipline**: use `compactblock` (or `alertcallout` for warnings/boundaries) for stacked callouts or any callout in a column `<= 0.45\textwidth`. Keep visible callout body text to 1–2 short lines; move detail to `\notes{...}` or backup frames.
6. **Sparse highlighting**: highlight at most 1–2 key terms or numbers per slide (`\textcolor{accentblue}{...}` or `\textcolor{accentred}{...}`).
7. **Sectionized architecture**: never place `\documentclass` or `\begin/\end{document}` inside `Sections/*.tex`. Keep all asset paths relative to the repository root.
8. **Clean root & zero warnings**: compile into `build/` via `build.ps1`. A finished deck must pass two-pass compilation with zero TeX errors, zero font warnings, zero `Overfull \vbox`, and zero `deck_audit.py` errors.

## 3. Fast Build, Preview, and Audit Loop

Always use `-LiteralPath` in PowerShell when a workspace path contains `[brackets]`.

```powershell
# Fast isolated preview of one section or one labeled frame (outputs to build/_preview.pdf)
powershell -ExecutionPolicy Bypass -File academic-beamer/scripts/preview.ps1 -Source Sections/03_motivation_and_model.tex
powershell -ExecutionPolicy Bypass -File academic-beamer/scripts/preview.ps1 -Source Sections/03_motivation_and_model.tex -FrameLabel my-frame

# Full two-pass build into build/example.pdf (fast; fails fast on pass 1 errors)
powershell -ExecutionPolicy Bypass -File academic-beamer/scripts/build.ps1

# Deterministic source + log + PDF audit + contact sheet rendering
python academic-beamer/scripts/deck_audit.py example.tex --check-build --render-dir build/rendered
```

After rendering, visually inspect `build/rendered/contact-sheet.png` and every edited slide PNG before concluding.

## 4. Deep-Dive References (Load Only When Needed)

- Full authoring skill and theme options: `academic-beamer/SKILL.md`
- Copy-paste LaTeX frame templates: `academic-beamer/slide_patterns.md`
- Argument structure, density, and citation policy: `academic-beamer/content_guidelines.md`
- New talk planning workflow: `academic-beamer/references/create_workflow.md`
- Structured deck review modes: `academic-beamer/references/review_workflow.md`
- TikZ diagram grammar & QA: `academic-beamer/references/tikz_diagrams.md`
