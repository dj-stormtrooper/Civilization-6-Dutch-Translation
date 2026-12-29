# Installs or removes the Dutch text for Civilization VI (Windows, Steam).
#
# What it does: copies the files listed in files.sha256 to the "Text" folder in
#   Documents\My Games\Sid Meier's Civilization VI
# and, when removing, deletes only those files again.
# What it never does: touch saves, mods or the game's own files, use the
# internet, change Windows settings, or ask for administrator rights.
param(
    [ValidateSet('Install', 'Uninstall')] [string] $Action = 'Install',
    [string] $GameFolder = ''   # only needed if the folder is not found by itself
)
Set-StrictMode -Version 2.0
$ErrorActionPreference = 'Stop'

function Stop-Setup([string] $Message) {
    Write-Host ''
    Write-Host "STOPPED: $Message" -ForegroundColor Yellow
    exit 1
}

function Read-FileList([string] $Path) {
    $list = @{}
    foreach ($line in [IO.File]::ReadAllLines($Path)) {
        if ($line.Trim() -eq '') { continue }
        # Accept only our own two kinds of file name, so a list can never point elsewhere.
        if ($line -notmatch '^([0-9a-f]{64})  (LocalizationDatabase_Data\.sql|nl_NL/[A-Za-z0-9_]+\.xml)$') {
            Stop-Setup "The file list '$Path' is damaged. Nothing was changed. Unzip the package again."
        }
        $list[$Matches[2]] = $Matches[1]
    }
    if ($list.Count -eq 0) { Stop-Setup "The file list '$Path' is empty. Nothing was changed." }
    return $list
}

function Get-Sha([string] $Path) {
    return (Get-FileHash -LiteralPath $Path -Algorithm SHA256).Hash.ToLowerInvariant()
}

function Test-Link([string] $Path) {
    # A junction or symbolic link could lead to another folder. OneDrive folders are not links.
    $item = Get-Item -LiteralPath $Path -Force
    $type = $item.PSObject.Properties['LinkType']
    return ($null -ne $type -and $type.Value -in @('Junction', 'SymbolicLink'))
}

