# CNF — keyboard trigger with a partial pull

A small Windows tool that exposes the keyboard as a real Xbox 360 pad and lets
the right trigger rest at a chosen percentage.

Why: in some games a pad control asks for a *held partial* pull — "keep the
needle in the zone", a throttle, a pressure bar. A keyboard is on or off, so the
game only ever sees 0 % or 100 % and the zone cannot be hit. With CNF the trigger
sits at 40 % (or whatever you set) while you hold one key, and stays at 100 % for
a normal click, so everything else keeps working.

The key layout is not invented by the tool: it reads the game's own
`bindings.ini` (`Output = Key` lines), so nothing about your controls changes.

```
LMB            = 100 %   normal press, shooting, throttle
F7 (held)      = the set level, 40 % by default
F4 / F5        = level -/+ 5 %, applied at once, no restart
```

## Requirements

- Windows 10 / 11, 64-bit.
- The ViGEmBus driver, which provides the virtual pad. Install once as
  administrator, then reboot:
  <https://github.com/nefarius/ViGEmBus/releases> →
  `ViGEmBus_1.22.0_x64_x86_arm64.exe`.
- Nothing else. The exe is self-contained, no .NET install needed.

## Install

1. Install ViGEmBus and reboot.
2. Unpack this folder anywhere, for example `B:\tools\cnf`.
3. Open `settings.cmd` and set:
   - `BIND` — the key layout file your game reads;
   - `LAUNCH` — the command that starts the game (leave it empty if you prefer
     to start the game yourself).

## Use

```
play-pad.cmd             pad + game, level 40 %
play-pad.cmd 0.55        the same, level 55 %
pad-only.cmd 0.4         pad only, no game
```

In the game: hold **F7** for the partial pull, **F4** / **F5** to tune it live.
The current level goes to `%TEMP%\cnf.log` as you change it.

## Why the trigger line is removed from the layout

Many pad-mapping layers translate the keyboard to pad buttons only while no pad
is connected. Once a real or virtual pad appears, the layer's own mapping stops
— but if its `RT` line is still in the layout file, both sources press the same
trigger and the game takes the stronger one, which is 100 %. So `play-pad.cmd`
copies the layout to `<file>.padbak`, drops the `RT` line for the session, and
puts the copy back when the game ends.

## Limits

- Sticks are digital (WASD-style), not analog: keys are mapped, not movement.
- Only the `Output = Key` layout format is read.
- The level lasts as long as the tool runs; `play-pad.cmd` sets it at start.
- If the game is killed from Task Manager, the layout may stay without its `RT`
  line. Copy `<file>.padbak` back over it.
- F4 / F5 / F7 must be free in your layout (they are in the stock one).

## Troubleshooting

`%TEMP%\cnf.log`:

```
01:14:43 start, soft 0.40 on F7
01:14:43 RT 0
01:22:01 RT 102 (soft key held)
01:22:01 RT 255
```

- Game shows 100 % while F7 is held → the `RT` line is still in the layout file,
  so the tool was started without `play-pad.cmd`.
- `ViGEmBus is not there` → the driver is missing or stopped; check with
  `sc query ViGEmBus`.

## Files

```
play-pad.cmd          pad + game, restores the layout at the end
pad-only.cmd          pad only
settings.cmd          BIND and LAUNCH paths
dist\cnf.exe          the tool (self-contained)
Program.cs            source
cnf.csproj            source project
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

CNF source: MIT. Uses [Nefarius.ViGEm.Client](https://github.com/nefarius/ViGEm.NET)
(MIT) and the ViGEmBus driver (BSD-3-Clause).
