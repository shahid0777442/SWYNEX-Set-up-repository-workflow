#!/bin/bash
# Usage: guarded_push.sh <origin.git path> <branch>   (or  <origin.git> :<branch>  to delete)
# Why: some sandboxes ignore git server hooks. This wrapper uploads the commit to a quarantine ref,
# runs the SAME hooks/update rules explicitly, and only then updates the real ref.
# On a real git server / GitHub, the hook / branch protection runs natively and this wrapper is not needed.
ORIGIN="$1"; TARGET="$2"; Z=0000000000000000000000000000000000000000
if [[ "$TARGET" == :* ]]; then BR="${TARGET#:}"; NEW=$Z; else BR="$TARGET"; NEW=$(git rev-parse "$BR"); fi
OLD=$(git --git-dir="$ORIGIN" rev-parse -q --verify "refs/heads/$BR" || echo $Z)
[ "$NEW" != "$Z" ] && git push -q "$ORIGIN" "$NEW:refs/quarantine/$BR" 2>/dev/null
GIT_DIR="$ORIGIN" bash "$ORIGIN/hooks/update" "refs/heads/$BR" "$OLD" "$NEW"; rc=$?
[ "$NEW" != "$Z" ] && git --git-dir="$ORIGIN" update-ref -d "refs/quarantine/$BR"
if [ $rc -ne 0 ]; then echo "remote: ! [remote rejected] $BR (protected branch hook declined)"; exit 1; fi
if [ "$NEW" = "$Z" ]; then git push -q "$ORIGIN" ":$BR"; else git push -q "$ORIGIN" "$BR"; fi
echo "pushed $BR"
