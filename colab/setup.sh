#!/usr/bin/env bash
# One-step setup for the "Shell genomics" course in Google Colab.
#
# In a Colab cell:
#   !curl -fsSL https://raw.githubusercontent.com/TeamMacLean/tsl-shell-genomics/main/colab/setup.sh | bash
#
# What it does:
#   1. Makes sure the programs the lesson uses are there: nano, less, and
#      man with its manual pages (Colab's Ubuntu image ships without them).
#   2. Creates an ordinary user, "student", with home directory
#      /home/student. Colab runs everything as root; an ordinary user gives
#      the lesson a normal home directory and makes file permissions behave
#      as they do on any shared computer.
#   3. Puts the lesson data in /home/student/shell_data.
#   4. Makes Colab's terminal log in as that user.
#
# Safe to re-run. An existing shell_data is left alone, so work is not
# overwritten; set SHELLGEN_RESET=1 to replace it with a fresh copy.
#
# When not run as root (for example, when testing on your own machine) steps
# 1, 2 and 4 are skipped and the data goes in ~/shell_data.
#
# Settings (environment variables), mainly for testing:
#   SHELLGEN_REF    branch, tag or commit to fetch the data from (default: main)
#   SHELLGEN_BASE   where to fetch from; overrides SHELLGEN_REF. A file:// URL
#                   pointing at a checkout of this repo works.
#   SHELLGEN_USER   name of the user to create (default: student)
#   SHELLGEN_DEST   where the data goes (default: shell_data in that user's
#                   home directory)
#   SHELLGEN_RESET  1 to replace an existing copy of the data
set -euo pipefail

REPO="TeamMacLean/tsl-shell-genomics"
REF="${SHELLGEN_REF:-main}"
BASE="${SHELLGEN_BASE:-https://raw.githubusercontent.com/$REPO/$REF}"
LEARNER="${SHELLGEN_USER:-student}"
RESET="${SHELLGEN_RESET:-0}"

if [ "$(id -u)" = "0" ]; then
  AS_ROOT=1
  LEARNER_HOME="/home/$LEARNER"
else
  AS_ROOT=0
  LEARNER_HOME="$HOME"
fi
DEST="${SHELLGEN_DEST:-$LEARNER_HOME/shell_data}"

# The lesson data: sha256 and path within shell_data/.
DATA_FILES="\
e3b0c44298fc1c149afbf4c8996fb92427ae41e4649b934ca495991b7852b855  .hidden/youfoundit.txt
1367946803a2d61af331b1165faf43d870e1348482769d866a7214c01490b4a2  sra_metadata/SraRunTable.txt
908d72551f6e24d8d20e24016f2b5048111ae863cb6e167cf1d2720683155d99  untrimmed_fastq/SRR097977.fastq
07dc3f4ec4f79597df1e25d3b5d26ebb99a7e70817ca4fa3538cd52c0e9114ab  untrimmed_fastq/SRR098026.fastq"

WORK=$(mktemp -d)
trap 'rm -rf "$WORK"' EXIT

sha256() {
  if command -v sha256sum >/dev/null 2>&1; then
    sha256sum "$1" | cut -d' ' -f1
  else
    shasum -a 256 "$1" | cut -d' ' -f1
  fi
}

# True only if `man` can locate real page files. Minimised Ubuntu images ship
# a stub `man` that prints a notice and exits 0, so the exit status alone
# proves nothing.
man_pages_work() {
  local page
  command -v man >/dev/null 2>&1 || return 1
  for topic in ls grep; do
    page=$(man -w "$topic" 2>/dev/null) || return 1
    [ -f "$page" ] || return 1
  done
}

