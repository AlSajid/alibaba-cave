<# : Alibaba - batch launcher (the PowerShell part follows)
@echo off
setlocal
set "ALI_DIR=%~dp0"
set "ALI_FILE=%~f0"
title Alibaba - Open, Sesame!
powershell -NoLogo -NoProfile -ExecutionPolicy Bypass -Command "Invoke-Expression ([IO.File]::ReadAllText($env:ALI_FILE))"
exit /b %errorlevel%
#>

# ---------------------------------------------------------------
#  Alibaba - the cave of the forty thieves
#  Inspired by "Ali Baba and the Forty Thieves" from the Arabian
#  Nights: a hidden cave that opens only to the magic words.
#  Built on the classic "folder locker" batch script shared online.
#  Alibaba theme and dialogue: 2017. Rewritten in 2026.
#
#  - The magic words are never stored. Only a salted SHA-256 hash is
#    kept, in the hidden file Alibaba.key next to this script.
#  - Full-screen console: arrow-key menus, masked input box.
#  Note: this only hides the folder. It is a fun trick, not real
#  encryption.
# ---------------------------------------------------------------

$ErrorActionPreference = 'Stop'

$Dir        = $env:ALI_DIR
$CaveName   = 'Cave'
$SealedName = 'Control Panel.{21EC2020-3AEA-1069-A2DD-08002B30309D}'
$Cave       = Join-Path $Dir $CaveName
$Sealed     = Join-Path $Dir $SealedName
$KeyFile    = Join-Path $Dir 'Alibaba.key'
$Salt       = 'open-sesame'
$OldSalt    = 'open-sesame-v16'   # keys made by the earlier edition still work
$MaxTries   = 3

# ---------- look ----------
$Fancy = [bool]$env:WT_SESSION
if ($Fancy) {
    $TL = [char]0x256D; $TR = [char]0x256E; $BL = [char]0x2570; $BR = [char]0x256F
    $H  = [char]0x2500; $V  = [char]0x2502
    $Arrow = [char]0x276F; $Dot = [char]0x2022; $Gem = [char]0x25C6
    $Sep = ' ' + [char]0x00B7 + ' '
    $UpDown = [string][char]0x2191 + '/' + [char]0x2193
} else {
    $TL = '+'; $TR = '+'; $BL = '+'; $BR = '+'; $H = '-'; $V = '|'
    $Arrow = '>'; $Dot = '*'; $Gem = '*'
    $Sep = '  -  '
    $UpDown = 'Up/Down'
}
$Frame = 'DarkYellow'

function Get-BoxWidth { [Math]::Max(34, [Math]::Min([Console]::WindowWidth - 4, 62)) }

function Get-Key { [Console]::ReadKey($true) }

function Write-Line([string]$Text = '', [string]$Color = 'Gray') {
    Write-Host ('  ' + $Text) -ForegroundColor $Color
}

function Show-Rock([string]$State) {
    # The rock door of the cave, drawn open or sealed.
    $door = if ($State -eq 'sealed') { '###' } else { '   ' }
    $doorColor = if ($State -eq 'sealed') { 'DarkGray' } else { 'Black' }
    Write-Host '           ___________' -ForegroundColor $Frame
    Write-Host '        __/  .  :  .  \__' -ForegroundColor $Frame
    Write-Host '       /  :    ___    :  \' -ForegroundColor $Frame
    foreach ($i in 1..2) {
        Write-Host '      |  .    |' -ForegroundColor $Frame -NoNewline
        if ($State -eq 'sealed') { Write-Host $door -ForegroundColor $doorColor -NoNewline } else { Write-Host $door -NoNewline }
        Write-Host '|    .  |' -ForegroundColor $Frame
    }
    Write-Host '   ~~~|_______|' -ForegroundColor $Frame -NoNewline
    Write-Host '   ' -NoNewline
    Write-Host '|_______|~~~' -ForegroundColor $Frame
}

