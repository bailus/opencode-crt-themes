# OpenCode CRT themes

Retro CRT themes for the [OpenCode](https://opencode.ai) terminal UI. They are
based on OpenCode's built-in `matrix` theme, with its green replaced by the
hues from [CRT Themes](https://github.com/krueger71/crt-themes) for VS Code.

| Theme | Main colour | Modes |
| --- | --- | --- |
| `crt-green` | `#33ff00` | dark and light |
| `crt-amber` | `#ffb000` | dark and light |
| `crt-gray` | `#bbbbbb` | dark and light |
| `crt-blue` | `#0099ff` | dark and light |
| `crt-red` | `#ff2222` | dark and light |
| `crt-64` | `#6c5eb5` on `#352879` | always dark |
| `crt-paper` | `#0f0f0f` on `#f0f0f0` | always light |

Some shades are adjusted for contrast, mostly in light mode. In `crt-64` the
original purple is too dim for text, so it is lightened to `#b2a8ff`.

## Install

From this directory, copy the themes to OpenCode's global theme directory:

```sh
mkdir -p ~/.config/opencode/themes
cp themes/*.json ~/.config/opencode/themes/
```

To install them for one project only, copy them to `.opencode/themes/` in that
project instead.

## Use

In OpenCode, press `Ctrl+P`, choose **Open settings**, then **Theme**. Or set
the theme in `~/.config/opencode/cli.json`:

```json
{
  "theme": {
    "name": "crt-amber",
    "mode": "dark"
  }
}
```

If the themes aren't listed, restart OpenCode.

## Design

- Unlike the originals, these are not single-colour: `matrix`'s accents are
  kept so that syntax highlighting stays useful.
- Accents too close to a theme's main colour are replaced: with green in
  `crt-amber`, `crt-blue` and `crt-64`, and with magenta in `crt-red`.
- Added and removed lines in diffs are green and red in every theme.

To adjust a theme, edit the named colours in `defs` at the top of its file.

Tested with OpenCode 2.6.7.

## Licence

Copyright (C) 2026 Sam

This program is free software: you can redistribute it and/or modify it under
the terms of the GNU General Public License as published by the Free Software
Foundation, either version 3 of the License, or (at your option) any later
version. It comes with no warranty. See [LICENSE](LICENSE).

`matrix` and CRT Themes are both under the MIT License. Their notices are in
[THIRD-PARTY-NOTICES](THIRD-PARTY-NOTICES).
