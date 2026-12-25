# OpenCode CRT themes

Retro CRT themes for the [OpenCode](https://opencode.ai) terminal UI.

## Screenshots

| `crt-green` | `crt-amber` |
| --- | --- |
| ![OpenCode with the crt-green theme](screenshots/crt-green.png) | ![OpenCode with the crt-amber theme](screenshots/crt-amber.png) |

| `crt-gray` | `crt-blue` |
| --- | --- |
| ![OpenCode with the crt-gray theme](screenshots/crt-gray.png) | ![OpenCode with the crt-blue theme](screenshots/crt-blue.png) |

| `crt-red` | `crt-light` |
| --- | --- |
| ![OpenCode with the crt-red theme](screenshots/crt-red.png) | ![OpenCode with the crt-light theme](screenshots/crt-light.png) |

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
    "name": "crt-amber"
  }
}
```

If the themes aren't listed, restart OpenCode.

## Design

- Each theme uses a single hue. Every other colour is the main colour with a
  different lightness or saturation.
- Emphasis comes from lightness: headings, bold text, and function and variable
  names are paler than the main colour, which strings and URLs use. Keywords and
  secondary text are dimmer. In `crt-light` this is reversed: emphasised text is
  the darkest.
- Added lines in diffs have a stronger background than removed ones, and errors
  use the same shade as headings instead of red.

To adjust a theme, edit the hex values under `hue` at the end of its file. The
rest of the file refers to them by name, such as `$hue.extra.400`, and is the
same in every theme. The names are also the same in every theme:

| Scale | Colours |
| --- | --- |
| `phosphor` | The main colour (`400`) and shades of it, for accents and interactive items |
| `screen` | Text (`100` to `300`) down to the page background (`900`) |
| `panel` | A copy of `screen` for panels, with the page background as `600` |
| `extra` | Colours for particular purposes, listed below |

| `extra` step | Used for |
| --- | --- |
| `100` | Function and variable names, emphasis, link text, warnings, successes, added lines |
| `200` | Headings, bold text, errors, highlights in added lines |
| `300` | Numbers, types, operators, inline code, list markers, information, highlights in removed lines |
| `400` | Keywords |
| `500` | Nothing: a copy of `400`, as OpenCode requires all nine steps |
| `600` | Borders |
| `700` | Background of added lines |
| `800` | Background of removed lines |
| `900` | Background of unchanged lines in diffs |

The `panel` scale gives the input box the same background as the page: OpenCode
draws the box in the colour one step before the panels' own (`600` rather than
`700`).

Tested with OpenCode 2.6.7.

## Licence

[MIT](LICENSE).

These themes are based on [OpenCode](https://github.com/anomalyco/opencode)'s
built-in `matrix` theme, with its colours replaced by shades of those in
[CRT Themes](https://github.com/krueger71/crt-themes) for VS Code. 
`matrix` and CRT Themes are also under the MIT License. Their notices are in
[THIRD-PARTY-NOTICES](THIRD-PARTY-NOTICES).
