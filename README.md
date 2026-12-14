# llm-config-install

Public first step for setting up a machine from the private `NESDUB/llm-config` repo
(Claude Code, Codex CLI and Antigravity, plus their MCP servers, skills and instruction files).

```sh
curl -fsSL https://raw.githubusercontent.com/NESDUB/llm-config-install/main/install.sh | bash
```

What [`install.sh`](install.sh) does, and nothing else:

1. **macOS:** installs Homebrew if it is missing (this also installs Apple's command-line tools, including git).
   **Linux:** installs git and the GitHub CLI with `dnf` or `apt` if they are missing.
2. Installs the GitHub CLI (`gh`) and asks you to sign in to GitHub once, in the browser.
3. Downloads `install.sh` from the private `llm-config` repo through that login and runs it, which starts the
   interactive setup.

This repo contains no configuration. Without access to the private repo, step 3 stops with an error.

Pass setup options after `-s --`, for example a preview that changes nothing:

```sh
curl -fsSL https://raw.githubusercontent.com/NESDUB/llm-config-install/main/install.sh | bash -s -- --dry-run
```

Use `LLMCFG_REF=<branch>` to run the setup from a branch other than `main`.
