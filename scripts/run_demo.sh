#!/bin/bash
# Reproduces the whole workflow locally in a sandbox. Usage: bash scripts/run_demo.sh
set -u
SRC="$(cd "$(dirname "$0")/.." && pwd)"
W=$(mktemp -d); LOG="$SRC/evidence/demo-log.txt"; : > "$LOG"
say(){ echo -e "\n### $*" | tee -a "$LOG"; }
run(){ echo "\$ $*" | tee -a "$LOG"; "$@" 2>&1 | tee -a "$LOG"; return ${PIPESTATUS[0]}; }
git config --global init.defaultBranch main >/dev/null 2>&1
export GIT_AUTHOR_NAME=Demo GIT_AUTHOR_EMAIL=demo@example.invalid GIT_COMMITTER_NAME=Demo GIT_COMMITTER_EMAIL=demo@example.invalid

say "SETUP: bare origin with protection hook + working clone"
git init -q --bare "$W/origin.git"; cp "$SRC/hooks/update" "$W/origin.git/hooks/update"
git clone -q "$W/origin.git" "$W/work" 2>/dev/null; cd "$W/work"
cp -r "$SRC"/{data,scripts,docs,.github} . ; git add -A; git commit -qm "chore: bootstrap repo"
git push -q origin main 2>&1 | tee -a "$LOG"          # bootstrap: allowed once (old ref = zero)
git checkout -q -b develop; git push -q origin develop

say "T01 NORMAL: validate original practice-data.csv -> output"
run python3 scripts/validate_data.py data/practice-data.csv --out output/validated-data.csv; echo "exit=$?" | tee -a "$LOG"
run cat output/release-manifest.json

say "T02 EMPTY INPUT: header-only CSV"
printf 'run_id,stage,status,duration_seconds,version\n' > /tmp/empty.csv
run python3 scripts/validate_data.py /tmp/empty.csv; echo "exit=$?" | tee -a "$LOG"

say "T03 CONSTRAINT VIOLATION: bad stage, negative duration, duplicate id"
printf 'run_id,stage,status,duration_seconds,version\nRUN-0001,teleported,open,-5,Version 1\nRUN-0001,shipped,open,10,Version 1\n' > /tmp/bad.csv
run python3 scripts/validate_data.py /tmp/bad.csv; echo "exit=$?" | tee -a "$LOG"

say "T04 PROTECTION: direct commit pushed to main must be REJECTED"
git checkout -q main; echo "# sneaky" >> data/data-dictionary.csv; git commit -qam "direct change"
run bash "$SRC/scripts/guarded_push.sh" "$W/origin.git" main; echo "push exit=$?" | tee -a "$LOG"
git reset -q --hard origin/main

say "T05 PROTECTION: force-push / delete of main must be REJECTED"
run bash "$SRC/scripts/guarded_push.sh" "$W/origin.git" :main; echo "delete exit=$?" | tee -a "$LOG"

say "T06 HAPPY PATH: feature -> develop -> release/1.0 -> main (+ tag)"
git checkout -q develop; git checkout -q -b feature/add-readme-note
echo "Release notes draft" > docs/notes.md; git add -A; git commit -qm "docs: add notes"
git push -q origin feature/add-readme-note
git checkout -q develop; git merge -q --no-ff feature/add-readme-note -m "Merge PR #1: feature/add-readme-note into develop"; git push -q origin develop
git checkout -q -b release/1.0; git push -q origin release/1.0
git checkout -q main; git merge -q --no-ff release/1.0 -m "Merge PR #2: release/1.0 into main"
run bash "$SRC/scripts/guarded_push.sh" "$W/origin.git" main; echo "push exit=$?" | tee -a "$LOG"
git tag -a v1.0.0 -m "Release 1.0.0"; run git push origin v1.0.0
run git log --graph --oneline --all

say "T07 PROTECTION: release with invalid data must be BLOCKED (required check fails)"
git checkout -q develop; git checkout -q -b release/1.1
sed -i 's/RUN-0002,shipped/RUN-0002,teleported/' data/practice-data.csv; git commit -qam "bad data"
git push -q origin release/1.1
git checkout -q main; git merge -q --no-ff release/1.1 -m "Merge PR #3: release/1.1 into main"
run bash "$SRC/scripts/guarded_push.sh" "$W/origin.git" main; echo "push exit=$?" | tee -a "$LOG"
echo; echo "Sandbox: $W (temporary, safe to delete)" | tee -a "$LOG"
