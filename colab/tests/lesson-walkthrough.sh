#!/usr/bin/env bash
# Runs the non-interactive commands from the lesson as the course user and
# checks the results the lesson text depends on. Run it after setup.sh, as
# the course user:
#
#   su - student -c 'bash /path/to/lesson-walkthrough.sh'
#
# It prints a transcript, which is also the source for the example output
# shown in the chapters. Interactive parts of the lesson (nano, less, man's
# pager, tab completion, history) cannot be checked this way.
set -euo pipefail

fail() { echo "FAIL: $*" >&2; exit 1; }
show() { echo; echo "\$ $*"; "$@"; }
expect() { # expect "<description>" "<expected>" "<actual>"
  [ "$2" = "$3" ] || fail "$1: expected '$2', got '$3'"
}

echo "== intro.qmd"
cd
show pwd
expect "home directory" "/home/student" "$(pwd)"
expect "user" "student" "$(whoami)"
show ls
show ls -F
cd shell_data
show ls -F
expect "shell_data contents" "sra_metadata/  untrimmed_fastq/" "$(ls -F | tr '\n' ' ' | sed 's/ $//;s/ /  /g')"
show ls -l
cd untrimmed_fastq
show ls -F
show ls -l

echo; echo "== navigation.qmd"
cd ..
show pwd
show ls ../../
show ls -a
cd
[ -d shell_data/.hidden ] || fail ".hidden directory missing"
show ls shell_data/.hidden
show ls /home
show ls -l /home

echo; echo "== work-with-files-and-dir.qmd"
cd ~/shell_data/untrimmed_fastq
show ls *.fastq
show ls *977.fastq
echo; echo "\$ ls /usr/bin/*.sh"; ls /usr/bin/*.sh 2>&1 || true
show wc -l SRR097977.fastq SRR098026.fastq
show head -n 4 SRR098026.fastq
show cp SRR098026.fastq SRR098026-copy.fastq
show mkdir backup
show mv SRR098026-copy.fastq backup
cd backup
show mv SRR098026-copy.fastq SRR098026-backup.fastq
show ls
cd ..
show ls -l
show ls -l backup
show chmod -c u-w backup
show ls -l
echo; echo "\$ rm backup/SRR098026-backup.fastq"
if out=$(rm -f backup/SRR098026-backup.fastq 2>&1); then
  fail "removing a file from a write-protected directory should be refused"
fi
echo "$out"
[ -f backup/SRR098026-backup.fastq ] || fail "protected file was removed"
show chmod -c u+w backup
show chmod -c -w backup/SRR098026-backup.fastq
show ls -l backup
show chmod -c u+w backup/SRR098026-backup.fastq
show rm -r backup
[ ! -e backup ] || fail "backup directory still exists"

echo; echo "-- permissions exercise"
cp SRR098026.fastq SRR098026-backup.fastq
cp SRR097977.fastq SRR097977-backup.fastq
mkdir backup
mv ./*-backup.fastq backup
show chmod -c go+r backup/SRR097977-backup.fastq backup/SRR098026-backup.fastq
show chmod -c -w backup/SRR097977-backup.fastq backup/SRR098026-backup.fastq
show ls -l backup
chmod u+w backup/*-backup.fastq
rm -r backup

echo; echo "== redirection.qmd"
show grep -c NNNNNNNNNN SRR098026.fastq
grep -B1 -A2 NNNNNNNNNN SRR098026.fastq > bad_reads.txt
show wc -l bad_reads.txt
expect "bad reads line count" "537" "$(wc -l < bad_reads.txt | tr -d ' ')"
grep -B1 -A2 NNNNNNNNNN SRR097977.fastq >> bad_reads.txt
show wc -l bad_reads.txt
for filename in *.fastq; do
  name=$(basename "$filename" .fastq)
  echo "$name"
done
rm bad_reads.txt

echo; echo "== scripting.qmd"
printf '%s\n' 'grep -B1 -A2 -h NNNNNNNNNN *.fastq | grep -v '"'"'^--'"'"' > scripted_bad_reads.txt' > bad-reads-script.sh
show ls -l bad-reads-script.sh
show bash bad-reads-script.sh
show wc -l scripted_bad_reads.txt
show chmod +x bad-reads-script.sh
show ls -l bad-reads-script.sh
show ./bad-reads-script.sh
rm bad-reads-script.sh scripted_bad_reads.txt
echo; echo "\$ which curl"; which curl || echo "(not found)"
echo; echo "\$ which wget"; which wget || echo "(not found)"

echo; echo "== organisation.qmd"
cd
show mkdir dc_workshop
show mkdir dc_workshop/docs dc_workshop/data dc_workshop/results
show ls -R dc_workshop
rm -r dc_workshop

echo; echo "Walkthrough passed."
