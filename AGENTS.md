# Agent instructions

This repo contains CRT-style themes for OpenCode. Each file in `themes/` has a
matching screenshot in `screenshots/`, which the README shows.

## When you change a theme

Always retake the screenshots of the themes you changed, in the same piece of
work:

1. Edit the files in `themes/`.
2. Take new screenshots (see below).
3. Look at every new screenshot, and at the command menu. Check that all text is
   readable and that no colour is outside the theme's hue.
4. Update the README if it no longer matches the themes.

When you add a theme, add its screenshot to the README. When you remove or
rename one, do the same to its screenshot and README entry.

## Colours

- Write hex values only under `hue`. Everything in `base` refers to them by name
  (`$hue.<scale>.<step>`) or is `transparent`.
- `base` is identical in every theme. If you change it, change it in all of them.
- Every theme has the same scales: `phosphor`, `screen`, `panel` and `extra`. The
  README lists what each is for. Don't name a scale after a colour.
- OpenCode requires all nine steps in a scale, and uses some of them directly, so
  don't reorder the steps.

Check the first two rules with this script, which prints nothing if they hold:

```sh
python3 - themes/*.json <<'EOF'
import json, sys
bases = {f: json.dumps(json.load(open(f))["base"]) for f in sys.argv[1:]}
for f, base in bases.items():
    if "#" in base: print(f, "has a hex value in base")
if len(set(bases.values())) > 1: print("base differs between themes")
EOF
```

## Taking screenshots

```sh
scripts/screenshots/take.sh                       # all themes
scripts/screenshots/take.sh crt-amber crt-light   # only these themes
scripts/screenshots/take.sh --menus /tmp/menus    # also save the command menus
```

This overwrites `screenshots/<theme>.png`. It takes about 10 seconds per theme.
The menu pictures are only for checking, so don't add them to the repo.

It needs Linux with `opencode`, `node`, `python3`, `git`, `Xvfb`, `xterm`,
ImageMagick's `import`, the libXtst library and the DejaVu Sans Mono font. On
Debian, everything except OpenCode comes from:

```sh
sudo apt install nodejs python3 git xvfb xterm imagemagick libxtst6 fontconfig fonts-dejavu-mono
```

Ask the user before installing anything.

Don't take screenshots by hand or in your own OpenCode session: they wouldn't
match the others, and could show private information. The script uses a temporary
home directory, a virtual display and a fake local model, so it doesn't touch the
user's settings or sessions and makes no requests to a real model.

Between two runs with the same OpenCode version, only the reply time (such as
"127ms") should differ. If the layout has changed, OpenCode has probably changed:
retake all the screenshots so that they match, and update the version in the
README.

## The sample project

The script recreates the sample project from scratch for every screenshot, so
there is nothing to set up. To keep it identical, don't change these files unless
asked to. If you do, retake all the screenshots.

| File in `scripts/screenshots/` | Purpose |
| --- | --- |
| `demo/` | The project's files, copied to `~/demo` in the temporary home |
| `model.mjs` | The fake model: its tool calls, code edit and final reply |
| `input.py` | Expands the edit in the conversation and opens the menu |
| `take.sh` | Creates the project and settings, runs OpenCode and saves the pictures |

The project is a Git repo on branch `main`, with one commit that has a fixed
author and date. The prompt is always "Let greet take an optional greeting", in a
terminal of 100x47 cells (900x893 pixels).

If a run times out or the picture is wrong, look at `model.mjs` first: a new
OpenCode version may have renamed the `read` or `edit` tools or their parameters.
`input.py` clicks at a fixed position, so it needs updating if the "1 edit, 1
read" line moves.

## Installed themes

OpenCode uses the copies in `~/.config/opencode/themes/`, not the files in this
repo. Changing a theme here has no effect there until it is copied, as described
in the README.
