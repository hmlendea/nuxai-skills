<#
.SYNOPSIS
Installs the GitHub Copilot Memories library for every detected agent host:
GitHub Copilot (VS Code and the Copilot CLI) and OpenAI Codex.

.DESCRIPTION
Links the library directories into the detected agent homes. Windows requires
either an elevated PowerShell session or Developer Mode, because symbolic links
require that privilege.

.PARAMETER All
Install every supported host, regardless of detection.

.PARAMETER Copilot
Install only GitHub Copilot, regardless of detection.

.PARAMETER Codex
Install only OpenAI Codex, regardless of detection.

.PARAMETER Help
Print the usage message.

.EXAMPLE
.\install.ps1 -All

.NOTES
Environment variables:
  COPILOT_HOME                 GitHub Copilot home, `~/.copilot` by default.
  CODEX_HOME                   OpenAI Codex home, `~/.codex` by default.
  GITHUB_COPILOT_MEMORIES_DIR  Clone used when this script runs outside a clone.
#>

[CmdletBinding()]
param(
    [switch] $All,
    [switch] $Copilot,
    [switch] $Codex,
    [switch] $Help
)

Set-StrictMode -Version Latest
$ErrorActionPreference = 'Stop'

$RepositoryUrl = 'https://github.com/hmlendea/github-copilot-memories.git'
$RepositoryName = 'github-copilot-memories'
$DefaultCloneDirectory = Join-Path $env:LOCALAPPDATA $RepositoryName

function Write-Info {
    param([Parameter(Mandatory)][string] $Message)

    Write-Host $Message
}

function Write-ErrorMessage {
    param([Parameter(Mandatory)][string] $Message)

    Write-Host "[ERROR] $Message" -ForegroundColor Red -ErrorAction Continue
}

function Show-Usage {
    Write-Info @'
Usage: install.ps1 [options]

Links the GitHub Copilot Memories library into every detected agent host.

Options:
  -All       Install every supported host, regardless of detection.
  -Copilot   Install only GitHub Copilot, regardless of detection.
  -Codex     Install only OpenAI Codex, regardless of detection.
  -Help      Print this message.

Without an option, the installer detects GitHub Copilot (the copilot command,
the Copilot home, or a VS Code user directory) and OpenAI Codex (the codex
command, CODEX_HOME, or the Codex home), and installs each host it finds.
'@
}

function Get-CopilotHome {
    if ($env:COPILOT_HOME) {
        return $env:COPILOT_HOME
    }

    return Join-Path $env:USERPROFILE '.copilot'
}

function Get-CodexHome {
    if ($env:CODEX_HOME) {
        return $env:CODEX_HOME
    }

    return Join-Path $env:USERPROFILE '.codex'
}

function Get-VscodeUserDirectories {
    $ApplicationData = $env:APPDATA
    $Flavours = @('Code', 'Code - OSS', 'Code - Insiders', 'VSCodium')

    foreach ($Flavour in $Flavours) {
        Join-Path (Join-Path $ApplicationData $Flavour) 'User'
    }
}

function Test-CopilotDetected {
    if (Test-Path -LiteralPath (Get-CopilotHome) -PathType Container) {
        return $true
    }

    if (Get-Command -Name 'copilot' -ErrorAction SilentlyContinue) {
        return $true
    }

    foreach ($UserDirectory in Get-VscodeUserDirectories) {
        if (Test-Path -LiteralPath $UserDirectory -PathType Container) {
            return $true
        }
    }

    return $false
}

function Test-CodexDetected {
    if (Test-Path -LiteralPath (Get-CodexHome) -PathType Container) {
        return $true
    }

    if (Get-Command -Name 'codex' -ErrorAction SilentlyContinue) {
        return $true
    }

    return $false
}

function Resolve-RepositoryRoot {
    $ScriptDirectory = $PSScriptRoot

    if ($ScriptDirectory) {
        $CandidateRoot = Split-Path -Parent $ScriptDirectory

        if ((Test-Path -LiteralPath (Join-Path $CandidateRoot 'instructions') -PathType Container) -and
            (Test-Path -LiteralPath (Join-Path $CandidateRoot 'skills') -PathType Container)) {
            return $CandidateRoot
        }
    }

    if ($env:GITHUB_COPILOT_MEMORIES_DIR) {
        $CloneDirectory = $env:GITHUB_COPILOT_MEMORIES_DIR
    } else {
        $CloneDirectory = $DefaultCloneDirectory
    }

    if (-not (Test-Path -LiteralPath (Join-Path $CloneDirectory '.git') -PathType Container)) {
        Write-Info "Cloning $RepositoryUrl into $CloneDirectory."
        git clone $RepositoryUrl $CloneDirectory
    }

    return $CloneDirectory
}

