#!/usr/bin/env bash
# ============================================================
# SHARED STANDARD: DO NOT EDIT WITHOUT EXPLICIT AUTHORIZATION
# SOURCE: https://github.com/pup-pack/templates
# ============================================================
# sit.sh (ALL-PY-SRC-REPOS)
# ============================================================
# Updated: 2026-12-23
# FOR: macOS and Linux (bash or zsh). On Windows, use sit.ps1 instead.
#
# WHAT: Gets a project situated in one command: installs Python,
#       updates and syncs dependencies, runs Git hooks, type checks,
#       runs tests, and builds the docs.
#
# HOW: 1. Open the project folder in VS Code.
#         Use one VS Code window per project.
#         Check: the Explorer (left side) shows sit.sh at the top level,
#         not inside another folder. If not, choose File > Open Folder
#         and select the folder that contains sit.sh.
#      2. Open a terminal: in the VS Code menu, choose Terminal > New Terminal.
#         It opens in the project folder.
#      3. Paste this command and press Return (Mac) or Enter (Linux):
#
#         bash sit.sh
#
# OBS: Updates dependency and hook versions, then stages changes
#      with git add . Review all changes before committing.
# OBS: Skips tests or docs with a note if tests/ or zensical.toml is missing.
# ============================================================

set -euo pipefail

# WHY: Color only when writing to a terminal.
if [ -t 1 ]; then
    RED=$'\033[31m'; YELLOW=$'\033[33m'; GREEN=$'\033[32m'; RESET=$'\033[0m'
else
    RED=""; YELLOW=""; GREEN=""; RESET=""
fi

# WHY: Stop on the first required step that fails.
step() {
    local code=0
    "$@" || code=$?
    if [ "$code" -ne 0 ]; then
        printf '%sFAILED (exit %s): %s%s\n' "$RED" "$code" "$*" "$RESET"
        exit "$code"
    fi
}

# WHY: Report a problem without stopping the remaining steps.
report_only() {
    local note="$1"
    shift
    "$@" || printf '%sNOTE: %s%s\n' "$YELLOW" "$note" "$RESET"
}

skip() {
    printf '%sSKIPPED: %s%s\n' "$YELLOW" "$1" "$RESET"
}

# === Environment ===
step uv python install
step uv lock --upgrade
step uv sync
report_only "uv audit reported a dependency issue (see above). Continuing; update dependencies when a fix is available." \
    uv audit

# === Git hooks ===
step uvx prek install --force
step uvx prek update

# run git hooks (first pass may correct files)
step git add .
uvx prek run --all-files || true

# stage corrections and require a successful second pass
step git add .
step uvx prek run --all-files

# === Type check ===
report_only "ty found type issues (see above). Continuing; fix them when you can." \
    uv run ty check

# === Tests ===
if [ -d tests ] && [ -n "$(find tests -type f \( -name 'test_*.py' -o -name '*_test.py' \))" ]; then
    code=0
    uv run python -m pytest || code=$?
    if [ "$code" -eq 5 ]; then
        # OBS: pytest exit code 5 means no tests were collected.
        skip "pytest found no tests. Add at least one function named test_... to a file in tests/."
    elif [ "$code" -ne 0 ]; then
        printf '%sFAILED (exit %s): tests did not pass. Read the pytest output above.%s\n' "$RED" "$code" "$RESET"
        exit "$code"
    fi
else
    skip "To run tests, add a tests/ folder to the project root with at least one test file, such as tests/test_example.py."
fi

# === Docs ===
if [ -f zensical.toml ]; then
    step uv run python -m zensical build
else
    skip "To build docs, add zensical.toml to the project root folder."
fi

printf '%sDone. Review all changes before committing and pushing.%s\n' "$GREEN" "$RESET"
