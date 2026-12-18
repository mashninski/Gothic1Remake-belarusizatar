<#
  Gothic 1 Remake — беларуская мова тэксту: усталёўшчык / Belarusian text translation installer.

  powershell -NoProfile -ExecutionPolicy Bypass -File patch.ps1 -Action Install|Reapply|Remove|Check
             [-GamePath "<папка гульні>"] [-TrashDir "<папка>"] [-Quiet]

  Што дадаецца ў папку гульні / What is added to the game folder:
    G1R\Mods\BelarusianTranslation\   — мод афіцыйнага фармату (GothicMod.json, Config\Game.ini, тэксты YAML)
  Файлы гульні не мяняюцца. Выдаленьне прыбірае толькі свае файлы і кэш мода
  G1R\Story\Cache\AlkimiaLocalization_<hash>.lcache (у Кошык). Захаваньні і налады гульца не чапаюцца.
  Журнал, сьпіс файлаў і копія пакета — у %LOCALAPPDATA%\G1R-Belarusian.
#>
param(
    [ValidateSet('Install','Reapply','Remove','Check')][string]$Action = 'Install',
    [string]$GamePath = '',
    [string]$TrashDir = '',
    [switch]$Quiet
)
$ErrorActionPreference = 'Stop'
$AppId = '1297900'
$GameDirName = 'Gothic 1 Remake'
$ModName = 'BelarusianTranslation'
$TestedBuild = '26394867'
$Version = '1.0'
$Kit = $PSScriptRoot
$Home2 = Join-Path $env:LOCALAPPDATA 'G1R-Belarusian'
$KitDst = Join-Path $Home2 'kit'
$Utf8 = New-Object System.Text.UTF8Encoding($false)

