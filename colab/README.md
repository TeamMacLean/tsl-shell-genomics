# Colab setup for Shell genomics

Students run the course in Google Colab: they open the notebook, run its setup cell, and work in
Colab's terminal.

| File | What it is |
|---|---|
| `shell_genomics.ipynb` | The notebook students open. One setup cell, then instructions to open the terminal |
| `setup.sh` | Run by the setup cell. Installs `nano`, `less` and the manual pages, puts the lesson data in `~/shell_data`, and makes terminals start in the home directory |

Open the notebook in Colab:
<https://colab.research.google.com/github/TeamMacLean/tsl-shell-genomics/blob/colab-conversion/colab/shell_genomics.ipynb>

## The branch name appears in three places

While this work is on the `colab-conversion` branch, that name is in the link above and in both
code cells of the notebook. All three change to `main` at switch-over.

## Testing

`.github/workflows/colab-setup.yml` runs `setup.sh` in an `ubuntu:22.04` container as root and
checks the result. That image is minimised in the same way Colab's is believed to be, but it is not
Colab: the terminal itself can only be checked by opening the notebook.

To run the data step locally from a checkout (the program install is skipped unless you are root
on a machine with `apt-get`):

```bash
HOME=/some/empty/dir SHELLGEN_BASE="file://$PWD" bash colab/setup.sh
```
