#!/bin/sh
# The engine's own check. Pure Swift, no simulator: the four engine files plus the deal.
set -e
cd "$(dirname "$0")/.."
out=$(mktemp -d)
swiftc -O -o "$out/checks" \
  MahjongGPT/Engine/Tiles.swift \
  MahjongGPT/Engine/Hand.swift \
  MahjongGPT/Engine/Scoring.swift \
  MahjongGPT/Engine/Coach.swift \
  MahjongGPT/Engine/Deal.swift \
  MahjongGPT/Engine/Felt.swift \
  MahjongGPT/Engine/Knock.swift \
  Checks/main.swift
"$out/checks"

# An arc's three flags are three numbers. Packed the way an export writes them, 010, the
# path reader takes the run for ten and the arc is never drawn -- which is how the
# speaker lost its soundwaves and nothing said so.
if grep -nE '"[^"]*[0-9] 0[0-9]' MahjongGPT/Views/Icons.swift; then
  echo "FAIL: the glyph above packs an arc's flags; write them 0 1 0"
  exit 1
fi
echo "every arc spells its flags out"

# The privacy manifest has to describe the build that ships. Accounts are the only thing
# that sends anything anywhere, so the switch that turns them on and the file that
# declares what is collected have to agree -- filling a project in and leaving this file
# alone would upload a false privacy declaration, which is the 5.1.1 Apple rejects for.
collects=$(grep -c "NSPrivacyCollectedDataType<" MahjongGPT/PrivacyInfo.xcprivacy || true)
if grep -q 'static let project = ""' MahjongGPT/Engine/Account.swift; then
  if [ "$collects" -gt 0 ]; then
    echo "FAIL: no account is configured, so nothing is collected, but the manifest says it is"
    exit 1
  fi
  echo "accounts are off and the manifest collects nothing"
else
  if [ "$collects" -eq 0 ]; then
    echo "FAIL: an account project is configured but the manifest declares nothing collected"
    exit 1
  fi
  echo "accounts are on and the manifest says what they carry"
fi

# Tiles going down on the table belong to the deal, not to one button. Every way into a
# new hand goes through reset(), and a restored game is the one case that deals nothing
# -- so the sound has to sit in reset() and be hushed for the restore, or the table goes
# quiet again at a new match and nobody notices until they hear the silence.
if ! grep -q 'if sounding { Sound.wash' MahjongGPT/Engine/Table.swift; then
  echo "FAIL: the deal is silent -- reset() no longer plays the tiles going down"
  exit 1
fi
if ! grep -q 'reset(sounding: false)' MahjongGPT/Engine/Table.swift; then
  echo "FAIL: a restored game would wash its tiles as though it were being dealt"
  exit 1
fi
if grep -q 'Sound.wash(); table.nextHand()' MahjongGPT/Views/TableView.swift; then
  echo "FAIL: Next hand washes on its own as well as through the deal -- doubled"
  exit 1
fi
echo "the deal sounds once, and a restored game does not"

# start() is what builds the buffers, so nothing may read one before start() has run.
# Unwrapping first is a deadlock that makes no noise and raises no error: the first
# clack finds nil, returns before starting the engine, and so does every clack after it.
# The whole table goes mute and nothing says so.
if grep -q 'guard level > 0, let buffer' MahjongGPT/Engine/Sound.swift; then
  echo "FAIL: a buffer is read before start() builds it -- the table will be silent"
  exit 1
fi
if ! grep -q 'guard let buffer = pick()' MahjongGPT/Engine/Sound.swift; then
  echo "FAIL: play() no longer picks its buffer up after start()"
  exit 1
fi
echo "the engine starts before a tile is reached for"
