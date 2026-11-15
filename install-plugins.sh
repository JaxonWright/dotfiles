#!/bin/bash
set -e

PLUGINS=(
  "jankeesvw.time-machine|https://github.com/jankeesvw/omarchy-time-machine.git"
  "crmne.hyprmoncfg|https://github.com/crmne/omarchy-hyprmoncfg.git"
  "io.github.grichard99.omaproton-vpn|https://github.com/grichard99/omaproton-vpn.git"
  "io.github.erikburdett.wavebar|https://github.com/ErikBurdett/omarchy-wavebar.git"
  "njpatel.omabot|https://github.com/njpatel/omabot.git"
  "typecraft.omacast|https://github.com/typecraft-dev/oma-cast.git"
)

echo "==> Installing Omarchy plugins..."
for entry in "${PLUGINS[@]}"; do
  id="${entry%%|*}"
  url="${entry##*|}"
  if omarchy plugin list --json 2>/dev/null | jq -e --arg id "$id" 'any(.[]; .id == $id)' >/dev/null 2>&1; then
    echo "  → $id already installed"
  else
    omarchy plugin add "$url" --enable --yes
    echo "  ✓ $id"
  fi
done

# omacast's CLI lives in the plugin; `omacast install` links it into
# ~/.local/bin and builds the flea-search helper when cargo is present.
# The Alt+Space binding is hypr/.config/hypr/omacast.lua, stowed by init.sh.
omacast_dir="$HOME/.config/omarchy/plugins/typecraft.omacast"
if [ -x "$omacast_dir/bin/omacast" ] && [ ! -e "$HOME/.local/bin/omacast" ]; then
  echo ""
  echo "==> Linking the omacast CLI..."
  "$omacast_dir/bin/omacast" install
  echo "  ✓ omacast CLI linked"
fi

echo ""
echo "==> Rescanning plugins..."
omarchy-shell -q shell rescanPlugins
echo "  ✓ Plugins rescanned"

echo ""
echo "Done."