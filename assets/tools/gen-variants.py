#!/usr/bin/env python3
"""Generate day/sunset/night variants of the Auto Rickshaw Rush route
backgrounds from the canonical base SVGs.

Each route's base file is its canonical time of day:
  marine-drive  -> sunset   (needs day + night)
  old-delhi     -> day      (needs sunset + night)
  chennai-beach -> day      (needs sunset + night)
  jaipur-pink   -> day      (needs sunset + night)

Replacements are exact colour-string swaps per file, so the
composition (skyline, sea, lamps, awnings, boats, kites) is
identical — only the light changes. No text in any image.
"""
import os

BASE = os.path.expanduser(
    "~/workspace/games/auto-rickshaw-rush/assets/sprites")

DAY_SKY = {"sky_top": "#0277bd", "sky_mid": "#4fc3f7", "sky_low": "#81d4fa",
           "sky_horizon": "#e1f5fe"}
SUNSET_SKY = {"sky_top": "#6a1b5e", "sky_mid": "#c62828",
              "sky_low": "#ff7043", "sky_horizon": "#ff8f00"}
NIGHT_SKY = {"sky_top": "#060d24", "sky_mid": "#0d1b3e",
             "sky_low": "#1a237e", "sky_horizon": "#283593"}

# (route, variant, {old: new, ...}) — old strings must match the base file.
VARIANTS = {
    ("marine-drive", "day"): {
        "#7e2a4d": "#0277bd", "#e2574c": "#4fc3f7",
        "#ff8f00": "#81d4fa", "#ffd54f": "#e1f5fe",
        "#4e1f1f": "#6d4c41",
        '<g fill="#ffffff" opacity="0.35">': '<g fill="#ffffff" opacity="0.6">',
        'r="96" fill="#fff3d6" opacity="0.25"': 'r="96" fill="#fff3d6" opacity="0.12"',
    },
    ("marine-drive", "night"): {
        "#7e2a4d": "#060d24", "#e2574c": "#0d1b3e",
        "#ff8f00": "#1a237e", "#ffd54f": "#283593",
        "#fff3d6": "#e8eaf6",
        "#1565c0": "#0a2a5e", "#0d47a1": "#061a3d",
        "#4e1f1f": "#160f12",
        "#3e2723": "#241812",
        '<g fill="#ffffff" opacity="0.35">': '<g fill="#ffffff" opacity="0.12">',
        'r="96" fill="#e8eaf6" opacity="0.25"': 'r="96" fill="#e8eaf6" opacity="0.15"',
        '<g fill="#ffd600" opacity="0.25">': '<g fill="#ffd600" opacity="0.5">',
    },
    ("old-delhi", "sunset"): {
        "#ffe0b2": "#6a1b5e", "#fff3e0": "#c62828", "#ffcc80": "#ff8f00",
        "#fff8e1": "#ffcc80",
        "#b03a2e": "#9c2b1e", "#8e2a22": "#7a211a",
        "#d84315": "#bf360c", "#5d1a14": "#4a100c",
        "#2e7d32": "#1b5e20",
    },
    ("old-delhi", "night"): {
        "#ffe0b2": "#060d24", "#fff3e0": "#0d1b3e", "#ffcc80": "#1a237e",
        "#fff8e1": "#e8eaf6",
        "#b03a2e": "#5e1a12", "#8e2a22": "#4a130d",
        "#d84315": "#7a2a12", "#5d1a14": "#380d08",
        "#2e7d32": "#145214",
        "#3e2723": "#241812",
    },
    ("chennai-beach", "sunset"): {
        "#4fc3f7": "#6a1b5e", "#b3e5fc": "#c62828", "#e1f5fe": "#ff8f00",
        "#fffde7": "#ffcc80",
        "#0288d1": "#8e2f16", "#01579b": "#5e1f0e",
        "#81d4fa": "#ffab91",
        "#ffe0b2": "#e8a06a",
        "#2e7d32": "#1b5e20", "#388e3c": "#1b5e20",
    },
    ("chennai-beach", "night"): {
        "#4fc3f7": "#060d24", "#b3e5fc": "#0d1b3e", "#e1f5fe": "#1a237e",
        "#fffde7": "#e8eaf6",
        "#0288d1": "#0a2a5e", "#01579b": "#061a3d",
        "#81d4fa": "#4a6fa5",
        "#ffe0b2": "#8a6d4b",
        "#2e7d32": "#145214", "#388e3c": "#145214",
        "#3e2723": "#241812",
    },
    ("jaipur-pink", "sunset"): {
        "#f8bbd0": "#6a1b5e", "#fce4ec": "#c62828", "#ffcc80": "#ff8f00",
        "#fff8e1": "#ffcc80",
        "#e57373": "#d81b60", "#ef9a9a": "#c2185b",
        "#b71c1c": "#880e4f",
        "#2e7d32": "#1b5e20",
    },
    ("jaipur-pink", "night"): {
        "#f8bbd0": "#060d24", "#fce4ec": "#0d1b3e", "#ffcc80": "#1a237e",
        "#fff8e1": "#e8eaf6",
        "#e57373": "#7a1f3d", "#ef9a9a": "#5e2a3a",
        "#b71c1c": "#4a0e24",
        "#2e7d32": "#145214",
        "#3e2723": "#241812",
    },
}

# Canonical time per route (the base file already is this time).
CANONICAL = {"marine-drive": "sunset", "old-delhi": "day",
             "chennai-beach": "day", "jaipur-pink": "day"}


def main():
    for (route, variant), repl in sorted(VARIANTS.items()):
        src = os.path.join(BASE, f"bg-{route}.svg")
        dst = os.path.join(BASE, f"bg-{route}-{variant}.svg")
        text = open(src, encoding="utf-8").read()
        for old, new in repl.items():
            if old not in text:
                print(f"WARN {route}-{variant}: {old!r} not found in base")
            text = text.replace(old, new)
        # Label the variant in the comment so the file is self-describing.
        text = text.replace(
            f"route background: {route.replace('-', ' ').title()}",
            f"route background: {route.replace('-', ' ').title()} — {variant}",
            1)
        open(dst, "w", encoding="utf-8").write(text)
        print("wrote", dst)


if __name__ == "__main__":
    main()