# ---------------------------------------------------------------------------
# 1. Programs
# ---------------------------------------------------------------------------
install_programs() {
  if man_pages_work && command -v nano >/dev/null 2>&1 && command -v less >/dev/null 2>&1; then
    echo "[1/4] Programs already installed"
    return
  fi
  if [ "$AS_ROOT" != "1" ] || ! command -v apt-get >/dev/null 2>&1; then
    echo "[1/4] Skipping program install (needs root and apt-get, as on Colab)"
    return
  fi

  echo "[1/4] Installing nano, less and the manual pages (about a minute)"
  export DEBIAN_FRONTEND=noninteractive
  local log="$WORK/apt.log"

  # Minimised Ubuntu images tell dpkg to leave out manual pages and replace
  # `man` with a stub. Undo both, as Ubuntu's own `unminimize` does.
  rm -f /etc/dpkg/dpkg.cfg.d/excludes
  if [ "$(dpkg-divert --truename /usr/bin/man)" = "/usr/bin/man.REAL" ]; then
    rm -f /usr/bin/man
    dpkg-divert --quiet --remove --rename /usr/bin/man
  fi

  # Some of Colab's extra package sources can fail to refresh; that is fine
  # as long as the install below succeeds.
  apt-get update >"$log" 2>&1 || true

  # Reinstall the packages whose manual pages were left out, so `man ls`,
  # `man grep` and friends have something to show.
  local reinstall=""
  for pkg in coreutils grep sed gawk findutils tar gzip util-linux wget curl; do
    if dpkg -s "$pkg" >/dev/null 2>&1; then reinstall="$reinstall $pkg"; fi
  done

  # shellcheck disable=SC2086
  if ! { apt-get install -y --no-install-recommends man-db manpages nano less \
           && apt-get install -y --no-install-recommends --reinstall man-db nano less $reinstall; } \
         >>"$log" 2>&1; then
    tail -n 20 "$log"
    echo "Program install failed (see above). Re-run this cell to try again." >&2
    exit 1
  fi
}

# ---------------------------------------------------------------------------
# 2. An ordinary user
# ---------------------------------------------------------------------------
create_user() {
  if [ "$AS_ROOT" != "1" ]; then
    echo "[2/4] Skipping user creation (not root); using $LEARNER_HOME"
    return
  fi
  if id "$LEARNER" >/dev/null 2>&1; then
    echo "[2/4] User $LEARNER already exists"
    return
  fi
  echo "[2/4] Creating user $LEARNER"
  useradd --create-home --home-dir "$LEARNER_HOME" --shell /bin/bash "$LEARNER"
}

# ---------------------------------------------------------------------------
# 3. Lesson data
# ---------------------------------------------------------------------------
install_data() {
  if [ -e "$DEST" ] && [ "$RESET" != "1" ]; then
    echo "[3/4] $DEST already exists, leaving it as it is"
    return
  fi

  echo "[3/4] Fetching the lesson data into $DEST"
  local stage="$WORK/shell_data" sum path got
  while read -r sum path; do
    mkdir -p "$stage/$(dirname "$path")"
    curl -fsSL -o "$stage/$path" "$BASE/shell_data/$path"
    got=$(sha256 "$stage/$path")
    if [ "$got" != "$sum" ]; then
      echo "Checksum mismatch for $path. Re-run this cell to try again." >&2
      exit 1
    fi
  done <<EOF
$DATA_FILES
EOF

  rm -rf "$DEST"
  mkdir -p "$(dirname "$DEST")"
  mv "$stage" "$DEST"
  if [ "$AS_ROOT" = "1" ]; then
    chown -R "$LEARNER:$LEARNER" "$DEST"
  fi
}

# ---------------------------------------------------------------------------
# 4. Terminal logs in as the ordinary user
# ---------------------------------------------------------------------------
# Colab's terminal starts an interactive root shell. Have that shell hand
# over to a login shell for the ordinary user, which starts in their home
# directory. Notebook cells are not interactive shells, so they stay root.
MARKER="# shell-genomics: log in as the course user"
configure_terminal() {
  if [ "$AS_ROOT" != "1" ]; then
    echo "[4/4] Skipping terminal setup (not root)"
    return
  fi
  local rc="$HOME/.bashrc"
  if [ -f "$rc" ] && grep -qF "$MARKER" "$rc"; then
    echo "[4/4] Terminal already set to log in as $LEARNER"
    return
  fi
  echo "[4/4] Setting the terminal to log in as $LEARNER"
  cat >>"$rc" <<RC

$MARKER
case \$- in
  *i*) if id "$LEARNER" >/dev/null 2>&1; then exec su - "$LEARNER"; fi ;;
esac
RC
}

install_programs
create_user
install_data
configure_terminal

echo
echo "Ready:"
for prog in bash nano less man grep; do
  if command -v "$prog" >/dev/null 2>&1; then
    echo "  $prog  found"
  else
    echo "  $prog  MISSING"
  fi
done
if man_pages_work; then
  echo "  manual pages  found"
else
  echo "  manual pages  MISSING"
fi
if [ "$AS_ROOT" = "1" ]; then
  echo "  user  $LEARNER (home directory $LEARNER_HOME)"
fi
echo "  data  $DEST"
echo
echo "Now open the terminal and carry on with the lesson."
