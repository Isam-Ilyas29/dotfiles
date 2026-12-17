# bootstrap.ps1: set up a fresh Windows 11 laptop with these dotfiles. Safe to run again.
# New laptop, from an Administrator PowerShell:
#   irm https://raw.githubusercontent.com/Isam-Ilyas29/dotfiles/main/bootstrap.ps1 | iex
# Already cloned:
#   powershell -ExecutionPolicy Bypass -File $HOME\dotfiles\bootstrap.ps1
# Windows apps, font, config links, komorebi, the admin "hotkeys" task and the Alt+Space launcher,
# then WSL + Ubuntu, then bootstrap.sh inside it for the Linux half.
$ErrorActionPreference = 'Stop'
$RepoUrl = 'https://github.com/Isam-Ilyas29/dotfiles.git'
$Dot     = "$HOME\dotfiles"
$Distro  = 'Ubuntu-24.04'
$Apps    = [ordered]@{               # winget id = pinned version
    'Git.Git'               = '2.47.1.2'
    'Alacritty.Alacritty'   = '0.17.0'
    'LGUG2Z.komorebi'       = '0.1.41'
    'AutoHotkey.AutoHotkey' = '2.0.34'
    'Microsoft.PowerToys'   = '0.102.3290.0'
}

function Step($m) { Write-Host "`n==> $m" -ForegroundColor Cyan }
function Ok($m)   { Write-Host "    ok $m" -ForegroundColor Green }
function Warn($m) { Write-Host "    !  $m" -ForegroundColor Yellow }
function Refresh-Path {
    $env:Path = [Environment]::GetEnvironmentVariable('Path', 'Machine') + ';' + [Environment]::GetEnvironmentVariable('Path', 'User')
}
function Install-App($id, $ver) {
    winget list --id $id --exact --accept-source-agreements | Out-Null
    if ($LASTEXITCODE -eq 0) { Ok "$id"; return }
    winget install --id $id --exact --version $ver --source winget --silent --accept-package-agreements --accept-source-agreements
    if ($LASTEXITCODE -ne 0) {
        Warn "$id $ver isn't on winget any more, installing the latest instead"
        winget install --id $id --exact --source winget --silent --accept-package-agreements --accept-source-agreements
    }
}

$admin = ([Security.Principal.WindowsPrincipal][Security.Principal.WindowsIdentity]::GetCurrent()).IsInRole(
    [Security.Principal.WindowsBuiltInRole]::Administrator)
if (-not $admin) { throw 'Run this from an Administrator PowerShell (right-click > Run as administrator).' }

# Started with irm | iex: there's no local copy yet, so get git, clone, and run the cloned script.
if (-not $PSCommandPath) {
    Step 'Getting the repo'
    Install-App 'Git.Git' $Apps['Git.Git']; Refresh-Path
    if (Test-Path "$Dot\.git") { git -C $Dot pull --ff-only } else { git clone $RepoUrl $Dot }
    powershell -NoProfile -ExecutionPolicy Bypass -File "$Dot\bootstrap.ps1"
    return
}

$Backup = "$HOME\.dotfiles-backup\$(Get-Date -Format yyyyMMdd-HHmmss)"
function Link($src, $dst) {   # symlink $dst -> $src, backing up whatever was at $dst
    $item = Get-Item $dst -Force -ErrorAction SilentlyContinue
    if ($item -and $item.LinkType -eq 'SymbolicLink' -and @($item.Target)[0] -eq $src) { Ok $dst; return }
    New-Item -ItemType Directory -Force (Split-Path $dst) | Out-Null
    if ($item) {
        $bak = Join-Path $Backup $dst.Substring($HOME.Length + 1)
        New-Item -ItemType Directory -Force (Split-Path $bak) | Out-Null
        Move-Item $dst $bak -Force
        Warn "backed up $dst"
    }
    New-Item -ItemType SymbolicLink -Path $dst -Target $src | Out-Null
    Ok "$dst -> repo"
}
function Edit-Json($path, [scriptblock]$change) {   # load a JSON settings file (or {}), change it, save it
    $j = if (Test-Path $path) { Get-Content $path -Raw | ConvertFrom-Json } else { [pscustomobject]@{} }
    & $change $j
    New-Item -ItemType Directory -Force (Split-Path $path) | Out-Null
    [IO.File]::WriteAllText($path, ($j | ConvertTo-Json -Depth 32), (New-Object Text.UTF8Encoding $false))   # no BOM
}
function Set-Prop($obj, $name, $value) { $obj | Add-Member -NotePropertyName $name -NotePropertyValue $value -Force }

Step '1/7 Apps (winget, pinned versions)'
foreach ($id in $Apps.Keys) { Install-App $id $Apps[$id] }
Refresh-Path

