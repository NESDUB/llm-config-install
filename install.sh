#!/usr/bin/env bash
# llm-config-install — public first step for setting up a machine from the private NESDUB/llm-config repo.
#
#   curl -fsSL https://raw.githubusercontent.com/NESDUB/llm-config-install/main/install.sh | bash
#
# What it does (and nothing else):
#   1. macOS: installs Homebrew if missing (which also installs Apple's command-line tools, incl. git).
#      Linux: installs git and the GitHub CLI with dnf or apt if missing.
#   2. installs the GitHub CLI (gh) and asks you to sign in to GitHub once, in the browser.
#   3. downloads install.sh from the private llm-config repo through that login and runs it.
# Everything about your setup lives in the private repo; this script contains none of it.
#
# Options are passed through to the setup, e.g.  ... | bash -s -- --dry-run
# Environment: LLMCFG_REF=<branch or tag>  (default: main)
set -euo pipefail

OWNER_REPO="NESDUB/llm-config"
REF="${LLMCFG_REF:-main}"

say() { printf '\033[36m==>\033[0m %s\n' "$*"; }
die() { printf '\033[31merror:\033[0m %s\n' "$*" >&2; exit 1; }
# A terminal may be absent (CI, headless) even when /dev/tty exists, so test by actually opening it.
has_tty() { (exec </dev/tty) 2>/dev/null; }
tty_in() { if has_tty; then "$@" </dev/tty; else "$@"; fi; }

case "$(uname -s)" in
  Darwin)
    if ! command -v brew >/dev/null 2>&1; then
      for b in /opt/homebrew/bin/brew /usr/local/bin/brew; do [ -x "$b" ] && eval "$("$b" shellenv)" && break; done
    fi
    if ! command -v brew >/dev/null 2>&1; then
      say "Installing Homebrew (it will ask for your Mac password)"
      tty_in /bin/bash -c "$(curl -fsSL https://raw.githubusercontent.com/Homebrew/install/HEAD/install.sh)"
      for b in /opt/homebrew/bin/brew /usr/local/bin/brew; do [ -x "$b" ] && eval "$("$b" shellenv)" && break; done
      command -v brew >/dev/null 2>&1 || die "Homebrew did not install"
    fi
    command -v gh >/dev/null 2>&1 || { say "Installing the GitHub CLI"; brew install gh; }
    ;;
  Linux)
    if ! command -v gh >/dev/null 2>&1 || ! command -v git >/dev/null 2>&1; then
      if command -v dnf >/dev/null 2>&1; then say "Installing git and the GitHub CLI (dnf)"; tty_in sudo dnf install -y git gh
      elif command -v apt-get >/dev/null 2>&1; then say "Installing git and the GitHub CLI (apt)"; tty_in sudo apt-get update; tty_in sudo apt-get install -y git gh
      else die "Install git and the GitHub CLI (https://cli.github.com), then re-run"; fi
    fi
    ;;
  *) die "unsupported OS: $(uname -s)" ;;
esac

if ! gh auth status >/dev/null 2>&1; then
  say "Sign in to GitHub (needed to read your private llm-config repo)"
  tty_in gh auth login --web --git-protocol https
fi
gh auth setup-git >/dev/null 2>&1 || true

say "Fetching the setup from ${OWNER_REPO} (${REF})"
tmp="$(mktemp -d)"; trap 'rm -rf "$tmp"' EXIT
gh api "repos/${OWNER_REPO}/contents/install.sh?ref=${REF}" -H "Accept: application/vnd.github.raw" > "$tmp/install.sh" \
  || die "Could not read ${OWNER_REPO}/install.sh at '${REF}'. Is this GitHub account allowed to see it?"

LLMCFG_REPO="github:${OWNER_REPO}#${REF}" exec bash "$tmp/install.sh" "$@"