function Show-Screen([string]$State) {
    Clear-Host
    $w = Get-BoxWidth
    $title = 'Alibaba'
    $sub = $Sep + 'the cave of the forty thieves'
    $pad = [Math]::Max(0, $w - 6 - $title.Length - $sub.Length)
    Write-Host ''
    Write-Host ('  ' + $TL + ([string]$H * ($w - 2)) + $TR) -ForegroundColor $Frame
    Write-Host ('  ' + $V + ' ') -ForegroundColor $Frame -NoNewline
    Write-Host ([string]$Gem + ' ') -ForegroundColor Yellow -NoNewline
    Write-Host $title -ForegroundColor Yellow -NoNewline
    Write-Host $sub -ForegroundColor DarkGray -NoNewline
    Write-Host ((' ' * $pad) + ' ' + $V) -ForegroundColor $Frame
    Write-Host ('  ' + $BL + ([string]$H * ($w - 2)) + $BR) -ForegroundColor $Frame
    Write-Host ''
    if ($State -ne 'none') { Show-Rock $State; Write-Host '' }
    switch ($State) {
        'open'   { Write-Line 'The rock door stands open.' 'Green' }
        'sealed' { Write-Line 'The rock door is sealed.' 'Yellow' }
        default  { Write-Line 'No cave has been carved here yet.' 'DarkGray' }
    }
    Write-Host ''
}

function Read-Choice([string[]]$Options, [string]$EscHint = 'Esc to walk away') {
    # Arrow-key menu. Returns the chosen index, or -1 for Esc.
    $sel = 0
    $top = [Console]::CursorTop
    $width = [Console]::WindowWidth - 1
    [Console]::CursorVisible = $false
    try {
        while ($true) {
            [Console]::SetCursorPosition(0, $top)
            for ($i = 0; $i -lt $Options.Count; $i++) {
                if ($i -eq $sel) {
                    Write-Host (('  ' + $Arrow + ' ' + $Options[$i]).PadRight($width)) -ForegroundColor Yellow
                } else {
                    Write-Host (('    ' + $Options[$i]).PadRight($width)) -ForegroundColor Gray
                }
            }
            Write-Host ''
            Write-Host (('  ' + $UpDown + ' to choose' + $Sep + 'Enter to confirm' + $Sep + $EscHint).PadRight($width)) -ForegroundColor DarkGray
            $k = Get-Key
            switch ($k.Key) {
                'UpArrow'   { $sel = ($sel - 1 + $Options.Count) % $Options.Count }
                'DownArrow' { $sel = ($sel + 1) % $Options.Count }
                'Enter'     { return $sel }
                'Escape'    { return -1 }
                default {
                    $n = [int][char]$k.KeyChar - [int][char]'1'
                    if ($n -ge 0 -and $n -lt $Options.Count) { return $n }
                }
            }
        }
    } finally {
        [Console]::CursorVisible = $true
    }
}

function Read-Secret([string]$Label) {
    # Framed, masked input. Returns the text, or $null for Esc.
    $w = Get-BoxWidth
    $max = $w - 6
    Write-Line $Label 'Gray'
    $top = [Console]::CursorTop
    Write-Host ('  ' + $TL + ([string]$H * ($w - 2)) + $TR) -ForegroundColor $Frame
    Write-Host ('  ' + $V + ' ') -ForegroundColor $Frame -NoNewline
    Write-Host $Arrow -ForegroundColor Yellow -NoNewline
    Write-Host ((' ' * ($w - 4)) + $V) -ForegroundColor $Frame
    Write-Host ('  ' + $BL + ([string]$H * ($w - 2)) + $BR) -ForegroundColor $Frame
    Write-Host ('  Enter to speak' + $Sep + 'Esc to walk away') -ForegroundColor DarkGray
    $after = [Console]::CursorTop
    $sb = New-Object System.Text.StringBuilder
    [Console]::SetCursorPosition(6, $top + 1)
    while ($true) {
        $k = Get-Key
        if ($k.Key -eq 'Enter') { break }
        if ($k.Key -eq 'Escape') { [Console]::SetCursorPosition(0, $after); return $null }
        if ($k.Key -eq 'Backspace') {
            if ($sb.Length -gt 0) {
                [void]$sb.Remove($sb.Length - 1, 1)
                [Console]::SetCursorPosition(6 + $sb.Length, $top + 1)
                Write-Host ' ' -NoNewline
                [Console]::SetCursorPosition(6 + $sb.Length, $top + 1)
            }
            continue
        }
        if ([char]::IsControl($k.KeyChar)) { continue }
        if ($sb.Length -ge $max) { continue }
        [void]$sb.Append($k.KeyChar)
        Write-Host $Dot -ForegroundColor Yellow -NoNewline
    }
    [Console]::SetCursorPosition(0, $after)
    return $sb.ToString()
}

