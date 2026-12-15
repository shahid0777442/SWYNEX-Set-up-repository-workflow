# Branch protection settings (apply on a real GitHub repo; sandbox repos only)
Settings > Branches > Add rule (or Rulesets) for `main`:
- Require a pull request before merging; 1+ approvals; dismiss stale approvals
- Require review from Code Owners (.github/CODEOWNERS)
- Require status check `validate-data` (from .github/workflows/ci.yml) and branch up to date
- Restrict who can push to matching branches; no force pushes; no deletions
- Include administrators; require linear/merge-commit history per team choice
Rule for `develop`: PR + `validate-data` required, no force push/delete.
Tags `v*`: restrict creation to release managers.