function Say([string]$be, [string]$en) { if (-not $Quiet) { Write-Host $be; if ($en) { Write-Host ('  ' + $en) -ForegroundColor DarkGray } } }
function Log([string]$m) {
    New-Item -ItemType Directory -Force -Path $Home2 | Out-Null
    Add-Content -LiteralPath (Join-Path $Home2 'log.txt') -Encoding UTF8 -Value ("{0:yyyy-MM-dd HH:mm:ss}  {1}  v{2}  {3}" -f (Get-Date), $Action, $Version, $m)
}
function Full([string]$p) { return [IO.Path]::GetFullPath($p).TrimEnd('\') }
function IsGame([string]$p) {
    return $p -and (Test-Path -LiteralPath (Join-Path $p 'G1R-Win64-Shipping.exe')) -and (Test-Path -LiteralPath (Join-Path $p 'G1R\Story'))
}

function SteamLibs {
    $libs = @()
    foreach ($key in 'HKCU:\Software\Valve\Steam','HKLM:\SOFTWARE\WOW6432Node\Valve\Steam','HKLM:\SOFTWARE\Valve\Steam') {
        try { $v = Get-ItemProperty -Path $key -ErrorAction Stop; foreach ($n in 'SteamPath','InstallPath') { if ($v.$n) { $libs += ($v.$n -replace '/','\') } } } catch {}
    }
    foreach ($s in @($libs)) {
        $vdf = Join-Path $s 'steamapps\libraryfolders.vdf'
        if (Test-Path -LiteralPath $vdf) {
            foreach ($m in [regex]::Matches((Get-Content -LiteralPath $vdf -Raw -Encoding UTF8), '"path"\s+"([^"]+)"')) { $libs += ($m.Groups[1].Value -replace '\\\\','\') }
        }
    }
    return ($libs | Select-Object -Unique)
}
function FindGame {
    # 1) пакет распакаваны ўнутры папкі гульні
    $d = $Kit
    while ($d) { if (IsGame $d) { return $d }; $p = Split-Path -Parent $d; if (-not $p -or $p -eq $d) { break }; $d = $p }
    # 2) апошняя вядомая ўсталёўка
    $saved = Join-Path $Home2 'game-path.txt'
    if (Test-Path -LiteralPath $saved) { $g = (Get-Content -LiteralPath $saved -Raw -Encoding UTF8).Trim(); if (IsGame $g) { return $g } }
    # 3) бібліятэкі Steam (libraryfolders.vdf + appmanifest_1297900.acf)
    foreach ($l in (SteamLibs)) {
        $acf = Join-Path $l "steamapps\appmanifest_$AppId.acf"
        $dir = $GameDirName
        if (Test-Path -LiteralPath $acf) { $m = [regex]::Match((Get-Content -LiteralPath $acf -Raw -Encoding UTF8), '"installdir"\s+"([^"]+)"'); if ($m.Success) { $dir = $m.Groups[1].Value } }
        $c = Join-Path $l "steamapps\common\$dir"
        if (IsGame $c) { return $c }
    }
    # 4) тыповыя месцы на ўсіх дысках
    foreach ($drv in (Get-PSDrive -PSProvider FileSystem | ForEach-Object { $_.Root })) {
        foreach ($sub in 'SteamLibrary\steamapps\common','Steam\steamapps\common','Program Files (x86)\Steam\steamapps\common','Program Files\Steam\steamapps\common','Games\Steam\steamapps\common','Games') {
            $c = Join-Path $drv (Join-Path $sub $GameDirName)
            if (IsGame $c) { return $c }
        }
    }
    return $null
}
function AskFolder {
    if ($Quiet) { return $null }
    try {
        Add-Type -AssemblyName System.Windows.Forms
        $dlg = New-Object System.Windows.Forms.FolderBrowserDialog
        $dlg.Description = 'Пакажыце папку гульні Gothic 1 Remake (дзе ляжыць G1R-Win64-Shipping.exe) / Select the Gothic 1 Remake folder'
        if ($dlg.ShowDialog() -eq 'OK') { return $dlg.SelectedPath }
    } catch {}
    return (Read-Host 'Папка гульні / Game folder')
}
function GameBuild([string]$game) {
    foreach ($l in @(SteamLibs) + @((Split-Path -Parent (Split-Path -Parent $game)))) {
        if (-not $l) { continue }
        foreach ($acf in @((Join-Path $l "steamapps\appmanifest_$AppId.acf"), (Join-Path $l "appmanifest_$AppId.acf"))) {
            if (Test-Path -LiteralPath $acf) {
                $m = [regex]::Match((Get-Content -LiteralPath $acf -Raw -Encoding UTF8), '"buildid"\s+"(\d+)"')
                if ($m.Success) { return $m.Groups[1].Value }
            }
        }
    }
    return ''
}

if (-not $GamePath) { $GamePath = FindGame }
if (-not $GamePath -or -not (IsGame $GamePath.Trim('"'))) {
    if ($Action -ne 'Check') { Say 'Не знайшоў гульню аўтаматычна.' 'Game folder not found automatically.'; $GamePath = AskFolder }
}
if (-not $GamePath -or -not (IsGame $GamePath.Trim('"'))) {
    Say 'Папка гульні не знойдзена. Нічога не зьменена.' 'Game folder not found. Nothing was changed.'; Log 'game not found'; exit 2
}
$Game = Full $GamePath.Trim('"')
New-Item -ItemType Directory -Force -Path $Home2 | Out-Null
[IO.File]::WriteAllText((Join-Path $Home2 'game-path.txt'), $Game, $Utf8)

$ModsDir = Join-Path $Game 'G1R\Mods'
$Dst = Join-Path $ModsDir $ModName
$CacheDir = Join-Path $Game 'G1R\Story\Cache'
$Manifest = Join-Path $Home2 'manifest.txt'
$StateModsDir = Join-Path $Home2 'created-mods-dir.txt'

function GameRunning { return [bool](Get-Process -Name 'G1R-Win64-Shipping' -ErrorAction SilentlyContinue) }
function SameFile([string]$a, [string]$b) {
    if (-not (Test-Path -LiteralPath $a) -or -not (Test-Path -LiteralPath $b)) { return $false }
    return (Get-FileHash -LiteralPath $a -Algorithm SHA256).Hash -eq (Get-FileHash -LiteralPath $b -Algorithm SHA256).Hash
}
function Discard([string]$p) {
    # прыбраць у Кошык (або ў -TrashDir), не выдаляць беззваротна
    if (-not (Test-Path -LiteralPath $p)) { return }
    if ($TrashDir) {
        $t = Join-Path $TrashDir ((Get-Date -Format 'yyyyMMdd_HHmmss_fff') + '_' + (Split-Path -Leaf $p))
        New-Item -ItemType Directory -Force -Path $TrashDir | Out-Null
        Move-Item -LiteralPath $p -Destination $t
        return
    }
    try {
        Add-Type -AssemblyName Microsoft.VisualBasic
        if (Test-Path -LiteralPath $p -PathType Container) {
            [Microsoft.VisualBasic.FileIO.FileSystem]::DeleteDirectory($p, 'OnlyErrorDialogs', 'SendToRecycleBin')
        } else {
            [Microsoft.VisualBasic.FileIO.FileSystem]::DeleteFile($p, 'OnlyErrorDialogs', 'SendToRecycleBin')
        }
    } catch {
        $t = Join-Path $Home2 ('removed\' + (Get-Date -Format 'yyyyMMdd_HHmmss_fff') + '_' + (Split-Path -Leaf $p))
        New-Item -ItemType Directory -Force -Path (Split-Path -Parent $t) | Out-Null
        Move-Item -LiteralPath $p -Destination $t
    }
}
function OurCaches {
    # кэш, які гульня сабрала з нашых YAML: AlkimiaLocalization_<hash>.lcache зь мовай Belarusian (базавы 00000000 — гульні, не чапаем)
    $r = @()
    if (-not (Test-Path -LiteralPath $CacheDir)) { return $r }
    foreach ($f in Get-ChildItem -LiteralPath $CacheDir -Filter 'AlkimiaLocalization_*.lcache' -File) {
        if ($f.Name -ieq 'AlkimiaLocalization_00000000.lcache') { continue }
        $txt = [Text.Encoding]::ASCII.GetString([IO.File]::ReadAllBytes($f.FullName))
        if ($txt.IndexOf('Belarusian', [StringComparison]::OrdinalIgnoreCase) -ge 0) { $r += $f.FullName }
    }
    return $r
}
function ModSource {
    $s = Join-Path $Kit $ModName
    if (-not (Test-Path -LiteralPath (Join-Path $s 'GothicMod.json')) -or -not (Test-Path -LiteralPath (Join-Path $s 'Config\Game.ini'))) {
        throw "Пакет пашкоджаны: няма $ModName\GothicMod.json / Package is damaged"
    }
    return $s
}
function RelFiles([string]$root) {
    $root = Full $root
    return @(Get-ChildItem -LiteralPath $root -Recurse -File | ForEach-Object { $_.FullName.Substring($root.Length + 1) } | Sort-Object)
}
function CopyMod {
    # вяртае колькасьць новых або зьмененых файлаў
    $src = ModSource
    $n = 0
    if (-not (Test-Path -LiteralPath $ModsDir)) {
        New-Item -ItemType Directory -Force -Path $ModsDir | Out-Null
        [IO.File]::WriteAllText($StateModsDir, $ModsDir, $Utf8)
    }
    $files = RelFiles $src
    foreach ($r in $files) {
        $d = Join-Path $Dst $r
        if (-not (SameFile (Join-Path $src $r) $d)) {
            New-Item -ItemType Directory -Force -Path (Split-Path -Parent $d) | Out-Null
            Copy-Item -LiteralPath (Join-Path $src $r) -Destination $d -Force
            $n++
        }
    }
    $list = @($files)
    # файлы старой версіі, якіх няма ў новай
    if (Test-Path -LiteralPath $Manifest) {
        foreach ($r in (Get-Content -LiteralPath $Manifest -Encoding UTF8)) {
            if ($r -and ($list -notcontains $r)) { $p = Join-Path $Dst $r; if (Test-Path -LiteralPath $p) { Discard $p; $n++ } }
        }
    }
    [IO.File]::WriteAllLines($Manifest, [string[]]$list, $Utf8)
    return $n
}
function SaveKit {
    # копія пакета для Reapply / Uninstall пасьля выдаленьня архіва
    if ((Full $Kit) -ieq (Full $KitDst)) { return }
    if (Test-Path -LiteralPath $KitDst) { Remove-Item -LiteralPath $KitDst -Recurse -Force }
    New-Item -ItemType Directory -Force -Path $KitDst | Out-Null
    Copy-Item -LiteralPath (Join-Path $Kit $ModName) -Destination $KitDst -Recurse
    foreach ($f in 'patch.ps1','Install.bat','Reapply.bat','Uninstall.bat','Check.bat','README_BE.txt','README_EN.txt','LICENSE.txt') {
        $p = Join-Path $Kit $f; if (Test-Path -LiteralPath $p) { Copy-Item -LiteralPath $p -Destination $KitDst }
    }
}
function RemoveEmptyDirs([string]$root) {
    if (-not (Test-Path -LiteralPath $root)) { return }
    Get-ChildItem -LiteralPath $root -Recurse -Directory | Sort-Object { $_.FullName.Length } -Descending | ForEach-Object {
        if (-not (Get-ChildItem -LiteralPath $_.FullName -Force)) { Remove-Item -LiteralPath $_.FullName -Force }
    }
    if (-not (Get-ChildItem -LiteralPath $root -Force)) { Remove-Item -LiteralPath $root -Force }
}

switch ($Action) {
'Check' {
    $b = GameBuild $Game
    Say "Гульня: $Game" "Game: $Game"
    if ($b) {
        if ($b -eq $TestedBuild) { Say "Вэрсія гульні (buildid) $b — пераклад правераны на ёй." "Game build $b — the translation was tested on it." }
        else { Say "Вэрсія гульні (buildid) $b, пераклад правераны на $TestedBuild. Новыя радкі абнаўленьня будуць па-ангельску." "Game build $b, translation tested on $TestedBuild. New lines from the update will show in English." }
    }
    $ok = (Test-Path -LiteralPath (Join-Path $Dst 'GothicMod.json')) -and (Test-Path -LiteralPath (Join-Path $Dst 'Config\Game.ini'))
    if ($ok -and (Test-Path -LiteralPath $Manifest)) {
        $miss = @(Get-Content -LiteralPath $Manifest -Encoding UTF8 | Where-Object { $_ -and -not (Test-Path -LiteralPath (Join-Path $Dst $_)) })
        if ($miss.Count -gt 0) { Say "Бракуе файлаў перакладу: $($miss.Count). Запусьціце Reapply.bat." "Missing translation files: $($miss.Count). Run Reapply.bat."; exit 1 }
    }
    if ($ok) { Say 'Пераклад УСТАЛЯВАНЫ. Мова тэксту «Беларуская» выбіраецца ў Наладах → Гульня.' 'Translation is INSTALLED. Choose text language "Беларуская" in Settings -> Game.'; exit 0 }
    Say 'Пераклад не ўсталяваны.' 'Translation is not installed.'; exit 1
}
'Remove' {
    if (GameRunning) { Say 'Спачатку закрыйце гульню.' 'Close the game first.'; exit 3 }
    $removed = 0
    if (Test-Path -LiteralPath $Dst) {
        $mine = @()
        if (Test-Path -LiteralPath $Manifest) { $mine = @(Get-Content -LiteralPath $Manifest -Encoding UTF8 | Where-Object { $_ }) }
        else { $mine = RelFiles (ModSource) }
        $all = RelFiles $Dst
        $foreign = @($all | Where-Object { $mine -notcontains $_ })
        if ($foreign.Count -eq 0) { Discard $Dst; $removed = $all.Count }
        else {
            foreach ($r in $mine) { $p = Join-Path $Dst $r; if (Test-Path -LiteralPath $p) { Discard $p; $removed++ } }
            RemoveEmptyDirs $Dst
        }
    }
    $caches = @(OurCaches)
    foreach ($c in $caches) { Discard $c }
    if ((Test-Path -LiteralPath $StateModsDir) -and (Test-Path -LiteralPath $ModsDir) -and -not (Get-ChildItem -LiteralPath $ModsDir -Force)) {
        Remove-Item -LiteralPath $ModsDir -Force
    }
    foreach ($f in $Manifest, $StateModsDir) { if (Test-Path -LiteralPath $f) { Remove-Item -LiteralPath $f -Force } }
    $kitNote = $false
    if (Test-Path -LiteralPath $KitDst) {
        if ((Full $Kit) -ieq (Full $KitDst)) { $kitNote = $true } else { Remove-Item -LiteralPath $KitDst -Recurse -Force }
    }
    Log "removed from $Game (files: $removed, caches: $($caches.Count))"
    Say 'Пераклад выдалены. Файлы мода і кэш перакладу прыбраныя ў Кошык; захаваньні і налады не крануты.' 'Translation removed (files moved to the Recycle Bin); saves and settings untouched.'
    if ($kitNote) { Say "Папку $KitDst можна выдаліць уручную." "You may delete $KitDst manually." }
    elseif (-not (Test-Path -LiteralPath (Join-Path $Home2 'removed'))) {
        # нічога нашага не застаецца: журнал і шлях да гульні — таксама
        Remove-Item -LiteralPath $Home2 -Recurse -Force -ErrorAction SilentlyContinue
    }
    exit 0
}
default {  # Install / Reapply
    if (GameRunning) { Say 'Спачатку закрыйце гульню.' 'Close the game first.'; exit 3 }
    $n = CopyMod
    $caches = @()
    if ($n -gt 0) { $caches = @(OurCaches); foreach ($c in $caches) { Discard $c } }   # гульня перабудуе кэш з новых YAML
    if ($Action -eq 'Install') {
        SaveKit
        Log "installed to $Game (changed: $n, old caches: $($caches.Count))"
        Say ''
        Say "Гатова! Беларуская мова тэксту ўсталяваная (v$Version)." "Done! Belarusian text language is installed (v$Version)."
        Say "  $Dst"
        Say 'Запусьціце гульню і выберыце: Налады → Гульня → Мова тэксту → «Беларуская».' 'Start the game: Settings -> Game -> Text language -> "Беларуская".'
        Say 'Мова агучкі выбіраецца асобна (беларускай агучкі няма).' 'Voice-over language is chosen separately (there is no Belarusian voice-over).'
        $b = GameBuild $Game
        if ($b -and $b -ne $TestedBuild) { Say "Увага: вэрсія гульні $b, пераклад правераны на $TestedBuild." "Note: game build $b, translation tested on $TestedBuild." }
    } else {
        if ($n -gt 0) { Log "reapplied (changed: $n, old caches: $($caches.Count))"; Say "Пераклад адноўлены (файлаў: $n)." "Translation restored ($n files)." }
        else { Say 'Пераклад на месцы, усе файлы цэлыя.' 'Translation is in place, all files intact.' }
    }
    exit 0
}
}