function Get-SecretHash([string]$Secret, [string]$WithSalt = $Salt) {
    $bytes = [Text.Encoding]::UTF8.GetBytes($WithSalt + $Secret)
    $sha = [Security.Cryptography.SHA256]::Create()
    try { -join ($sha.ComputeHash($bytes) | ForEach-Object { $_.ToString('x2') }) } finally { $sha.Dispose() }
}

function Save-Key([string]$Secret) {
    if (Test-Path -LiteralPath $KeyFile) { (Get-Item -LiteralPath $KeyFile -Force).Attributes = 'Archive' }
    [IO.File]::WriteAllText($KeyFile, (Get-SecretHash $Secret))
    (Get-Item -LiteralPath $KeyFile -Force).Attributes = 'Hidden, Archive'
}

function Test-Secret([string]$Secret, [string]$Expected) {
    if ($Secret.Length -eq 0) { return $false }
    if ((Get-SecretHash $Secret) -eq $Expected) { return $true }
    if ((Get-SecretHash $Secret $OldSalt) -eq $Expected) { Save-Key $Secret; return $true }
    return $false
}

function Wait-AnyKey {
    Write-Host ''
    Write-Line 'Press any key to close' 'DarkGray'
    [void](Get-Key)
}

function Exit-Cave([string]$State, [string[]]$Lines, [string]$Color, [int]$Code, [switch]$WaitKey) {
    Show-Screen $State
    foreach ($l in $Lines) { Write-Line $l $Color }
    if ($WaitKey) { Wait-AnyKey } else { Start-Sleep -Seconds 3 }
    $global:AliExitCode = $Code
    throw 'ALIBABA_EXIT'
}

# ---------- the tale ----------

function Set-MagicWords {
    # Returns $true when the magic words were saved.
    $msg = $null
    for ($attempt = 1; $attempt -le $MaxTries; $attempt++) {
        Show-Screen 'open'
        Write-Line 'Before I seal the rock, Master, choose the magic words that will open it.' 'White'
        if ($msg) { Write-Line $msg 'Red' }
        Write-Host ''
        $a = Read-Secret 'Your magic words'
        if ($null -eq $a) { return $false }
        if ($a.Length -eq 0) { $msg = 'A cave with no magic words? Even the thieves would laugh. Try again.'; continue }
        Write-Host ''
        $b = Read-Secret 'Whisper them once more'
        if ($null -eq $b) { return $false }
        if ($a -cne $b) { $msg = 'The words do not match. Speak again, slowly.'; continue }
        Save-Key $a
        return $true
    }
    return $false
}

function Close-Sesame {
    # Returns a message when the cave was not sealed. Exits when it was.
    if (-not (Test-Path -LiteralPath $Cave)) { return 'The cave has vanished like a desert mirage! Nothing to seal.' }
    if (-not (Test-Path -LiteralPath $KeyFile)) {
        if (-not (Set-MagicWords)) { return 'No magic words were chosen, so the rock stays open.' }
    }
    try {
        [IO.Directory]::Move($Cave, $Sealed)
    } catch {
        return 'The rock will not move. Close any window or file open inside the cave and try again.'
    }
    (Get-Item -LiteralPath $Sealed -Force).Attributes = 'Hidden, System, Directory'
    Exit-Cave 'sealed' @('Close, Sesame! The rock rolls back into place.', 'Your treasure is safe from the forty thieves. See you soon, Master!') 'Green' 0
}

