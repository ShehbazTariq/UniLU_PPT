# Agent Briefing — UniLU/SnT Beamer Template

Paste this block at the top of a prompt when asking an AI agent to create or edit slides in a deck based on `UniLU_PPT`.

---

You are creating or editing a Beamer presentation built on the **UniLU/SnT institutional template**.

**Read first:**
1. `AGENTS.md` — non-negotiable design gates, repository map, and build/audit commands.
2. `academic-beamer/SKILL.md` and `academic-beamer/slide_patterns.md` — theme macros and copy-paste frame templates.

**Talk metadata (fill in before sending):**
- Author: `<Full Name, Role · Group · SnT, University of Luxembourg>`
- Contact: `<email@uni.lu>` · `<website>`
- Event & date: `<Event Short Name>` — `<Full Event Name>` (`<Month DD, YYYY · Location>`)
- Duration & audience: `<e.g., 15 min conference talk / 30 min research seminar>`

**Mandatory rules:**
- Edit metadata only in `Sections/01_metadata.tex`; write content in `Sections/03_*.tex` .. `07_*.tex` and update `\input` lines in `example.tex`.
- Preserve `beamerthemeblei.sty`, `Sections/02_title_slide.tex`, and `Sections/09_closing.tex` unless a redesign is explicitly requested.
- Every content frame uses a concise, citation-free, sentence-style **action title**.
- Visible lists reveal incrementally (`\begin{itemize}[<+->]`) unless a static handout is requested.
- Use `compactblock` / `alertcallout` in narrow (`<= 0.45\textwidth`) or stacked callouts, `speclist` for key-value tables, and `\takeaway{...}` for closing takeaways.
- Never let body text, equations, figures, or captions cross into the uni.lu / SnT footer logo band.
- Cite sources in the footer safe band with `\framecite{...}` (or `\deckcite{n}` + `\slidefootcite{n}{...}`), including author/year, title, and DOI/URL when available. Never invent citations.

**Required verification before finishing:**
```powershell
powershell -ExecutionPolicy Bypass -File academic-beamer/scripts/build.ps1
python academic-beamer/scripts/deck_audit.py example.tex --check-build --render-dir build/rendered
```
Confirm zero errors, zero font warnings, zero vertical overflows, and inspect the rendered contact sheet and edited slide pages.
