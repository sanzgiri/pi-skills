#!/usr/bin/env bash
# Findability audit for a GitHub repo + its deployed site.
# Usage: ./audit.sh <owner/name> <live_url>
# Example: ./audit.sh sanzgiri/thinking_tools https://tools-for-thinking.netlify.app
#
# Read-only: makes no changes. Requires `gh` (authed) for the GitHub section
# and `curl` for the site section. Both sections degrade gracefully if a tool
# or argument is missing.

set -uo pipefail

REPO="${1:-}"
URL="${2:-}"

ok()   { printf "  \033[32m✓\033[0m %s\n" "$1"; }
miss() { printf "  \033[31m✗\033[0m %s\n" "$1"; }
info() { printf "  • %s\n" "$1"; }

echo "================ GitHub repo ================"
if [[ -z "$REPO" ]]; then
  # Try to derive from the current repo's origin remote.
  REPO=$(git config --get remote.origin.url 2>/dev/null \
    | sed -E 's#(git@github.com:|https://github.com/)##; s/\.git$//')
  [[ -n "$REPO" ]] && info "derived repo from git remote: $REPO"
fi

if [[ -z "$REPO" ]]; then
  miss "no <owner/name> given and none derivable from git remote"
elif ! command -v gh >/dev/null 2>&1; then
  miss "gh CLI not found — skipping GitHub checks (install: https://cli.github.com)"
else
  JSON=$(gh repo view "$REPO" --json description,homepageUrl,repositoryTopics,licenseInfo 2>/dev/null)
  if [[ -z "$JSON" ]]; then
    miss "could not read $REPO (auth? typo? private?)"
  else
    DESC=$(printf '%s' "$JSON" | sed -nE 's/.*"description":"([^"]*)".*/\1/p')
    HOME=$(printf '%s' "$JSON" | sed -nE 's/.*"homepageUrl":"([^"]*)".*/\1/p')
    LIC=$(printf  '%s' "$JSON" | grep -o '"licenseInfo":[^,}]*' | grep -v null || true)
    TOPN=$(printf '%s' "$JSON" | grep -o '"name"' | wc -l | tr -d ' ')

    [[ -n "$DESC" ]] && ok "description set" || miss "description empty"
    [[ -n "$HOME" ]] && ok "website/homepage set: $HOME" || miss "website/homepage URL not set"
    [[ -n "$LIC"  ]] && ok "license present" || miss "no license (add one, e.g. MIT)"
    if [[ "$TOPN" -gt 0 ]]; then ok "$TOPN topic(s) set"; else miss "no topics (add 5-12)"; fi
  fi
fi

echo ""
echo "================ Deployed site ================"
if [[ -z "$URL" ]]; then
  miss "no <live_url> given — skipping site checks"
elif ! command -v curl >/dev/null 2>&1; then
  miss "curl not found — skipping site checks"
else
  URL="${URL%/}"  # strip trailing slash
  code() { curl -s -o /dev/null -w "%{http_code}" -L "$1"; }

  HC=$(code "$URL/");           [[ "$HC" == "200" ]] && ok "homepage 200" || miss "homepage returned $HC"
  RC=$(code "$URL/robots.txt"); [[ "$RC" == "200" ]] && ok "robots.txt present" || miss "robots.txt missing ($RC)"
  SC=$(code "$URL/sitemap.xml")
  if [[ "$SC" == "200" ]]; then
    N=$(curl -s -L "$URL/sitemap.xml" | grep -o "<loc>" | wc -l | tr -d ' ')
    ok "sitemap.xml present (${N} url(s))"
  else
    miss "sitemap.xml missing ($SC)"
  fi

  HEAD=$(curl -s -L "$URL/")
  printf '%s' "$HEAD" | grep -qi "<title>"                 && ok "has <title>"            || miss "no <title>"
  printf '%s' "$HEAD" | grep -qi 'name="description"'      && ok "has meta description"   || miss "no meta description"
  printf '%s' "$HEAD" | grep -qi 'property="og:'           && ok "has OpenGraph tags"     || miss "no OpenGraph tags"
  printf '%s' "$HEAD" | grep -qi 'name="twitter:'          && ok "has Twitter card tags"  || miss "no Twitter card tags"
  printf '%s' "$HEAD" | grep -qi 'rel="canonical"'         && ok "has canonical link"     || miss "no canonical link"
fi

echo ""
echo "Next: fix ✗ items, then submit the sitemap to Google Search Console & Bing."
