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

Keys are not invented by the tool: it reads the game's own key layout
(`Output = Key` lines), so your layout stays exactly as it is.

## Requirements

- Windows 10 / 11, 64-bit.
- The ViGEmBus driver, which provides the virtual pad. Install once as
  administrator, then reboot:
  <https://github.com/nefarius/ViGEmBus/releases> →
  `ViGEmBus_1.22.0_x64_x86_arm64.exe`.
- Nothing else. The exe is self-contained, no .NET install needed.

## Install and first run

1. Install ViGEmBus (link above) and reboot.
2. Unpack this folder anywhere, for example `B:\tools\wayman-soft-lmb`.
3. Double-click `soft-lmb-wayman.cmd`. No file to edit — the console asks two
   questions the first time and remembers the answers in `config.cmd`:

   ```
   Path to the file or the build folder: D:\Games\<build>\bin\bindings.ini
   Start command:    powershell -NoProfile -ExecutionPolicy Bypass -File "D:\Games\<build>\bin\launch.ps1" -SeriesS
   ```

   - **Path** — the key layout the game reads. Names and places differ between
     builds: `bin\bindings.ini`, `controls.ini`, sometimes a file in the build
     folder itself. A **build folder** can be given instead: the usual names
     inside it are tried and the first one that holds `Name = Key` lines is
     taken. The console says what it tried when nothing is found.
   - **Start command** — optional. Press Enter to start the game yourself; then
     the pad just runs and this window stays open.

4. Next runs skip the questions and start straight away.

Move the game, or pointed at the wrong file? Run `setup.cmd` — it asks again.

## Use

```
soft-lmb-wayman.cmd          pad + game, level 40 %
soft-lmb-wayman.cmd 0.55     the same, level 55 %
pad-only.cmd 0.4             pad only, game already running
```

In the minigame hold **F7** and nudge the level with **F4** / **F5** until the
needle sits in the zone. The level goes to `%TEMP%\wayman-soft-lmb.log` as you
change it. Close the game when done: the pad stops and the layout file comes
back.

## Why the trigger line is removed from the layout

The layer that maps the keyboard to pad buttons stops doing so once any pad is
connected — otherwise the keyboard and the pad would fight. But its own `RT`
line stays in the layout file, so both sources press the same trigger and the
game takes the stronger one: 100 %, which is exactly what breaks the minigame.
So the script copies the layout to `<file>.padbak`, drops the `RT` line for the
session, and puts the copy back when the game ends.

## Limits

- Sticks are digital (WASD-style), not analog: keys are mapped, not movement.
- Only the `Output = Key` layout format is read (the `X = Space` style). A build
  whose layout is written the other way round (`jump = Space`) is not read; the
  console warns when the file has no `Name = Key` lines at all.
- The level lasts as long as the tool runs; the script sets it at start.
- A saved path holding `&`, `|` or `^` may not survive saving; such paths are
  rare.
- If the game is killed from Task Manager, the layout may stay without its `RT`
  line. Copy `<file>.padbak` back over it.
- F4 / F5 / F7 must be free in your layout. In the Gimzzy 4.0 build F7 also
  opens the frame-generation menu, so while the pad runs use F4 / F5 for
  tuning, or start the exe yourself with another key.

## Troubleshooting

`%TEMP%\wayman-soft-lmb.log`:

```
01:14:43 start, soft 0.40 on F7
01:14:43 RT 0
01:22:01 RT 102 (soft key held)
01:22:01 RT 255
```

- Game shows 100 % while F7 is held → the `RT` line was still in the layout, so
  the game was started without `soft-lmb-wayman.cmd`.
- `ViGEmBus is not there` → the driver is missing or stopped; check with
  `sc query ViGEmBus`.
- Wrong file remembered → run `setup.cmd`.

## Files

```
soft-lmb-wayman.cmd         pad + game, restores the layout at the end
pad-only.cmd                pad only
setup.cmd                   asks again where the layout is / how the game starts
find-paths.cmd              the questions and the saved answers (config.cmd)
config.cmd                  created by the first run; safe to delete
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
