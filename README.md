# Soft LMB for the Wayman first mission minigame

A tiny Windows tool that holds the left mouse button at a **partial** pull, so
the Wayman first mission minigame can be played on a keyboard.

That minigame wants the trigger held part way, with the needle kept inside a
zone. A keyboard is on or off, so the game only ever sees 0 % or 100 %: the
needle slams to the end and the zone cannot be held. This tool connects a
virtual Xbox 360 pad and keeps the right trigger at a chosen level while one key
is held — the game then sees a real analog value.

Tested on **Gimzzy 4.0**.

```
LMB            = 100 %     normal press: shooting, throttle, starting a car
F7 (held)      = 40 %      the soft pull, the level you set
F4 / F5        = -/+ 5 %   tuned live, no restart
```

Keys are not invented by the tool: it reads the game's own `bindings.ini`
(`Output = Key` lines), so your layout stays exactly as it is.

## Requirements

- Windows 10 / 11, 64-bit.
- The ViGEmBus driver, which provides the virtual pad. Install once as
  administrator, then reboot:
  <https://github.com/nefarius/ViGEmBus/releases> →
  `ViGEmBus_1.22.0_x64_x86_arm64.exe`.
- Nothing else. The exe is self-contained, no .NET install needed.

## Quick start with a Gimzzy / larp-style build

1. Install ViGEmBus (link above) and reboot.
2. Unpack this folder anywhere, for example `B:\tools\wayman-soft-lmb`.
3. Open `settings.cmd` in Notepad. Change one line — `GAME` — to the build
   folder, the one that holds `bin\launch.ps1`. For example:

   ```
   set "GAME=B:\Gimzzy-Larp\Gimzzy-Larp"
   ```

   `BIND` and `LAUNCH` are built from it and normally need no change.
4. Double-click `soft-lmb-wayman.cmd`.

That starts the virtual pad, waits two seconds, removes the game's own trigger
line from `bin\bindings.ini` for the session, and then starts the build the same
way its launcher does (`bin\launch.ps1 -SeriesS`).

Play as usual — WASD, mouse look, everything stays as in the build. In the
minigame hold **F7** and nudge the level with **F4** / **F5** until the needle
sits in the zone. Close the game when done: the pad stops and the trigger line
comes back.

If your build starts another way, set `LAUNCH` instead — examples are in
`settings.cmd` (`bin\menu.ps1`, or `play.cmd` in the build folder).

## Levels

```
soft-lmb-wayman.cmd          level 40 %
soft-lmb-wayman.cmd 0.55     level 55 %
pad-only.cmd 0.4             pad only, game already running
```

The current level goes to `%TEMP%\wayman-soft-lmb.log` as you change it.

## Why the trigger line is removed from the layout

The layer that maps the keyboard to pad buttons stops doing so once any pad is
connected — otherwise the keyboard and the pad would fight. But its own `RT`
line stays in the layout file, so both sources press the same trigger and the
game takes the stronger one: 100 %, which is exactly what breaks the minigame.
So the script copies the layout to `<file>.padbak`, drops the `RT` line for the
session, and puts the copy back when the game ends.

## Limits

- Sticks are digital (WASD-style), not analog: keys are mapped, not movement.
- Only the `Output = Key` layout format is read (the `X = Space` style). Builds
  that use the other format (`jump = Space`) are not read; point `BIND` at a
  layout in the `Output = Key` form.
- The level lasts as long as the tool runs; the script sets it at start.
- If the game is killed from Task Manager, the layout may stay without its `RT`
  line. Copy `<file>.padbak` back over it.
- F4 / F5 / F7 must be free in your layout. In the Gimzzy 4.0 build F7 also
  opens the frame-generation menu, so while the pad runs use F4 / F5 for
  tuning, or start `pad-only.cmd` and pass another key to the exe.

## Troubleshooting

`%TEMP%\wayman-soft-lmb.log`:

```
01:14:43 start, soft 0.40 on F7
01:14:43 RT 0
01:22:01 RT 102 (soft key held)
01:22:01 RT 255
```

- Game shows 100 % while F7 is held → the `RT` line is still in the layout file,
  so the tool was started without the script.
- `ViGEmBus is not there` → the driver is missing or stopped; check with
  `sc query ViGEmBus`.
- `no key layout at ...` → `BIND` in `settings.cmd` does not point at a file.

## Files

```
soft-lmb-wayman.cmd         pad + game, restores the layout at the end
pad-only.cmd                pad only
settings.cmd                GAME path, and BIND / LAUNCH if you need them
dist\wayman-soft-lmb.exe    the tool (self-contained)
Program.cs                  source
wayman-soft-lmb.csproj      source project
```

Rebuild after editing the source (stop the pad first, it locks the exe):

```
dotnet publish -c Release -r win-x64 --self-contained true ^
  -p:PublishSingleFile=true -o dist
```

## Uninstall

Delete the folder. Remove the driver in Windows settings → Apps → ViGEmBus
(full name: Nefarius Virtual Gamepad Emulation Bus), or `sc delete ViGEmBus`
afterwards.

## Licence

MIT. Uses [Nefarius.ViGEm.Client](https://github.com/nefarius/ViGEm.NET) (MIT)
and the ViGEmBus driver (BSD-3-Clause).
