# SWYNEX-Set-up-repository-workflow

Repository workflow and protected release path (simulated practice case)
All data is synthetic. No credentials, real accounts or production systems are used.

## Workflow diagram
![Workflow diagram](docs/workflow.svg)

Files: `docs/workflow.svg` (vector), `docs/workflow.png` (image copy), `docs/workflow.mmd` (Mermaid source, renders on GitHub):

```mermaid
flowchart LR
  F[feature/* branch] -->|PR + CI validate-data + 1 review| D[develop]
  D -->|cut release| R[release/x.y]
  R -->|PR + required check + CODEOWNERS approval| M[main PROTECTED]
  M -->|annotated tag| T[vX.Y.Z]
  H[hotfix/*] -->|PR to main and develop| M
  X[direct push / force push / delete] -.->|REJECTED| M
  subgraph Original-to-output
    I[data/practice-data.csv] --> V[validate_data.py] --> O[output/validated-data.csv + release-manifest.json]
  end
```

## Tools
git, python3 (standard library only), bash, Mermaid/SVG for the diagram. No credentials, no network access needed.

## Inputs
- `data/practice-data.csv` (24 rows, supplied), `data/data-dictionary.csv`, `data/mock-input.json` (same 24 records in JSON; reference only), `docs/validation-template.csv` (template filled in as `evidence/validation-report.csv`).
- Synthetic extra inputs created for tests (documented): an empty CSV (T02), an invalid CSV with bad stage / negative duration / duplicate id (T03), and a deliberately corrupted release branch (T07).

## Files
- `original/practice-data.csv` untouched input (+ `SHA256SUMS`); `work/working-copy.csv` working copy; `output/` results.
- `docs/input-assumptions.md` (written before changes, field names/units); `docs/change-log.md` (what changed: nothing in the data).

## Branch model
`feature/*` -> `develop` -> `release/x.y` -> `main` (protected) -> tag `vX.Y.Z`; `hotfix/*` -> `main` then back-merge to `develop`. Diagram: `docs/workflow.svg` (source `docs/workflow.mmd`).

## Protection rules for main
1. No direct commits (only merge commits from a `release/*` branch).
2. No force-push or deletion.
3. `validate-data` must pass on the release content.
4. On GitHub additionally: PR review + CODEOWNERS (`docs/branch-protection.md`, `.github/workflows/ci.yml`).

## Original-to-output
`original/practice-data.csv` -> copy `work/working-copy.csv` -> `scripts/validate_data.py` (rules from data dictionary: run_id `RUN-####` unique; stage in received/processing/shipped/complete; status in open/pending/closed; duration_seconds integer >= 0; version `Version N`) -> `output/validated-data.csv` + `output/release-manifest.json` (row count, SHA-256 of input).

## Reproduce
Requirements: git, python3, bash. Run `bash scripts/run_demo.sh`. It builds a temporary bare "origin" with the protection hook, runs tests T01-T07 and writes `evidence/demo-log.txt`. Results: `evidence/validation-report.csv` (7/7 pass).

## Assumptions and limitations
- The rules for allowed stage/status values are inferred from the 24 supplied rows (assumption).
- Local bare repo + `hooks/update` simulates GitHub branch protection; the real GitHub settings are documented but not applied (no real account used).
- The sandbox ignored git server hooks, so `scripts/guarded_push.sh` runs the same hook explicitly before pushing. On a real git server/GitHub, enforcement is native.
- Review/approval and CODEOWNERS rules are documented only; they are not testable locally.
