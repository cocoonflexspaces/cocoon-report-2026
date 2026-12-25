#!/bin/bash
# Puts this folder online as a password page. Run it again to update.
set -e
cd "$(dirname "$0")"
R=cocoonflexspaces/cocoon-report-2026
command -v gh >/dev/null || { echo "GitHub CLI (gh) is missing."; exit 1; }
[ "$(gh api user -q .login)" = cocoonflexspaces ] || { echo "Sign in to gh as cocoonflexspaces first: gh auth switch"; exit 1; }
[ -d .git ] || git init -q -b main
git add -A
git diff --cached --quiet || git commit -qm "Private page"
gh repo view $R >/dev/null 2>&1 || gh repo create $R --public >/dev/null
gh auth setup-git
git remote get-url origin >/dev/null 2>&1 || git remote add origin https://github.com/$R.git
# This folder always holds the full, current version of the site
git push -qf origin main
gh api repos/$R/pages >/dev/null 2>&1 || gh api -X POST repos/$R/pages -f "source[branch]=main" -f "source[path]=/" >/dev/null
echo "Done. In a minute or two: https://cocoonflexspaces.github.io/cocoon-report-2026/"
