using System;
using System.Collections.Generic;
using System.Globalization;
using System.IO;
using System.Linq;
using System.Runtime.InteropServices;
using System.Threading;
using Nefarius.ViGEm.Client;
using Nefarius.ViGEm.Client.Targets;
using Nefarius.ViGEm.Client.Targets.Xbox360;

namespace WaymanSoftLmb
{
    /// Exposes the keyboard as a real Xbox 360 pad. Some games press the pad's
    /// buttons from a mapped keyboard only while no pad is present, and read a
    /// key as a trigger at 0 % or 100 %; this tool keeps a pad connected and lets
    /// the right trigger rest at a chosen level while a key is held. The keys come
    /// from the game's own bindings file, so the layout does not change.
    internal static class Program
    {
        [DllImport("user32.dll")]
        private static extern short GetAsyncKeyState(int key);

        private static bool Down(int vk) => (GetAsyncKeyState(vk) & 0x8000) != 0;

        private static readonly Dictionary<string, int> Keys =
            new Dictionary<string, int>(StringComparer.OrdinalIgnoreCase)
            {
                ["Space"] = 0x20, ["Shift"] = 0x10, ["Ctrl"] = 0x11, ["Alt"] = 0x12,
                ["Tab"] = 0x09, ["Enter"] = 0x0D, ["Esc"] = 0x1B, ["CapsLock"] = 0x14,
                ["Backspace"] = 0x08, ["Left"] = 0x25, ["Up"] = 0x26, ["Right"] = 0x27, ["Down"] = 0x28,
                ["Insert"] = 0x2D, ["Delete"] = 0x2E, ["Home"] = 0x24, ["End"] = 0x23,
                ["PageUp"] = 0x21, ["PageDown"] = 0x22,
                ["Mouse1"] = 0x01, ["Mouse2"] = 0x02, ["Mouse3"] = 0x04, ["Mouse4"] = 0x05, ["Mouse5"] = 0x06,
                ["Multiply"] = 0x6A, ["Add"] = 0x6B, ["Subtract"] = 0x6D, ["Decimal"] = 0x6E, ["Divide"] = 0x6F,
            };

        private static int Vk(string name)
        {
            name = name.Trim();
            if (Keys.TryGetValue(name, out var vk)) return vk;
            if (name.Length == 1)
            {
                var c = char.ToUpperInvariant(name[0]);
                if (c >= 'A' && c <= 'Z') return c;
                if (c >= '0' && c <= '9') return c;
            }
            if (name.StartsWith("Numpad", StringComparison.OrdinalIgnoreCase) &&
                int.TryParse(name.Substring(6), out var n) && n >= 0 && n <= 9) return 0x60 + n;
            if (name.StartsWith("F", StringComparison.OrdinalIgnoreCase) &&
                int.TryParse(name.Substring(1), out var f) && f >= 1 && f <= 12) return 0x70 + f - 1;
            if (name.StartsWith("0x", StringComparison.OrdinalIgnoreCase) &&
                int.TryParse(name.Substring(2), NumberStyles.HexNumber, CultureInfo.InvariantCulture, out var hex)) return hex;
            return -1;
        }

        private sealed class Map
        {
            public readonly Dictionary<string, List<int>> Rows =
                new Dictionary<string, List<int>>(StringComparer.OrdinalIgnoreCase);

            public static Map Load(string path)
            {
                var map = new Map();
                foreach (var raw in File.ReadAllLines(path))
                {
                    var line = raw.Trim();
                    if (line.Length == 0 || line[0] == '#') continue;
                    var cut = line.IndexOf('=');
                    if (cut <= 0) continue;
                    var output = line.Substring(0, cut).Trim();
                    var keys = line.Substring(cut + 1).Split(',')
                        .Select(Vk).Where(vk => vk > 0).ToList();
                    if (keys.Count > 0) map.Rows[output] = keys;
                }
                return map;
            }

            public bool Held(string output) =>
                Rows.TryGetValue(output, out var keys) && keys.Any(Down);
        }