try {
    # 1. The game must be closed.
    $running = @(Get-Process | Where-Object { $_.ProcessName -like 'CivilizationVI*' })
    if ($running.Count -gt 0) { Stop-Setup 'Civilization VI is running. Close the game and try again.' }

    # 2. Find the game's user folder. Windows knows where Documents is, also with OneDrive.
    if ($GameFolder -eq '') {
        $docs = [Environment]::GetFolderPath('MyDocuments')
        $GameFolder = Join-Path (Join-Path $docs 'My Games') "Sid Meier's Civilization VI"
    }
    if (-not (Test-Path -LiteralPath $GameFolder -PathType Container)) {
        Stop-Setup "This folder was not found: $GameFolder`nStart the game once, close it and try again."
    }
    $text = Join-Path $GameFolder 'Text'
    $lang = Join-Path $text 'nl_NL'
    $record = Join-Path $text 'civ6-dutch-installed.txt'
    foreach ($dir in @($text, $lang)) {
        if ((Test-Path -LiteralPath $dir) -and (Test-Link $dir)) {
            Stop-Setup "'$dir' is a link to another folder. Nothing was changed."
        }
    }

    Write-Host "Folder: $text"
    $old = @{}
    if (Test-Path -LiteralPath $record) { $old = Read-FileList $record }

    if ($Action -eq 'Uninstall') {
        if ($old.Count -eq 0) { Stop-Setup 'No Dutch text from this installer was found. Nothing was changed.' }
        $removed = 0
        foreach ($name in $old.Keys) {
            $file = Join-Path $text $name
            if (Test-Path -LiteralPath $file -PathType Leaf) { Remove-Item -LiteralPath $file -Force; $removed++ }
        }
        Remove-Item -LiteralPath $record -Force
        foreach ($dir in @($lang, $text)) {
            if ((Test-Path -LiteralPath $dir) -and @(Get-ChildItem -LiteralPath $dir -Force).Count -eq 0) {
                Remove-Item -LiteralPath $dir -Force
            }
        }
        Write-Host ''
        Write-Host "DONE: $removed files removed. Your saves and mods were not touched." -ForegroundColor Green
        exit 0
    }

    # 3. Check that this package is complete and unchanged before copying anything.
    $package = Split-Path -Parent $PSScriptRoot
    $source = Join-Path $package 'Text'
    $listFile = Join-Path $PSScriptRoot 'files.sha256'
    if (-not (Test-Path -LiteralPath $listFile)) { Stop-Setup 'Package files are missing. Unzip the whole zip first, then run Install again.' }
    $new = Read-FileList $listFile
    foreach ($name in $new.Keys) {
        $file = Join-Path $source $name
        if (-not (Test-Path -LiteralPath $file -PathType Leaf)) { Stop-Setup "Missing in the package: $name. Unzip the whole zip first, then run Install again." }
        if ((Get-Sha $file) -ne $new[$name]) { Stop-Setup "Changed or damaged in the package: $name. Nothing was changed." }
    }

    # 4. Never overwrite or mix with text that this installer did not put there.
    # Files from the first test zip (copied by hand) are recognised by their checksum.
    $earlier = Join-Path $PSScriptRoot 'earlier-version.sha256'
    if (Test-Path -LiteralPath $earlier) {
        $known = Read-FileList $earlier
        foreach ($name in $known.Keys) {
            $file = Join-Path $text $name
            if (-not $old.ContainsKey($name) -and (Test-Path -LiteralPath $file -PathType Leaf) -and (Get-Sha $file) -eq $known[$name]) { $old[$name] = $known[$name] }
        }
    }
    if (Test-Path -LiteralPath $text) {
        $foreign = @(Get-ChildItem -LiteralPath $text -Force -Recurse | Where-Object { -not $_.PSIsContainer } | Where-Object {
            $rel = $_.FullName.Substring((Get-Item -LiteralPath $text -Force).FullName.Length + 1).Replace('\', '/')
            if ($_.FullName -eq (Join-Path (Get-Item -LiteralPath $text -Force).FullName 'civ6-dutch-installed.txt') -or $old.ContainsKey($rel)) { return $false }
            # An identical file (from a manual copy) is fine.
            return -not ($new.ContainsKey($rel) -and (Get-Sha $_.FullName) -eq $new[$rel])
        })
        if ($foreign.Count -gt 0) {
            Stop-Setup ("The Text folder already has $($foreign.Count) file(s) that this installer did not put there, such as`n  " +
                $foreign[0].FullName + "`nNothing was changed. Move the Text folder somewhere else (for example to your desktop) and try again.")
        }
    }

    # 5. Copy. The record is written first, so Uninstall also works after an interrupted copy.
    if (-not (Test-Path -LiteralPath $lang)) { New-Item -ItemType Directory -Path $lang -Force | Out-Null }
    $all = @{}
    foreach ($name in $old.Keys) { $all[$name] = $old[$name] }
    foreach ($name in $new.Keys) { $all[$name] = $new[$name] }
    [IO.File]::WriteAllLines($record, [string[]] @($all.Keys | Sort-Object | ForEach-Object { $all[$_] + '  ' + $_ }))
    foreach ($name in $old.Keys) {
        $file = Join-Path $text $name
        if (-not $new.ContainsKey($name) -and (Test-Path -LiteralPath $file)) { Remove-Item -LiteralPath $file -Force }
    }
    foreach ($name in $new.Keys) { Copy-Item -LiteralPath (Join-Path $source $name) -Destination (Join-Path $text $name) -Force }

    # 6. Check the result.
    foreach ($name in $new.Keys) {
        if ((Get-Sha (Join-Path $text $name)) -ne $new[$name]) { Stop-Setup "The copy of $name is not correct. Run Install again, or run Uninstall." }
    }
    [IO.File]::WriteAllLines($record, [string[]] @($new.Keys | Sort-Object | ForEach-Object { $new[$_] + '  ' + $_ }))
    Write-Host ''
    Write-Host "DONE: $($new.Count) files installed and checked. Your saves and mods were not touched." -ForegroundColor Green
    Write-Host 'Now start the game, choose Nederlands as the display language in Options,'
    Write-Host 'quit completely, and start the game again.'
    exit 0
}
catch {
    Write-Host ''
    Write-Host "ERROR: $($_.Exception.Message)" -ForegroundColor Red
    Write-Host 'Run this again, or send this message to Claude.'
    exit 1
}
