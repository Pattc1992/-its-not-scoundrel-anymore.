# Spilt Wine — Godot Android rebuild

A clean Godot 4 rebuild targeting an installable Android APK.

## Open
Open this folder (`godot/`) in Godot 4. The initial scene is `scenes/main.tscn`.

## Current development status
The project now contains an early native-Godot gameplay prototype with:
- Portrait 720 × 1280 viewport and touch-sized controls.
- Room / HP header, foe encounter reveal, reward draw, player weapon panel and Break Swing control.
- Randomized enemy count, creature selection, tier, HP and attack values based on the encounter rules currently extracted from Alpha 6.
- Enemy attack / counterattack resolution, weapon durability, scroll bonus effects, bag slot UI, potion and special-card outcomes.
- Room progression and fifth-room treasure milestone handling.

This is **not yet a finished or validated playable build**. It has not been opened in the Godot editor, run on a device, or exported as an APK. Some systems remain partial and must be checked against the complete Alpha 5 / Alpha 6 rules before being treated as authoritative.

## Artwork
The approved card assets are copied under `assets/alpha2/`. The current script uses approved creature-card artwork for enemy buttons. The exact background image supplied separately by the user still needs to be imported into `assets/alpha2/`; do not substitute the old tavern-tabletop image or burgundy texture. The approved transparent green-and-gold interface reference is a layout target and still needs full integration as native transparent UI panels.

## Rules audit

A source-derived rules extraction and targeted Alpha 5 cross-check are recorded in [RULES_AUDIT_ALPHA6.md](RULES_AUDIT_ALPHA6.md). It documents exact encounter/reward probabilities, combat, durability, item effects, inventory and treasure rules, plus known mismatches in the current prototype. This is an audit document, not a claim of gameplay parity.

## Remaining work before a test APK
- Import the exact user-supplied game background and wire it to the scene.
- Rebuild the supplied transparent interface accurately, including card borders, slot geometry, scrolls, durability shield and six bag slots.
- Complete and verify weapon replacement, all potion and special-card interactions, scroll acquisition/consumption, treasure rewards and the full tutorial.
- Audit every gameplay rule and probability against Alpha 5 / Alpha 6, including edge cases and room progression.
- Add the music system and ensure Help / Restart behaviour is complete.
- Run the project in Godot, resolve parser/runtime errors, test touch interaction, configure Android export templates / SDK, export an APK and install-test it.

## Protected source
All development remains on `godot-android`. Alpha 5, Alpha 6 and the original `assets/alpha2/` source library remain untouched.
