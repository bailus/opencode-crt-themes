# OpenCode CRT themes

Retro CRT themes for the [OpenCode](https://opencode.ai) terminal UI.

| Theme | Main colour |
| --- | --- |
| `crt-green` | `#33ff00` |
| `crt-amber` | `#ffb000` |
| `crt-gray` | `#bbbbbb` |
| `crt-blue` | `#0099ff` |
| `crt-red` | `#ff2222` |

All of them are always dark, even when OpenCode is in light mode: old CRTs
didn't have one.

Backgrounds and main text use exactly the same colours as
[CRT Themes](https://github.com/krueger71/crt-themes) for VS Code: the
main colour on `#111111`.

## Screenshots

| `crt-green` | `crt-amber` |
| --- | --- |
| ![OpenCode with the crt-green theme](screenshots/crt-green.png) | ![OpenCode with the crt-amber theme](screenshots/crt-amber.png) |

| `crt-gray` | `crt-blue` |
| --- | --- |
| ![OpenCode with the crt-gray theme](screenshots/crt-gray.png) | ![OpenCode with the crt-blue theme](screenshots/crt-blue.png) |

| `crt-red` |
| --- |
| ![OpenCode with the crt-red theme](screenshots/crt-red.png) |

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

- Unlike the originals, these are not single-colour: `matrix`'s accents are
  kept so that syntax highlighting stays useful.
- Accents too close to a theme's main colour are replaced: with green in
  `crt-amber` and `crt-blue`, and with magenta in `crt-red`.
- Added and removed lines in diffs are green and red in every theme.

To adjust a theme, edit the named colours in `defs` at the top of its file.

Tested with OpenCode 2.6.7.

## Licence

[MIT](LICENSE).

These themes are based on [OpenCode](https://github.com/anomalyco/opencode)'s
built-in `matrix` theme, with its green replaced by the hues from
[CRT Themes](https://github.com/krueger71/crt-themes) for VS Code. 
`matrix` and CRT Themes are also under the MIT License. Their notices are in
[THIRD-PARTY-NOTICES](THIRD-PARTY-NOTICES).
