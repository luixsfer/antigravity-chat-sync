$ErrorActionPreference = "Stop"

# Configure your GitHub repository below before publishing
$Repo = "<SEU-USUARIO>/antigravity-chat-sync"
$Branch = "main"
$TargetDir = Join-Path $env:USERPROFILE ".gemini\config\plugins\chat-sync"

function Install-FromRoot {
  param([Parameter(Mandatory = $true)][string]$RootDir)

  $DistDir = Join-Path $RootDir "dist\chat-sync"
  if (-not (Test-Path (Join-Path $DistDir "plugin.json"))) {
    if (-not (Test-Path (Join-Path $RootDir "package.json"))) {
      throw "Could not find dist\chat-sync\plugin.json or package.json in $RootDir"
    }
    Write-Host "Prebuilt dist not found. Installing dependencies and building..." -ForegroundColor Yellow
    Push-Location $RootDir
    try {
      if (-not (Test-Path (Join-Path $RootDir "node_modules"))) {
        & npm.cmd install
        if ($LASTEXITCODE -ne 0) { throw "npm install failed." }
      }
      & npm.cmd run build
      if ($LASTEXITCODE -ne 0) { throw "npm run build failed." }
    } finally {
      Pop-Location
    }
  }

  Write-Host "Installing Chat Sync plugin to $TargetDir ..." -ForegroundColor Cyan
  if (Test-Path $TargetDir) {
    Remove-Item -Path $TargetDir -Recurse -Force
  }
  New-Item -ItemType Directory -Path $TargetDir -Force | Out-Null
  Copy-Item -Path (Join-Path $DistDir "*") -Destination $TargetDir -Recurse -Force

  Write-Host ""
  Write-Host "Chat Sync installed successfully!" -ForegroundColor Green
  Write-Host "Next steps:"
  Write-Host "  1. Open Google Antigravity 2.0 (restart or refresh Plugins if already open)."
  Write-Host "  2. Click 'Chat Sync' in the left sidebar or '+' menu in the side pane."
  Write-Host "  3. Sync starts DISABLED by default. Connect your account and review the dry-run preview before uploading."
}

$LocalScriptPath = $PSCommandPath
if ($LocalScriptPath -and (Test-Path $LocalScriptPath)) {
  $ScriptDir = Split-Path -Parent $LocalScriptPath
  Install-FromRoot -RootDir $ScriptDir
} else {
  if ($Repo -like "*<SEU-USUARIO>*") {
    throw "Update `$Repo in install.ps1 with your GitHub username/repo before using remote install."
  }
  $TempBase = Join-Path $env:TEMP ("antigravity-chat-sync-" + [guid]::NewGuid().ToString("N"))
  $ZipPath = Join-Path $TempBase "repo.zip"
  $ExtractDir = Join-Path $TempBase "src"
  $ZipUrl = "https://github.com/$Repo/archive/refs/heads/$Branch.zip"

  New-Item -ItemType Directory -Path $TempBase -Force | Out-Null
  try {
    Write-Host "Downloading $ZipUrl ..." -ForegroundColor Cyan
    Invoke-WebRequest -Uri $ZipUrl -OutFile $ZipPath -UseBasicParsing
    Expand-Archive -Path $ZipPath -DestinationPath $ExtractDir -Force
    $RepoRoot = Get-ChildItem -Path $ExtractDir -Directory | Select-Object -First 1 -ExpandProperty FullName
    if (-not $RepoRoot) { throw "Downloaded archive appears to be empty." }
    Install-FromRoot -RootDir $RepoRoot
  } finally {
    if (Test-Path $TempBase) {
      Remove-Item -Path $TempBase -Recurse -Force -ErrorAction SilentlyContinue
    }
  }
}
