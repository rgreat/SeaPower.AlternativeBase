#!/bin/bash
# Copies the shared files of the kit into the mods (src/). The mods are the sibling folders of this repository.
# A file goes only to the mods that use it (the lists below). Alternative Game Interface may be checked out under its repository's
# old name, seapower.smartwindows.
set -e
here="$(cd "$(dirname "$0")/.." && pwd)"; root="$(dirname "$here")"
agi=seapower.alternativegameinterface; [ -d "$root/$agi/src" ] || agi=seapower.smartwindows
awc=seapower.alternativeweaponscontrol; adm=seapower.alternativedamagemodel; ase=seapower.alternativespecialeffects

copy() {   # file, then the mods it goes to
  local f=$1; shift
  for mod in "$@"; do
    [ -d "$root/$mod/src" ] || { echo "skip $mod (no src)"; continue; }
    cp "$here/src/$f" "$root/$mod/src/$f"
    echo "$f -> $mod"
  done
}

for f in TabScroll.cs SettingsShotKit.cs SettingsKit.cs SettingsHub.cs; do copy "$f" $agi $awc $adm $ase; done
for f in StatusHub.cs StatusPanel.cs; do copy "$f" $awc $adm; done   # the state of weapons: the mods that show it
for f in DeckPoints.cs; do copy "$f" $adm $ase; done               # the deck-point core: the mods that place points on the deck