function Show-OpenCave([string[]]$Intro, [string]$IntroColor = 'White') {
    $note = $null
    while ($true) {
        Show-Screen 'open'
        foreach ($l in $Intro) { Write-Line $l $IntroColor }
        if ($Intro) { Write-Host '' }
        if ($note) { Write-Line $note 'Yellow'; Write-Host '' }
        Write-Line 'Tell me when you leave the cave, Master.' 'White'
        Write-Host ''
        $choice = Read-Choice @('Close, Sesame!      seal the cave and leave', 'Step inside         open the cave in Explorer', 'Walk away           leave the rock open')
        $Intro = @()
        switch ($choice) {
            0 { $note = Close-Sesame }
            1 { Start-Process explorer.exe -ArgumentList ('"' + $Cave + '"'); $note = 'The cave is open in Explorer. Close it before you seal the rock.' }
            default { Exit-Cave 'open' @('As you wish. You walk away, and the rock stays OPEN.', 'Beware, Master: anyone passing by can walk right in.') 'Yellow' 0 }
        }
    }
}

function Open-Sesame {
    if (-not (Test-Path -LiteralPath $KeyFile)) {
        Exit-Cave 'sealed' @('The magic words have been lost to the sands.', 'Even I cannot move the rock now...') 'Red' 1 -WaitKey
    }
    if (Test-Path -LiteralPath $Cave) {
        Exit-Cave 'sealed' @('Another cave named Cave already stands here.', 'Move or rename it, then come back.') 'Red' 1 -WaitKey
    }
    $expected = ([IO.File]::ReadAllText($KeyFile)).Trim()
    $msg = $null
    for ($try = 1; $try -le $MaxTries; $try++) {
        Show-Screen 'sealed'
        Write-Line 'Halt, traveller! Only the magic words can move this rock.' 'White'
        if ($msg) { Write-Line $msg 'Red' }
        Write-Host ''
        $word = Read-Secret 'Speak the magic words'
        if ($null -eq $word) { Exit-Cave 'sealed' @('You walk away. The rock stays sealed.') 'Gray' 0 }
        if (Test-Secret $word $expected) {
            try {
                (Get-Item -LiteralPath $Sealed -Force).Attributes = 'Directory'
                [IO.Directory]::Move($Sealed, $Cave)
            } catch {
                if (Test-Path -LiteralPath $Sealed) { (Get-Item -LiteralPath $Sealed -Force).Attributes = 'Hidden, System, Directory' }
                Exit-Cave 'sealed' @('The rock trembles, but will not move. Try again in a moment.') 'Red' 1 -WaitKey
            }
            Show-OpenCave @('Open, Sesame! The rock rolls aside.', 'Welcome back, Master. Your treasure waits for you.') 'Green'
        }
        $left = $MaxTries - $try
        $msg = 'The rock does not move. Tries left: ' + $left
    }
    Exit-Cave 'sealed' @('Like greedy Cassim, you have forgotten the magic words.', 'You are the wrong person, and the forty thieves will kill you right now!', 'The rock stays sealed. Begone, stranger!') 'Red' 1 -WaitKey
}

# ---------- main ----------

$Host.UI.RawUI.WindowTitle = 'Alibaba - Open, Sesame!'
$global:AliExitCode = 0
try {
    if ([Console]::IsInputRedirected) {
        Write-Host 'Alibaba needs a console window. Double-click me instead.'
        $global:AliExitCode = 1
        throw 'ALIBABA_EXIT'
    }
    if (Test-Path -LiteralPath $Sealed) {
        Open-Sesame
    } elseif (Test-Path -LiteralPath $Cave) {
        Show-OpenCave @()
    } else {
        try { [void](New-Item -ItemType Directory -Path $Cave) } catch {
            Exit-Cave 'none' @('This ground is too hard to carve a cave. Is the folder read-only?') 'Red' 1 -WaitKey
        }
        Show-OpenCave @('Behind this rock, a hidden cave has been carved only for you.', 'Store your gold and jewels inside. The forty thieves will never find them.') 'Green'
    }
} catch {
    if ("$_" -ne 'ALIBABA_EXIT') {
        [Console]::CursorVisible = $true
        Write-Host ''
        Write-Line ('Something went wrong: ' + $_.Exception.Message) 'Red'
        Wait-AnyKey
        $global:AliExitCode = 1
    }
} finally {
    [Console]::CursorVisible = $true
}
[Environment]::Exit($global:AliExitCode)
