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

## The Colab conversion

Until 2026 the course ran on the NBI HPC. It was converted to run in Google Colab, so that no HPC
accounts are needed, and the converted course replaced the delivered one on `main` on 2026-12-04.
The delivered version is tagged `delivered-2026`. **`CONVERT_SPEC.md` is the source of truth** for
the goal, the decisions taken, the open questions and what has and has not been verified. Its
first section, "Where we are, and what the next session picks up", says what remains.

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
| `colab/` | The Colab notebook, `setup.sh`, and a test that walks through the lesson's commands |
| `.github/workflows/` | Render check, publish to `gh-pages`, and a check of the Colab setup |
| `shell_data/` | The lesson data (104 KB): two FASTQ files, an SRA run table and a hidden file |
| `images/` | Screenshots of the Colab steps, and some older unused images |

## Building

Since 2026-12-04 (see `CONVERT_SPEC.md`, decisions 7–9 and section 5), this book publishes the
same way as `danmaclean/database_skills` and `danmaclean/intro_to_stats`:

- `render.yml` renders on every pull request and non-main push and fails on any error.
- `publish.yml` renders on push to `main` and publishes to the `gh-pages` branch, which GitHub
  Pages serves. The rendered site is not in git.
- `colab-setup.yml` runs `colab/setup.sh` and the lesson walk-through in an Ubuntu container.
- HTML only, plain markdown, no R: CI needs only Quarto. This applies to this book only; other
  books do need R.
- Locally, `quarto render` writes to `_book/`, which is ignored.

Other facts:

- Code blocks in the chapters are illustrative (` ``` bash ` with a `$ ` prompt). No chapter
  executes code at render time.
- Quarto 1.6.32 is installed locally and is the version the sibling books pin in CI.
- `_quarto.yml` is listed in `.gitignore` but is tracked, so the ignore entry has no effect.

## Git

- **A push to `main` changes the live site** within a few minutes, through the publish workflow.
  Work on a branch, let the render check pass, and merge or push to `main` only when the
  maintainer says.
- Commit locally in small steps; push only when the maintainer says (decided 2026-12-03).
- `gh` in this clone resolves to the `upstream` repo by default. Pass
  `-R TeamMacLean/tsl-shell-genomics`.