function New-DirectoryLink {
    param(
        [Parameter(Mandatory)][string] $SourcePath,
        [Parameter(Mandatory)][string] $DestinationPath
    )

    $ParentDirectory = Split-Path -Parent $DestinationPath

    if (-not (Test-Path -LiteralPath $ParentDirectory -PathType Container)) {
        New-Item -ItemType Directory -Path $ParentDirectory -Force | Out-Null
    }

    $Item = Get-Item -LiteralPath $DestinationPath -Force -ErrorAction SilentlyContinue

    if ($Item) {
        if ($Item.LinkType) {
            Remove-Item -LiteralPath $DestinationPath -Force
        } else {
            $BackupPath = "$DestinationPath.backup"

            if (Test-Path -LiteralPath $BackupPath) {
                Remove-Item -LiteralPath $BackupPath -Recurse -Force
            }

            Move-Item -LiteralPath $DestinationPath -Destination $BackupPath
            Write-Info "Moved $DestinationPath to $BackupPath."
        }
    }

    New-Item -ItemType SymbolicLink -Path $DestinationPath -Target $SourcePath | Out-Null
    Write-Host "  $DestinationPath -> $SourcePath"
}

function Install-Copilot {
    param([Parameter(Mandatory)][string] $SourceRoot)

    $CopilotHome = Get-CopilotHome

    Write-Info 'GitHub Copilot (VS Code and the Copilot CLI):'

    if (-not (Test-Path -LiteralPath $CopilotHome -PathType Container)) {
        New-Item -ItemType Directory -Path $CopilotHome -Force | Out-Null
    }

    New-DirectoryLink -SourcePath (Join-Path $SourceRoot 'instructions') -DestinationPath (Join-Path $CopilotHome 'instructions')
    New-DirectoryLink -SourcePath (Join-Path $SourceRoot 'skills') -DestinationPath (Join-Path $CopilotHome 'skills')
    New-DirectoryLink -SourcePath (Join-Path $SourceRoot 'agents') -DestinationPath (Join-Path $CopilotHome 'agents')
}

function Install-Codex {
    param([Parameter(Mandatory)][string] $SourceRoot)

    $CodexHome = Get-CodexHome

    Write-Info 'OpenAI Codex:'

    if (-not (Test-Path -LiteralPath $CodexHome -PathType Container)) {
        New-Item -ItemType Directory -Path $CodexHome -Force | Out-Null
    }

    New-DirectoryLink -SourcePath (Join-Path $SourceRoot 'skills') -DestinationPath (Join-Path $CodexHome 'skills')
    New-DirectoryLink -SourcePath (Join-Path $SourceRoot 'codex/AGENTS.md') -DestinationPath (Join-Path $CodexHome 'AGENTS.md')
    New-DirectoryLink -SourcePath (Join-Path $SourceRoot 'instructions') -DestinationPath (Join-Path $CodexHome 'instructions')
}

if ($Help) {
    Show-Usage
    exit 0
}

$RepositoryRoot = Resolve-RepositoryRoot
Write-Info "Using library source: $RepositoryRoot"

$HostInstalled = $false
$InstallCopilot = $All -or $Copilot -or (-not ($All -or $Copilot -or $Codex) -and (Test-CopilotDetected))
$InstallCodex = $All -or $Codex -or (-not ($All -or $Copilot -or $Codex) -and (Test-CodexDetected))

if ($InstallCopilot) {
    Install-Copilot -SourceRoot $RepositoryRoot
    $HostInstalled = $true
} else {
    Write-Info 'GitHub Copilot was not detected and was skipped. Use -Copilot to install it anyway.'
}

if ($InstallCodex) {
    Install-Codex -SourceRoot $RepositoryRoot
    $HostInstalled = $true
} else {
    Write-Info 'OpenAI Codex was not detected and was skipped. Use -Codex to install it anyway.'
}

if (-not $HostInstalled) {
    Write-Info 'No supported agent host was detected. Use -All, -Copilot, or -Codex to install regardless.'
    exit 0
}

Write-Info 'Installation complete. Reload the VS Code window or start a new agent session, and keep the clone in place because every link points inside it.'