Step '2/7 Font: PxPlus IBM VGA 8x16'
$font = 'PxPlus_IBM_VGA_8x16.ttf'
if (Test-Path "$env:WINDIR\Fonts\$font") { Ok $font } else {
    Copy-Item "$Dot\windows\fonts\$font" "$env:WINDIR\Fonts\"
    New-ItemProperty 'HKLM:\SOFTWARE\Microsoft\Windows NT\CurrentVersion\Fonts' -Name 'PxPlus IBM VGA 8x16 (TrueType)' `
        -Value $font -PropertyType String -Force | Out-Null
    Ok "$font installed"
}

Step "3/7 Config links (old files go to $Backup)"
Get-ChildItem "$Dot\windows" -Recurse -File -Force | Where-Object { $_.DirectoryName -ne "$Dot\windows\fonts" } | ForEach-Object {
    Link $_.FullName (Join-Path $HOME $_.FullName.Substring("$Dot\windows\".Length))
}

Step '4/7 komorebi: config folder, long paths, app rules, autostart'
$komoHome = "$HOME\.config\komorebi"
[Environment]::SetEnvironmentVariable('KOMOREBI_CONFIG_HOME', $komoHome, 'User')
$env:KOMOREBI_CONFIG_HOME = $komoHome
Set-ItemProperty 'HKLM:\SYSTEM\CurrentControlSet\Control\FileSystem' -Name 'LongPathsEnabled' -Value 1
$komorebic = "$env:ProgramFiles\komorebi\bin\komorebic.exe"
& $komorebic fetch-app-specific-configuration | Out-Null   # downloads applications.json (not kept in the repo)
& $komorebic enable-autostart | Out-Null
Ok 'komorebi'

Step "5/7 'hotkeys' task: runs hotkeys.ahk as admin at sign-in (frees Win+L)"
$ahk = @("$env:ProgramFiles\AutoHotkey\v2\AutoHotkey64.exe",
         "$env:LOCALAPPDATA\Programs\AutoHotkey\v2\AutoHotkey64.exe") | Where-Object { Test-Path $_ } | Select-Object -First 1
if (-not $ahk) { throw 'AutoHotkey v2 not found. Run this again once its install finishes.' }
$action    = New-ScheduledTaskAction -Execute $ahk -Argument "`"$HOME\.config\ahk\hotkeys.ahk`""
$trigger   = New-ScheduledTaskTrigger -AtLogOn -User $env:USERNAME
$principal = New-ScheduledTaskPrincipal -UserId $env:USERNAME -LogonType Interactive -RunLevel Highest
$settings  = New-ScheduledTaskSettingsSet -AllowStartIfOnBatteries -DontStopIfGoingOnBatteries -ExecutionTimeLimit ([TimeSpan]::Zero)
Register-ScheduledTask -TaskName 'hotkeys' -Action $action -Trigger $trigger -Principal $principal -Settings $settings -Force | Out-Null
Remove-Item "$([Environment]::GetFolderPath('Startup'))\hotkeys*.lnk" -ErrorAction SilentlyContinue   # an old non-admin copy
Ok 'hotkeys task'

Step '6/7 Alt+Space launcher: PowerToys Command Palette with the low-level keyboard hook'
$ptExe       = @("$env:LOCALAPPDATA\PowerToys\PowerToys.exe", "$env:ProgramFiles\PowerToys\PowerToys.exe") |
                   Where-Object { Test-Path $_ } | Select-Object -First 1
$ptSettings  = "$env:LOCALAPPDATA\Microsoft\PowerToys\settings.json"
$cmdSettings = "$env:LOCALAPPDATA\Packages\Microsoft.CommandPalette_8wekyb3d8bbwe\LocalState\settings.json"
$isSet = $false
try { $isSet = (Get-Content $ptSettings -Raw | ConvertFrom-Json).enabled.CmdPal -and
               (Get-Content $cmdSettings -Raw | ConvertFrom-Json).UseLowLevelGlobalHotkey } catch {}
if ($isSet) { Ok 'Alt+Space' } else { try {
    if (-not ((Test-Path $ptSettings) -and (Test-Path $cmdSettings))) {   # PowerToys' first run creates both files
        Start-Process $ptExe
        for ($i = 0; $i -lt 60 -and -not ((Test-Path $ptSettings) -and (Test-Path $cmdSettings)); $i++) { Start-Sleep 1 }
    }
    # PowerToys rewrites its settings when it exits, so close it before editing them
    Get-Process PowerToys*, Microsoft.CmdPal* -ErrorAction SilentlyContinue | Stop-Process -Force; Start-Sleep 2
    Edit-Json $ptSettings {
        param($j)
        if (-not $j.enabled) { Set-Prop $j 'enabled' ([pscustomobject]@{}) }
        Set-Prop $j.enabled 'CmdPal' $true
        Set-Prop $j.enabled 'PowerToys Run' $false   # it also wants Alt+Space
    }
    Edit-Json $cmdSettings {
        param($j)
        Set-Prop $j 'Hotkey' ([pscustomobject]@{ win = $false; ctrl = $false; alt = $true; shift = $false; code = 32; key = '' })
        Set-Prop $j 'UseLowLevelGlobalHotkey' $true
    }
    Start-Process $ptExe
    Ok 'Alt+Space'
} catch {
    Warn "couldn't set it automatically ($_)."
    Warn "In PowerToys > Command Palette: activation key Alt+Space, turn on 'Use low-level keyboard hook'."
} }

Step "7/7 WSL + $Distro, then bootstrap.sh inside it"
$env:WSL_UTF8 = 1
$distros = @(wsl.exe --list --quiet) -replace "`0", '' | Where-Object { $_ }
if ($distros -notcontains $Distro) {
    wsl.exe --install -d $Distro
    Warn "WSL is installing. If Windows asks, restart. When Ubuntu asks for a username and password, set them."
    Warn 'Then run this script again to finish (everything above will be skipped).'
    return
}
wsl.exe --set-default $Distro
if ((wsl.exe -d $Distro -- whoami).Trim() -eq 'root') {
    Warn "Ubuntu has no user yet: run 'wsl -d $Distro', set a username and password, type exit, then run this again."
    return
}
wsl.exe -d $Distro --cd $Dot -- bash ./bootstrap.sh
if ($LASTEXITCODE -ne 0) { throw 'bootstrap.sh failed; scroll up for the error.' }

Step 'Done. Sign out and back in so komorebi, the hotkeys and the font all start fresh.'
