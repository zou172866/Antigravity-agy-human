<#
.SYNOPSIS
  Zero-dependency Windows installer/uninstaller for agy-human (Google Antigravity plugin).
.DESCRIPTION
  Syncs agy-human plugin files into $HOME\.gemini\config\plugins\agy-human (excluding .git)
  without requiring Node.js or Python and without modifying config.json.
  Supports both remote one-liner (`irm ... | iex`) and local repository runs.
.EXAMPLE
  irm https://raw.githubusercontent.com/zou172866/Antigravity-agy-human/main/install.ps1 | iex
.EXAMPLE
  .\install.ps1
.EXAMPLE
  .\install.ps1 -Uninstall
.EXAMPLE
  & ([scriptblock]::Create((irm https://raw.githubusercontent.com/zou172866/Antigravity-agy-human/main/install.ps1))) -Uninstall
#>
param(
  [switch]$Uninstall,
  [string]$TargetDir = ""
)

$ErrorActionPreference = "Stop"

$RepoSlug = "zou172866/Antigravity-agy-human"
$RepoGitUrl = "https://github.com/$RepoSlug.git"
$RepoZipUrl = "https://github.com/$RepoSlug/archive/refs/heads/main.zip"
$ScriptPath = $MyInvocation.MyCommand.Path

function Fail-Install {
  param([string]$Message)
  if ($ScriptPath) {
    [Console]::Error.WriteLine("Error: $Message")
    exit 1
  }
  throw $Message
}

function Normalize-FullPath {
  param(
    [string]$PathValue,
    [string]$BaseHome
  )
  $p = $PathValue.Trim()
  if ($p -eq "~") {
    $p = $BaseHome
  } elseif ($p -match '^~[\\/]') {
    $p = Join-Path $BaseHome $p.Substring(2)
  }

  $cwd = (Get-Location).ProviderPath
  if ($p -match '^[\\/](?![\\/])') {
    $cwdRoot = [System.IO.Path]::GetPathRoot($cwd)
    $p = Join-Path $cwdRoot $p.TrimStart('\', '/')
  } elseif ($p -match '^[A-Za-z]:(?![\\/])') {
    $driveName = $p.Substring(0, 1)
    $driveLoc = (Get-Location -PSDrive $driveName -ErrorAction SilentlyContinue)
    $baseDir = if ($driveLoc) { $driveLoc.ProviderPath } else { "${driveName}:\" }
    $p = Join-Path $baseDir $p.Substring(2)
  } elseif (-not [System.IO.Path]::IsPathRooted($p)) {
    $p = Join-Path $cwd $p
  }

  $full = [System.IO.Path]::GetFullPath($p)
  $root = [System.IO.Path]::GetPathRoot($full)
  if ($full -ine $root) {
    $full = $full.TrimEnd('\', '/')
  }
  return $full
}

function Test-PathInside {
  param(
    [string]$Parent,
    [string]$Child
  )
  $prefix = if ($Parent.EndsWith('\')) { $Parent } else { $Parent + '\' }
  return $Child.StartsWith($prefix, [System.StringComparison]::OrdinalIgnoreCase)
}

function Test-PluginSource {
  param([string]$DirPath)
  if (-not $DirPath -or -not (Test-Path -LiteralPath $DirPath -PathType Container)) {
    return $false
  }
  $required = @(
    "plugin.json",
    "rules\AGENTS.md",
    "skills\wait-what\SKILL.md",
    "skills\pushback\SKILL.md"
  )
  foreach ($rel in $required) {
    if (-not (Test-Path -LiteralPath (Join-Path $DirPath $rel) -PathType Leaf)) {
      return $false
    }
  }
  return $true
}

function Sync-DirectoryInPlace {
  param(
    [string]$SourceDir,
    [string]$TargetDir
  )
  $srcPrefix = if ($SourceDir.EndsWith('\')) { $SourceDir } else { $SourceDir + '\' }
  $tgtPrefix = if ($TargetDir.EndsWith('\')) { $TargetDir } else { $TargetDir + '\' }

  $expectedDirs = New-Object 'System.Collections.Generic.HashSet[string]' ([System.StringComparer]::OrdinalIgnoreCase)
  $expectedFiles = New-Object 'System.Collections.Generic.HashSet[string]' ([System.StringComparer]::OrdinalIgnoreCase)

  $srcEntries = Get-ChildItem -LiteralPath $SourceDir -Recurse -Force
  foreach ($entry in $srcEntries) {
    $rel = $entry.FullName.Substring($srcPrefix.Length)
    $dstPath = Join-Path $TargetDir $rel
    if ($entry.PSIsContainer) {
      [void]$expectedDirs.Add($rel)
      if (Test-Path -LiteralPath $dstPath -PathType Leaf) {
        Remove-Item -LiteralPath $dstPath -Force
      }
      if (-not (Test-Path -LiteralPath $dstPath -PathType Container)) {
        [System.IO.Directory]::CreateDirectory($dstPath) | Out-Null
      }
    } else {
      [void]$expectedFiles.Add($rel)
      $dstParent = Split-Path -Parent $dstPath
      if (-not (Test-Path -LiteralPath $dstParent -PathType Container)) {
        [System.IO.Directory]::CreateDirectory($dstParent) | Out-Null
      }
      if (Test-Path -LiteralPath $dstPath -PathType Container) {
        Remove-Item -LiteralPath $dstPath -Recurse -Force
      } elseif (Test-Path -LiteralPath $dstPath -PathType Leaf) {
        $existing = Get-Item -LiteralPath $dstPath -Force
        if (($existing.Attributes -band [System.IO.FileAttributes]::ReadOnly) -ne 0) {
          $existing.Attributes = $existing.Attributes -band (-bnot [System.IO.FileAttributes]::ReadOnly)
        }
      }
      Copy-Item -LiteralPath $entry.FullName -Destination $dstPath -Force
    }
  }

  $tgtEntries = @(Get-ChildItem -LiteralPath $TargetDir -Recurse -Force)
  foreach ($entry in ($tgtEntries | Where-Object { -not $_.PSIsContainer })) {
    $rel = $entry.FullName.Substring($tgtPrefix.Length)
    if (-not $expectedFiles.Contains($rel)) {
      if (($entry.Attributes -band [System.IO.FileAttributes]::ReadOnly) -ne 0) {
        $entry.Attributes = $entry.Attributes -band (-bnot [System.IO.FileAttributes]::ReadOnly)
      }
      Remove-Item -LiteralPath $entry.FullName -Force
    }
  }
  foreach ($entry in ($tgtEntries | Where-Object { $_.PSIsContainer } | Sort-Object { $_.FullName.Length } -Descending)) {
    $rel = $entry.FullName.Substring($tgtPrefix.Length)
    if (-not $expectedDirs.Contains($rel)) {
      Remove-Item -LiteralPath $entry.FullName -Recurse -Force -ErrorAction SilentlyContinue
    }
  }
}

$HomeDir = if ($HOME) { $HOME } else { [Environment]::GetFolderPath("UserProfile") }
if (-not $HomeDir) {
  Fail-Install "Unable to determine user home directory."
}
$ResolvedHome = Normalize-FullPath $HomeDir $HomeDir

$CustomTarget = -not [string]::IsNullOrWhiteSpace($TargetDir)
$DefaultTarget = Join-Path $ResolvedHome ".gemini\config\plugins\agy-human"
$RawTarget = if ($CustomTarget) { $TargetDir } else { $DefaultTarget }
$ResolvedTarget = Normalize-FullPath $RawTarget $ResolvedHome

$ProtectedPaths = @(
  [System.IO.Path]::GetPathRoot($ResolvedTarget),
  $ResolvedHome,
  (Normalize-FullPath (Join-Path $ResolvedHome ".gemini") $ResolvedHome),
  (Normalize-FullPath (Join-Path $ResolvedHome ".gemini\config") $ResolvedHome),
  (Normalize-FullPath (Join-Path $ResolvedHome ".gemini\config\plugins") $ResolvedHome)
)
foreach ($protected in $ProtectedPaths) {
  if ($ResolvedTarget -ieq $protected) {
    Fail-Install "Refusing to operate on protected path: $ResolvedTarget"
  }
}

if ($Uninstall) {
  if (-not (Test-Path -LiteralPath $ResolvedTarget)) {
    Write-Host "[agy-human] Not installed at $ResolvedTarget (nothing to remove)."
    return
  }

  if (Test-Path -LiteralPath $ResolvedTarget -PathType Leaf) {
    Fail-Install "Refusing to remove existing file at '$ResolvedTarget' (expected a directory)."
  }

  $leafName = Split-Path -Leaf $ResolvedTarget
  $hasManifest = Test-Path -LiteralPath (Join-Path $ResolvedTarget "plugin.json") -PathType Leaf
  if ($CustomTarget -and ($leafName -ine "agy-human") -and (-not $hasManifest)) {
    Fail-Install "Refusing to remove '$ResolvedTarget': directory is not named 'agy-human' and contains no plugin.json."
  }

  Remove-Item -LiteralPath $ResolvedTarget -Recurse -Force
  Write-Host "[agy-human] Uninstalled plugin from: $ResolvedTarget"
  Write-Host "[agy-human] Restart or reload your Antigravity window to apply changes."
  return
}

if (Test-Path -LiteralPath $ResolvedTarget -PathType Leaf) {
  Fail-Install "Refusing to overwrite existing file at '$ResolvedTarget' (expected a directory)."
}

$ScriptDir = if ($ScriptPath) { Split-Path -Parent $ScriptPath } else { "" }
$SourceDir = ""
$TempWorkDir = ""
$StageDir = ""
$BackupDir = ""
$SwapCompleted = $false

try {
  if (Test-PluginSource $ScriptDir) {
    $SourceDir = $ScriptDir
    Write-Host "[agy-human] Installing from local repository: $SourceDir"
  } else {
    $TempWorkDir = Join-Path ([System.IO.Path]::GetTempPath()) ("agy-human-install-" + [guid]::NewGuid().ToString("N"))
    [System.IO.Directory]::CreateDirectory($TempWorkDir) | Out-Null
    $RepoDir = Join-Path $TempWorkDir "repo"
    $Fetched = $false

    if (Get-Command git -ErrorAction SilentlyContinue) {
      Write-Host "[agy-human] Fetching latest release from GitHub via git..."
      $prevEap = $ErrorActionPreference
      try {
        $ErrorActionPreference = "Continue"
        & git clone --depth 1 --quiet $RepoGitUrl $RepoDir 2>&1 | Out-Null
        if ($LASTEXITCODE -eq 0 -and (Test-PluginSource $RepoDir)) {
          $SourceDir = $RepoDir
          $Fetched = $true
        }
      } catch {
        $Fetched = $false
      } finally {
        $ErrorActionPreference = $prevEap
      }
      if (-not $Fetched -and (Test-Path -LiteralPath $RepoDir)) {
        Remove-Item -LiteralPath $RepoDir -Recurse -Force -ErrorAction SilentlyContinue
      }
    }

    if (-not $Fetched) {
      Write-Host "[agy-human] Downloading archive from GitHub..."
      try {
        [Net.ServicePointManager]::SecurityProtocol = [Net.ServicePointManager]::SecurityProtocol -bor [Net.SecurityProtocolType]::Tls12
      } catch {
        # Ignore on runtimes where SecurityProtocol is managed automatically
      }
      $ZipFile = Join-Path $TempWorkDir "agy-human.zip"
      $ExtractDir = Join-Path $TempWorkDir "extract"
      [System.IO.Directory]::CreateDirectory($ExtractDir) | Out-Null
      $WebClient = New-Object System.Net.WebClient
      $WebClient.Headers.Add("User-Agent", "agy-human-installer")
      try {
        $WebClient.DownloadFile($RepoZipUrl, $ZipFile)
      } finally {
        $WebClient.Dispose()
      }
      Add-Type -AssemblyName System.IO.Compression.FileSystem
      [System.IO.Compression.ZipFile]::ExtractToDirectory($ZipFile, $ExtractDir)
      if (Test-PluginSource $ExtractDir) {
        $SourceDir = $ExtractDir
      } else {
        $Extracted = Get-ChildItem -LiteralPath $ExtractDir -Directory | Where-Object { Test-PluginSource $_.FullName } | Select-Object -First 1
        if (-not $Extracted) {
          Fail-Install "Failed to locate valid agy-human files inside downloaded archive."
        }
        $SourceDir = $Extracted.FullName
      }
    }
  }

  if (-not (Test-PluginSource $SourceDir)) {
    Fail-Install "Invalid agy-human source directory: $SourceDir"
  }

  $ResolvedSource = Normalize-FullPath $SourceDir $ResolvedHome
  if ($ResolvedSource -ieq $ResolvedTarget) {
    Write-Host "[agy-human] Plugin is already installed in place at: $ResolvedTarget"
    Write-Host "[agy-human] Restart or reload your Antigravity window if not yet loaded."
    return
  }

  if (Test-PathInside -Parent $ResolvedTarget -Child $ResolvedSource) {
    Fail-Install "Refusing to install into ancestor directory '$ResolvedTarget' of source '$ResolvedSource'."
  }

  if (Test-PathInside -Parent $ResolvedSource -Child $ResolvedTarget) {
    Fail-Install "Refusing to install into subdirectory '$ResolvedTarget' inside source '$ResolvedSource'."
  }

  $ParentDir = Split-Path -Parent $ResolvedTarget
  [System.IO.Directory]::CreateDirectory($ParentDir) | Out-Null

  $StageDir = Join-Path $ParentDir (".agy-human-stage-" + [guid]::NewGuid().ToString("N"))
  [System.IO.Directory]::CreateDirectory($StageDir) | Out-Null

  $Items = Get-ChildItem -LiteralPath $ResolvedSource -Force | Where-Object { $_.Name -ne ".git" }
  foreach ($item in $Items) {
    Copy-Item -LiteralPath $item.FullName -Destination (Join-Path $StageDir $item.Name) -Recurse -Force
  }

  # Defensive strip in case any nested .git metadata existed
  $NestedGit = Join-Path $StageDir ".git"
  if (Test-Path -LiteralPath $NestedGit) {
    Remove-Item -LiteralPath $NestedGit -Recurse -Force
  }

  if (-not (Test-PluginSource $StageDir)) {
    Fail-Install "Staged plugin bundle failed integrity check."
  }

  $UseInPlaceSync = $false
  if (Test-Path -LiteralPath $ResolvedTarget) {
    $BackupDir = Join-Path $ParentDir (".agy-human-backup-" + [guid]::NewGuid().ToString("N"))
    try {
      Move-Item -LiteralPath $ResolvedTarget -Destination $BackupDir
    } catch {
      $ex = $_.Exception
      if ($ex -is [System.Management.Automation.ActionPreferenceStopException] -and $ex.ErrorRecord) {
        $ex = $ex.ErrorRecord.Exception
      }
      $isLockErr = ($ex -is [System.IO.IOException]) -or ($ex -is [System.UnauthorizedAccessException])
      if ($isLockErr -and (Test-Path -LiteralPath $ResolvedTarget -PathType Container) -and (-not (Test-Path -LiteralPath $BackupDir))) {
        Write-Host "[agy-human] Target directory is in use (e.g., watched by Antigravity); falling back to in-place sync..."
        $BackupDir = ""
        $UseInPlaceSync = $true
      } else {
        throw
      }
    }
  }

  if ($UseInPlaceSync) {
    Sync-DirectoryInPlace -SourceDir $StageDir -TargetDir $ResolvedTarget
    if (-not (Test-PluginSource $ResolvedTarget)) {
      Fail-Install "In-place synced plugin bundle failed integrity check."
    }
    $SwapCompleted = $true
  } else {
    try {
      Move-Item -LiteralPath $StageDir -Destination $ResolvedTarget
      $SwapCompleted = $true
    } catch {
      if ($BackupDir -and (Test-Path -LiteralPath $BackupDir) -and (-not (Test-Path -LiteralPath $ResolvedTarget))) {
        Move-Item -LiteralPath $BackupDir -Destination $ResolvedTarget -ErrorAction SilentlyContinue
      }
      throw
    }

    if ($BackupDir -and (Test-Path -LiteralPath $BackupDir)) {
      Remove-Item -LiteralPath $BackupDir -Recurse -Force -ErrorAction SilentlyContinue
    }
  }

  Write-Host "[agy-human] Installed successfully to: $ResolvedTarget"
  Write-Host "[agy-human] Included: rules/AGENTS.md (always-on), skills/wait-what/SKILL.md, and skills/pushback/SKILL.md (on-demand)."
  Write-Host "[agy-human] config.json was not modified. Restart or reload your Antigravity window to activate."
} finally {
  if ($TempWorkDir -and (Test-Path -LiteralPath $TempWorkDir)) {
    Remove-Item -LiteralPath $TempWorkDir -Recurse -Force -ErrorAction SilentlyContinue
  }
  if ($StageDir -and (Test-Path -LiteralPath $StageDir)) {
    Remove-Item -LiteralPath $StageDir -Recurse -Force -ErrorAction SilentlyContinue
  }
  if ($SwapCompleted -and $BackupDir -and (Test-Path -LiteralPath $BackupDir)) {
    Remove-Item -LiteralPath $BackupDir -Recurse -Force -ErrorAction SilentlyContinue
  }
}
