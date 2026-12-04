# Arcade

A tiny Windows launcher that puts a timed gate in front of a browser you'd rather
not open reflexively.

![The Arcade door](screenshot.png)

You pick a reason, you wait, then it opens. That's the whole idea. It isn't a
blocker — the browser still works exactly as before. It just stops the *default*
path from being three keystrokes.

## Why

Willpower is a bad mechanism. A three-letter omnibox autocomplete is faster than
any decision you get to make in the moment. A thirty-second wait isn't, and it
costs nothing when you actually meant to go there.

The design has two ideas behind it:

- **Friction asymmetry.** Everything that is a chore or a wander gets a gate.
  Nothing gets a fast lane except work you already decided to do — otherwise the
  fast lane just becomes the thing you abuse.
- **Never a hard lock.** A block you can't undo produces workarounds, and
  workarounds quietly destroy self-trust. A speed bump produces nothing but a
  pause.

## Doors

| Door | Opens | Waits |
|---|---|---|
| **YT** | YouTube Studio | 30s |
| **MODS** | Modrinth + CurseForge | 30s |
| **CHAT** | WhatsApp Web + Discord | 30s |
| **MAILS** | two Gmail inboxes + LinkedIn | 30s |
| **BROWSE** | Chrome, blank | 60s |

`CHAT` opens Discord as the desktop app when it's installed, otherwise as a tab.

Each door is a few lines at the top of `Arcade.ps1` — swap the URLs and the waits
for whatever you actually use.

## Install

1. Put this folder somewhere permanent.
2. Make a shortcut:
   - **Target:** `powershell.exe`
   - **Arguments:** `-NoProfile -ExecutionPolicy Bypass -WindowStyle Hidden -File "<folder>\Arcade.ps1"`
   - **Icon:** `arcade.ico`
3. Pin it to the taskbar or Start menu, and unpin the browser you're gating.

Requirements: Windows 10/11, PowerShell 5.1 (built in), Google Chrome installed.

`make-icon.ps1` regenerates `arcade.ico` — it draws the icon from scratch in
GDI+, at six sizes, so you can restyle it without any design tool.

## Tune

```powershell
$script:AdminDelay  = 30   # mail + LinkedIn
$script:TaskDelay   = 30   # upload, mods, chat
$script:BrowseDelay = 60   # just browsing
```

Thirty seconds is enough to break a reflex and short enough that a real intention
survives it. Below about twenty it's just a loading bar; above about ninety you
stop using the launcher and go around it.

## Undo

Delete the shortcut. That's it.

Nothing is installed. No service runs, no registry key is written, no background
process stays alive. The window exists only while it's open.

## Not a security boundary

This is a speed bump for your own reflexes, not a control. Anything that launches
the browser directly — another shortcut, a link in an app, a script — goes
straight past it. That's the trade: a lock would be bypassed with more
determination *and* more guilt.
