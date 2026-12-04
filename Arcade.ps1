#requires -version 5
# Arcade Door - the only way into Chrome.
# Every door is timed. Admin (mail + LinkedIn) is shortest because it is a chore, not a treat.

Add-Type -AssemblyName System.Windows.Forms
Add-Type -AssemblyName System.Drawing

$ErrorActionPreference = 'SilentlyContinue'

# ---------- tune here ----------
$script:AdminDelay  = 30   # mail + LinkedIn: a rare chore, so no fast lane
$script:TaskDelay   = 30   # upload, mods, chat: things you already decided to do
$script:BrowseDelay = 60   # just browsing

$script:AdminUrls = @(
    'https://mail.google.com/mail/u/0/'
    'https://mail.google.com/mail/u/1/'
    'https://www.linkedin.com/feed/'
)
# -------------------------------

$script:Chrome = @(
    "$env:ProgramFiles\Google\Chrome\Application\chrome.exe",
    "${env:ProgramFiles(x86)}\Google\Chrome\Application\chrome.exe"
) | Where-Object { Test-Path $_ } | Select-Object -First 1

function Start-Arcade {
    param([string[]]$Urls)
    if (-not $script:Chrome) {
        [System.Windows.Forms.MessageBox]::Show("Chrome was not found.", "Arcade") | Out-Null
        return
    }
    if (-not $Urls -or $Urls.Count -eq 0) { Start-Process -FilePath $script:Chrome; return }
    Start-Process -FilePath $script:Chrome -ArgumentList $Urls
}

function Start-Chat {
    # WhatsApp always as a tab; Discord as the app when it exists.
    $wa  = 'https://web.whatsapp.com/'
    $upd = "$env:LOCALAPPDATA\Discord\Update.exe"
    if (Test-Path $upd) {
        Start-Process -FilePath $upd -ArgumentList '--processStart', 'Discord.exe'
        Start-Arcade @($wa)
        return
    }
    $app = Get-ChildItem "$env:LOCALAPPDATA\Discord\app-*\Discord.exe" | Select-Object -First 1
    if ($app) {
        Start-Process -FilePath $app.FullName
        Start-Arcade @($wa)
        return
    }
    Start-Arcade @('https://discord.com/app/', $wa)
}

# ---------- look ----------
$bg      = [System.Drawing.Color]::FromArgb(16, 16, 18)
$panel   = [System.Drawing.Color]::FromArgb(28, 28, 32)
$panelHi = [System.Drawing.Color]::FromArgb(40, 40, 46)
$ink     = [System.Drawing.Color]::FromArgb(235, 235, 240)
$dim     = [System.Drawing.Color]::FromArgb(120, 120, 130)
$accent  = [System.Drawing.Color]::FromArgb(90, 200, 150)

$form = New-Object System.Windows.Forms.Form
$form.Text = 'Arcade'
$form.ClientSize = New-Object System.Drawing.Size(440, 452)
$form.BackColor = $bg
$form.FormBorderStyle = 'FixedSingle'
$form.MaximizeBox = $false
$form.MinimizeBox = $false
$form.StartPosition = 'CenterScreen'
$form.TopMost = $true
$form.KeyPreview = $true

$iconPath = Join-Path $PSScriptRoot 'arcade.ico'
if (Test-Path $iconPath) { try { $form.Icon = New-Object System.Drawing.Icon $iconPath } catch {} }

# dark title bar, so the window chrome matches the form
Add-Type @"
using System;
using System.Runtime.InteropServices;
public class ArcadeDwm {
    [DllImport("dwmapi.dll")]
    public static extern int DwmSetWindowAttribute(IntPtr hwnd, int attr, ref int value, int size);
}
"@

$form.Add_Shown({
    $on = 1
    try { [void][ArcadeDwm]::DwmSetWindowAttribute($form.Handle, 20, [ref]$on, 4) } catch {}
    try { [void][ArcadeDwm]::DwmSetWindowAttribute($form.Handle, 19, [ref]$on, 4) } catch {}
})

$title = New-Object System.Windows.Forms.Label
$title.Text = 'ARCADE'
$title.Font = New-Object System.Drawing.Font('Segoe UI Semibold', 16)
$title.ForeColor = $ink
$title.Location = New-Object System.Drawing.Point(24, 14)
$title.AutoSize = $true
$form.Controls.Add($title)

$sub = New-Object System.Windows.Forms.Label
$sub.Text = 'Nothing opens instantly. Pick a reason and wait it out.'
$sub.Font = New-Object System.Drawing.Font('Segoe UI', 9)
$sub.ForeColor = $dim
$sub.Location = New-Object System.Drawing.Point(26, 48)
$sub.AutoSize = $true
$form.Controls.Add($sub)

$script:buttons = @()

function New-DoorButton {
    param([string]$Title, [string]$Hint, [int]$Y, [System.Drawing.Color]$Tint)
    $b = New-Object System.Windows.Forms.Button
    $b.Text = "$Title`r`n$Hint"
    $b.Font = New-Object System.Drawing.Font('Segoe UI', 10)
    $b.ForeColor = $Tint
    $b.BackColor = $panel
    $b.FlatStyle = 'Flat'
    $b.FlatAppearance.BorderColor = $panelHi
    $b.FlatAppearance.MouseOverBackColor = $panelHi
    $b.TextAlign = 'MiddleLeft'
    $b.Padding = New-Object System.Windows.Forms.Padding(14, 0, 0, 0)
    $b.Location = New-Object System.Drawing.Point(24, $Y)
    $b.Size = New-Object System.Drawing.Size(392, 60)
    $b.Cursor = 'Hand'
    $form.Controls.Add($b)
    $script:buttons += $b
    return $b
}

