# Colab setup for Shell genomics

Students run the course in Google Colab: they open the notebook, run its setup cell, and work in
Colab's terminal.

| File | What it is |
|---|---|
| `shell_genomics.ipynb` | The notebook students open. One setup cell, then instructions to open the terminal |
| `setup.sh` | Run by the setup cell. Installs `nano`, `less` and the manual pages, creates an ordinary user called `student`, puts the lesson data in `/home/student/shell_data`, and makes Colab's terminal log in as that user |
| `tests/lesson-walkthrough.sh` | Runs the lesson's non-interactive commands as `student` and checks the results. Its transcript is the source for the example output in the chapters |

Open the notebook in Colab:
<https://colab.research.google.com/github/TeamMacLean/tsl-shell-genomics/blob/main/colab/shell_genomics.ipynb>

## The branch name appears in three places

The branch name, `main`, is in the link above and in both code cells of the notebook. To trial a
change from another branch, change all three to that branch's name, and change them back before
merging.

## Testing

`.github/workflows/colab-setup.yml` runs `setup.sh` in an `ubuntu:22.04` container as root,
checks the result, and then runs `tests/lesson-walkthrough.sh` as `student`. That image is minimised in the same way Colab's is believed to be, but it is not
Colab: the terminal itself can only be checked by opening the notebook.

## Why an ordinary user

Colab runs everything as root, with `/root` as the home directory. Setup creates `student` so that
paths look like those on any Linux system, the root directory `/` is not confused with a home
directory called `/root`, and file permissions behave as the lesson describes (root is not stopped
by them). Notebook cells still run as root; only the terminal logs in as `student`.

## Running locally

To run the data step from a checkout (everything else is skipped unless you are root):

```bash
HOME=/some/empty/dir SHELLGEN_BASE="file://$PWD" bash colab/setup.sh
```