        private static int Main(string[] args)
        {
            string bindings = null;
            double softRight = 0.4, softLeft = 1.0;
            var softKeyName = "F7";
            for (var i = 0; i < args.Length; i++)
            {
                if (args[i] == "--soft-right" && i + 1 < args.Length) softRight = Num(args[++i]);
                else if (args[i] == "--soft-left" && i + 1 < args.Length) softLeft = Num(args[++i]);
                else if (args[i] == "--soft-key" && i + 1 < args.Length) softKeyName = args[++i];
                else bindings = args[i];
            }
            bindings ??= "bindings.ini";
            var softKey = Vk(softKeyName);
            if (softKey <= 0)
            {
                Console.Error.WriteLine("not a key: " + softKeyName);
                return 2;
            }

            if (!File.Exists(bindings))
            {
                Console.Error.WriteLine("bindings file not found: " + bindings);
                return 2;
            }

            var map = Map.Load(bindings);
            Console.WriteLine("keys: " + bindings + " (" + map.Rows.Count + " rows)");
            Console.WriteLine("right trigger: hold " + softKeyName + " for " +
                softRight.ToString("0.00", CultureInfo.InvariantCulture) +
                ", LMB alone is 100 %;  F4 and F5 change the level");

            ViGEmClient client;
            IXbox360Controller pad;
            try
            {
                client = new ViGEmClient();
                pad = client.CreateXbox360Controller();
                pad.Connect();
            }
            catch (Exception e)
            {
                Console.Error.WriteLine("ViGEmBus is not there: " + e.Message);
                return 3;
            }

            Console.WriteLine("pad connected; Ctrl+C ends it");
            Console.CancelKeyPress += (_, e) => { e.Cancel = true; Environment.Exit(0); };

            var buttons = new (string Row, Xbox360Button Button)[]
            {
                ("A", Xbox360Button.A), ("B", Xbox360Button.B), ("X", Xbox360Button.X), ("Y", Xbox360Button.Y),
                ("LB", Xbox360Button.LeftShoulder), ("RB", Xbox360Button.RightShoulder),
                ("LS", Xbox360Button.LeftThumb), ("RS", Xbox360Button.RightThumb),
                ("Menu", Xbox360Button.Start), ("View", Xbox360Button.Back),
                ("DpadUp", Xbox360Button.Up), ("DpadDown", Xbox360Button.Down),
                ("DpadLeft", Xbox360Button.Left), ("DpadRight", Xbox360Button.Right),
            };

            byte Digit(double v) => (byte)Math.Round(Math.Clamp(v, 0, 1) * 255);
            bool minusHeld = false, plusHeld = false;
            var logPath = Path.Combine(Path.GetTempPath(), "wayman-soft-lmb.log");
            File.WriteAllText(logPath, DateTime.Now.ToString("HH:mm:ss") + " start, soft " +
                softRight.ToString("0.00", CultureInfo.InvariantCulture) + " on " + softKeyName + "\n");
            void Say(string text)
            {
                Console.WriteLine(text);
                File.AppendAllText(logPath, DateTime.Now.ToString("HH:mm:ss") + " " + text + "\n");
            }
            byte lastRt = 255, lastLt = 255;
            ushort lastMask = 0;
            short lastLx = 0, lastLy = 0, lastRx = 0, lastRy = 0;

            while (true)
            {
                // F4 and F5 move the soft level by 5 %, on the press only.
                var minus = Down(0x73);
                var plus = Down(0x74);
                if (minus && !minusHeld && softRight > 0.05)
                {
                    softRight = Math.Round(softRight - 0.05, 2);
                    Say("soft right: " + softRight.ToString("0.00", CultureInfo.InvariantCulture));
                }
                if (plus && !plusHeld && softRight < 0.95)
                {
                    softRight = Math.Round(softRight + 0.05, 2);
                    Say("soft right: " + softRight.ToString("0.00", CultureInfo.InvariantCulture));
                }
                minusHeld = minus;
                plusHeld = plus;

                ushort mask = 0;
                for (var i = 0; i < buttons.Length; i++)
                    if (map.Held(buttons[i].Row)) mask |= (ushort)(1 << i);

                short Axis(bool positive, bool negative) =>
                    (short)(positive == negative ? 0 : positive ? 16000 : -16000);

                var lx = Axis(map.Held("MoveRight"), map.Held("MoveLeft"));
                var ly = Axis(map.Held("MoveUp"), map.Held("MoveDown"));
                var rx = Axis(map.Held("LookRight"), map.Held("LookLeft"));
                var ry = Axis(map.Held("LookUp"), map.Held("LookDown"));

                var soft = Down(softKey);
                var rt = soft ? Digit(softRight) : map.Held("RT") ? (byte)255 : (byte)0;
                var lt = map.Held("LT") ? Digit(softLeft) : (byte)0;

                // One report per change: the pad is polled every 15 ms, and a quiet
                // second costs nothing.
                if (mask != lastMask || lx != lastLx || ly != lastLy || rx != lastRx ||
                    ry != lastRy || rt != lastRt || lt != lastLt)
                {
                    for (var i = 0; i < buttons.Length; i++)
                        pad.SetButtonState(buttons[i].Button, (mask >> i & 1) != 0);
                    pad.SetAxisValue(Xbox360Axis.LeftThumbX, lx);
                    pad.SetAxisValue(Xbox360Axis.LeftThumbY, ly);
                    pad.SetAxisValue(Xbox360Axis.RightThumbX, rx);
                    pad.SetAxisValue(Xbox360Axis.RightThumbY, ry);
                    pad.SetSliderValue(Xbox360Slider.RightTrigger, rt);
                    pad.SetSliderValue(Xbox360Slider.LeftTrigger, lt);
                    pad.SubmitReport();

                    if (rt != lastRt) Say("RT " + rt + (soft ? " (soft key held)" : ""));
                    lastMask = mask; lastLx = lx; lastLy = ly; lastRx = rx; lastRy = ry;
                    lastRt = rt; lastLt = lt;
                }

                Thread.Sleep(15);
            }
        }

        private static double Num(string text) =>
            double.Parse(text, NumberStyles.Float, CultureInfo.InvariantCulture);
    }
}
