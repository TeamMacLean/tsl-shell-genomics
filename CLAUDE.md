# CLAUDE.md

Guidance for Claude sessions working in this repository.

## What this repo is

"Shell genomics": a Quarto book teaching the Unix shell to the TSL MSc cohort, adapted from the
[Data Carpentry shell-genomics lesson](https://datacarpentry.org/shell-genomics/). It is delivered
each year by qualified Carpentries trainers at TSL.

- Published at <https://teammaclean.github.io/tsl-shell-genomics/>
- Remotes: `origin` is `TeamMacLean/tsl-shell-genomics`; `upstream` is `clarajegousse/tsl-shell-genomics`
- Sibling course, taught straight after this one: `TeamMacLean/tsl-wrangling-genomics`
- Start page linking all the MSc books: `danmaclean/data_science`

## Current work: removing the HPC dependency

The course currently runs on the NBI HPC. It is being converted to run in Google Colab so that no
HPC accounts are needed. **`CONVERT_SPEC.md` is the source of truth** for the goal, the decisions
taken, the open questions and what has and has not been verified. Read it before doing anything on
the conversion. Its first section, "Where we are, and what the next session picks up", says what
to do next.

A parallel session will do the same conversion in the sibling repo, working from a copy of
`CONVERT_SPEC.md`. This session works in this repo only. Do not edit the sibling repo from here.

## How to work with the maintainer

- **Discuss before building.** The work proceeds as: explore, agree the approach, then build. When
  the maintainer chooses an approach ("let's go with X"), that settles a design question. It is not
  a request to implement. Start building only when explicitly asked, and answer the question that
  was actually asked first.
- **No implicit memory.** Do not save anything to Claude's hidden per-project memory directory.
  Anything worth remembering goes in a file in this repo: working conventions here, conversion
  decisions and findings in `CONVERT_SPEC.md`. Add a date to each recorded decision.
- **Say what is verified.** Separate what was checked against a source or by running it from what
  is recalled or inferred. Colab in particular cannot be tested from a Claude session (it needs a
  Google login), so anything about Colab's behaviour is unverified until the maintainer has tried it.
- **Lesson text is Carpentries-derived.** Change it only as far as the conversion needs. Flag
  unrelated problems you notice rather than fixing them unasked.

## Repository layout

| Path | What it is |
|---|---|
| `_quarto.yml` | Book config: chapters, theme, Hypothes.is comments, link to the genomics chatbot |
| `index.qmd`, `intro.qmd`, `navigation.qmd`, `work-with-files-and-dir.qmd`, `redirection.qmd`, `scripting.qmd`, `organisation.qmd` | The chapters, in book order |
| `colab/` | Conversion branch only: the Colab notebook, `setup.sh`, and a test that walks through the lesson's commands |
| `.github/workflows/` | Conversion branch only: render check, publish to `gh-pages`, and a check of the Colab setup |
| `shell_data/` | The lesson data (104 KB): two FASTQ files, an SRA run table and a hidden file |
| `images/` | Screenshots, many of them of MobaXterm and the HPC login |
| `docs/` | The rendered site, committed to git and served by GitHub Pages |
| `renv/`, `renv.lock`, `.Rprofile`, `summary.qmd` | On `main` only: R environment for the knitr engine and an unused page. Removed on the conversion branch |

## Building

**On `main`, as delivered:** `quarto render` writes the site to `docs/`, which is committed and
pushed by hand. There is no CI. `_quarto.yml` sets `engine: knitr` and declares a PDF format as
well as HTML.

**Target, decided 2026-12-03 and to be built on the conversion branch** (see `CONVERT_SPEC.md`,
decisions 7–9 and section 5):

- The same publishing convention as `danmaclean/database_skills` and `danmaclean/intro_to_stats`:
  a workflow that renders on every pull request and non-main push and fails on any error, and one
  that renders on push to `main` and publishes to `gh-pages`. `docs/` leaves git.
- HTML only. The PDF format is dropped.
- Plain markdown rendering, no R: `engine: knitr` comes out of `_quarto.yml`, so CI needs only
  Quarto. This applies to this book only; other books do need R.
- At switch-over the order matters, because Pages serves `docs/` from `main` until the maintainer
  changes the Pages source in the repo settings: merge with `docs/` still present, let `gh-pages`
  build, change the setting, then delete `docs/`.

Other facts:

- Code blocks in the chapters are illustrative (` ``` bash ` with a `$ ` prompt). No chapter
  executes code at render time.
- Quarto 1.6.32 is installed locally and is the version the sibling books pin in CI.
- `_quarto.yml` is listed in `.gitignore` but is tracked, so the ignore entry has no effect.

## Git

- **All conversion work happens on a branch, never on `main`.** The course has just been delivered
  and people may still be referring to the published site. GitHub Pages serves `docs/` from
  `main`, so anything merged or pushed to `main` changes what they see. `main` stays as delivered
  until the maintainer says the converted course is ready to replace it.
- For the same reason, do not re-render `docs/` on `main`.
- The conversion branch is `colab-conversion`. Commit there locally in small steps; push only
  when the maintainer says (decided 2026-12-03).
