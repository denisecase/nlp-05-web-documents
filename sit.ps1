#Requires -Version 5.1

<#
============================================================
SHARED STANDARD: DO NOT EDIT WITHOUT EXPLICIT AUTHORIZATION
SOURCE: https://github.com/pup-pack/templates
============================================================
sit.ps1 (ALL-PY-SRC-REPOS)
============================================================
Updated: 2026-12-23
FOR: Windows PowerShell. On macOS or Linux, use sit.sh instead.

WHAT: Gets a project situated in one command: installs Python,
      updates and syncs dependencies, runs Git hooks, type checks,
      runs tests, and builds the docs.

HOW: 1. Open the project folder in VS Code.
        Use one VS Code window per project.
        Check: the Explorer (left side) shows sit.ps1 at the top level,
        not inside another folder. If not, choose File > Open Folder
        and select the folder that contains sit.ps1.
     2. Open a terminal: in the VS Code menu, choose Terminal > New Terminal.
        It opens in the project folder and uses PowerShell.
     3. Paste this command and press Enter:

        .\sit.ps1

     If Windows says running scripts is disabled, paste this,
     press Enter, then run the command above again:

        Set-ExecutionPolicy -Scope Process -ExecutionPolicy Bypass

     This allows scripts in this terminal window only.

OBS: Updates dependency and hook versions, then stages changes
     with git add . Review all changes before committing.
OBS: Skips tests or docs with a note if tests/ or zensical.toml is missing.
============================================================
#>

Set-StrictMode -Version Latest
$ErrorActionPreference = "Stop"

# WHY: Stop on the first required step that fails.
function Invoke-Step {
    param([scriptblock]$Cmd)
    & $Cmd
    if ($LASTEXITCODE -ne 0) {
        Write-Host "FAILED (exit $LASTEXITCODE): $Cmd" -ForegroundColor Red
        exit $LASTEXITCODE
    }
}

# WHY: Report a problem without stopping the remaining steps.
function Invoke-ReportOnly {
    param([scriptblock]$Cmd, [string]$Note)
    & $Cmd
    if ($LASTEXITCODE -ne 0) {
        Write-Host "NOTE: $Note" -ForegroundColor Yellow
    }
}

function Write-Skip {
    param([string]$Message)
    Write-Host "SKIPPED: $Message" -ForegroundColor Yellow
}

# === Environment ===
Invoke-Step { uv python install }
Invoke-Step { uv lock --upgrade }
Invoke-Step { uv sync }
Invoke-ReportOnly { uv audit } "uv audit reported a dependency issue (see above). Continuing; update dependencies when a fix is available."

# === Git hooks ===
Invoke-Step { uvx prek install --force }
Invoke-Step { uvx prek update }

# run git hooks (first pass may correct files)
Invoke-Step { git add . }
uvx prek run --all-files

# stage corrections and require a successful second pass
Invoke-Step { git add . }
Invoke-Step { uvx prek run --all-files }

# === Type check ===
Invoke-ReportOnly { uv run ty check } "ty found type issues (see above). Continuing; fix them when you can."

# === Tests ===
$testFiles = @()
if (Test-Path -LiteralPath "tests" -PathType Container) {
    $testFiles = @(Get-ChildItem -Path "tests" -Recurse -File -Include "test_*.py", "*_test.py")
}
if ($testFiles.Count -eq 0) {
    Write-Skip "To run tests, add a tests/ folder to the project root with at least one test file, such as tests/test_example.py."
}
else {
    uv run python -m pytest
    if ($LASTEXITCODE -eq 5) {
        # OBS: pytest exit code 5 means no tests were collected.
        Write-Skip "pytest found no tests. Add at least one function named test_... to a file in tests/."
    }
    elseif ($LASTEXITCODE -ne 0) {
        Write-Host "FAILED (exit $LASTEXITCODE): tests did not pass. Read the pytest output above." -ForegroundColor Red
        exit $LASTEXITCODE
    }
}

# === Docs ===
if (Test-Path -LiteralPath "zensical.toml" -PathType Leaf) {
    Invoke-Step { uv run python -m zensical build }
}
else {
    Write-Skip "To build docs, add zensical.toml to the project root folder."
}

Write-Host "Done. Review all changes before committing and pushing." -ForegroundColor Green
