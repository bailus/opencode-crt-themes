#!/usr/bin/env bash
# Take a screenshot of each theme in a sample OpenCode session.
#
# Usage: take.sh [--menus DIR] [THEME...]
#   THEME        Theme to capture, such as crt-amber. Defaults to all of them.
#   --menus DIR  Also save a picture of the command menu for each theme in DIR.
#
# Everything runs in a temporary home directory on a virtual display, with a fake
# local model, so your own OpenCode settings and sessions aren't touched.
set -euo pipefail

here=$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)
repo=$(cd "$here/../.." && pwd)

menus=
if [[ ${1:-} == --menus ]]; then
  mkdir -p "${2:?--menus needs a directory}"
  menus=$(cd "$2" && pwd)
  shift 2
fi

for command in opencode node python3 git Xvfb xterm import fc-list; do
  command -v "$command" >/dev/null || { echo "Missing command: $command" >&2; exit 1; }
done
[[ -n $(fc-list 'DejaVu Sans Mono') ]] || { echo "Missing font: DejaVu Sans Mono" >&2; exit 1; }
opencode=$(command -v opencode)

themes=("$@")
if [[ ${#themes[@]} -eq 0 ]]; then
  for file in "$repo"/themes/*.json; do themes+=("$(basename "$file" .json)"); done
fi
for theme in "${themes[@]}"; do
  [[ -f $repo/themes/$theme.json ]] || { echo "No such theme: $theme" >&2; exit 1; }
done

work=
pids=()
cleanup() {
  for pid in "${pids[@]}"; do kill "$pid" 2>/dev/null || true; done
  for pid in "${pids[@]}"; do wait "$pid" 2>/dev/null || true; done
  pids=()
  if [[ -n $work ]]; then rm -rf "$work"; fi
  work=
}
trap cleanup EXIT
trap 'exit 130' INT TERM

wait_for() { # file, seconds
  for ((i = 0; i < $2 * 10; i++)); do
    [[ -s $1 || ( -e $1 && $1 == */done ) ]] && return
    sleep 0.1
  done
  echo "Timed out waiting for $(basename "$1")" >&2
  return 1
}

# Create the sample project: ~/demo, on branch main, always with the same commit.
create_demo() { # home
  cp -r "$here/demo" "$1/demo"
  (
    cd "$1/demo"
    export HOME=$1 GIT_CONFIG_NOSYSTEM=1
    export GIT_AUTHOR_NAME=Demo GIT_AUTHOR_EMAIL=demo@example.com GIT_AUTHOR_DATE='2026-01-01T00:00:00Z'
    export GIT_COMMITTER_NAME=Demo GIT_COMMITTER_EMAIL=demo@example.com GIT_COMMITTER_DATE='2026-01-01T00:00:00Z'
    git init -q -b main
    git add .
    git commit -q -m 'Add greet'
  )
}

take() { # theme
  local theme=$1 home config
  work=$(mktemp -d)
  home=$work/home
  config=$home/.config/opencode
  mkdir -p "$config/themes"
  cp "$repo/themes/$theme.json" "$config/themes/"
  create_demo "$home"

  node "$here/model.mjs" "$work" &
  pids+=($!)
  Xvfb -displayfd 3 -screen 0 900x893x24 3>"$work/display" >/dev/null 2>&1 &
  pids+=($!)
  wait_for "$work/port" 10
  wait_for "$work/display" 10
  export DISPLAY=:$(<"$work/display")

  cat >"$config/opencode.json" <<JSON
{
  "\$schema": "https://opencode.ai/config.json",
  "model": "demo/demo",
  "providers": {
    "demo": {
      "name": "Demo",
      "package": "@opencode/ai/providers/openai-compatible",
      "settings": { "baseURL": "http://127.0.0.1:$(<"$work/port")/v1", "apiKey": "demo" },
      "models": {
        "demo": {
          "name": "Demo model",
          "capabilities": { "tools": true, "input": ["text"], "output": ["text"] },
          "limit": { "context": 100000, "output": 8000 }
        }
      }
    }
  }
}
JSON
  cat >"$config/cli.json" <<JSON
{
  "\$schema": "https://opencode.ai/v2/cli.json",
  "theme": { "name": "$theme" },
  "animations": false,
  "cursor": { "style": "block", "blinking": false },
  "tabs": { "mode": "off" },
  "session": { "sidebar": "hide", "tps": false, "thinking": "hide" },
  "highlights": false,
  "terminal": { "title": false }
}
JSON

  # 100x47 cells of 9x19 pixels fill the 900x893 display exactly.
  (
    cd "$home/demo"
    exec env -i HOME="$home" PATH=/usr/local/bin:/usr/bin:/bin DISPLAY="$DISPLAY" LANG=C.UTF-8 COLORTERM=truecolor \
      xterm -b 0 -bw 0 +sb -fa 'DejaVu Sans Mono' -fs 11 -geometry 100x47+0+0 \
      -e "$opencode" --standalone --prompt 'Let greet take an optional greeting'
  ) &
  pids+=($!)

  wait_for "$work/done" 60
  sleep 3 # let the reply finish rendering
  python3 "$here/input.py" expand
  sleep 2
  mkdir -p "$repo/screenshots"
  import -window root "$repo/screenshots/$theme.png"
  echo "screenshots/$theme.png"
  if [[ -n $menus ]]; then
    python3 "$here/input.py" menu
    sleep 1
    import -window root "$menus/$theme.png"
    echo "$menus/$theme.png"
  fi
  cleanup
}

for theme in "${themes[@]}"; do take "$theme"; done