$bYT     = New-DoorButton 'YT'     "YouTube Studio  -  $($script:TaskDelay)s"    78  $ink
$bMods   = New-DoorButton 'MODS'   "Modrinth + CurseForge  -  $($script:TaskDelay)s" 146  $ink
$bChat   = New-DoorButton 'CHAT'   "Discord + WhatsApp  -  $($script:TaskDelay)s"  214  $ink
$bMails  = New-DoorButton 'MAILS'  "Mail + LinkedIn  -  $($script:AdminDelay)s"   282  $ink
$bBrowse = New-DoorButton 'BROWSE' "Chrome  -  $($script:BrowseDelay)s"           350  $accent

$rule = New-Object System.Windows.Forms.Label
$rule.Text = 'Esc closes this. Nothing opens unless you choose it and wait.'
$rule.Font = New-Object System.Drawing.Font('Segoe UI', 8)
$rule.ForeColor = $dim
$rule.Location = New-Object System.Drawing.Point(26, 424)
$rule.AutoSize = $true
$form.Controls.Add($rule)

# ---------- countdown view ----------
$countBig = New-Object System.Windows.Forms.Label
$countBig.Font = New-Object System.Drawing.Font('Segoe UI Light', 64)
$countBig.ForeColor = $accent
$countBig.TextAlign = 'MiddleCenter'
$countBig.Location = New-Object System.Drawing.Point(24, 110)
$countBig.Size = New-Object System.Drawing.Size(392, 140)
$countBig.Visible = $false
$form.Controls.Add($countBig)

$countMsg = New-Object System.Windows.Forms.Label
$countMsg.Font = New-Object System.Drawing.Font('Segoe UI', 10)
$countMsg.ForeColor = $dim
$countMsg.TextAlign = 'MiddleCenter'
$countMsg.Location = New-Object System.Drawing.Point(24, 254)
$countMsg.Size = New-Object System.Drawing.Size(392, 26)
$countMsg.Visible = $false
$form.Controls.Add($countMsg)

$bCancel = New-Object System.Windows.Forms.Button
$bCancel.Text = 'Cancel'
$bCancel.Font = New-Object System.Drawing.Font('Segoe UI', 10)
$bCancel.ForeColor = $ink
$bCancel.BackColor = $panel
$bCancel.FlatStyle = 'Flat'
$bCancel.FlatAppearance.BorderColor = $panelHi
$bCancel.Location = New-Object System.Drawing.Point(24, 300)
$bCancel.Size = New-Object System.Drawing.Size(392, 58)
$bCancel.Cursor = 'Hand'
$bCancel.Visible = $false
$form.Controls.Add($bCancel)

$script:cancelled = $false
$script:pending   = $null

function Reset-Door {
    foreach ($b in $script:buttons) { $b.Visible = $true }
    $countBig.Visible = $false
    $countMsg.Visible = $false
    $bCancel.Visible  = $false
}

function Begin-Gate {
    param([int]$Seconds, [string]$Label, [scriptblock]$Action)

    foreach ($b in $script:buttons) { $b.Visible = $false }
    $countBig.Visible = $true
    $countMsg.Text    = $Label
    $countMsg.Visible = $true
    $bCancel.Visible  = $true

    $script:cancelled = $false
    $script:pending   = $Action

    for ($i = $Seconds; $i -gt 0; $i--) {
        if ($script:cancelled) { break }
        $countBig.Text = "$i"
        [System.Windows.Forms.Application]::DoEvents()
        Start-Sleep -Seconds 1
    }

    if ($script:cancelled) {
        $script:pending = $null
        Reset-Door
    } else {
        $form.Close()
    }
}

$bMails.Add_Click({
    Begin-Gate $script:AdminDelay 'Mail + LinkedIn' { Start-Arcade $script:AdminUrls }
})

$bYT.Add_Click({
    Begin-Gate $script:TaskDelay 'YouTube Studio' { Start-Arcade @('https://studio.youtube.com/') }
})

$bMods.Add_Click({
    Begin-Gate $script:TaskDelay 'Modrinth + CurseForge' {
        Start-Arcade @('https://modrinth.com/dashboard', 'https://authors.curseforge.com/dashboard')
    }
})

$bChat.Add_Click({
    Begin-Gate $script:TaskDelay 'Discord' { Start-Chat }
})

$bBrowse.Add_Click({
    $running = Get-Process chrome -ErrorAction SilentlyContinue
    if ($running) {
        $r = [System.Windows.Forms.MessageBox]::Show(
            "Chrome is already open.`n`nClose the arcade and start a fresh session?",
            "Arcade", 'YesNo', 'Question')
        if ($r -ne 'Yes') { return }
        $running | Stop-Process -Force
        Start-Sleep -Milliseconds 900
    }
    Begin-Gate $script:BrowseDelay 'Chrome' { Start-Arcade @() }
})

$bCancel.Add_Click({ $script:cancelled = $true })

$form.Add_KeyDown({
    if ($_.KeyCode -eq 'Escape') { $script:cancelled = $true; $form.Close() }
})

[void]$form.ShowDialog()

if ($script:pending) { & $script:pending }
