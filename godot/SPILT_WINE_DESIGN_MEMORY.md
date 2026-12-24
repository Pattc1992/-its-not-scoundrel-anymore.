# Spilt Wine — design memory transfer

This document transfers established project decisions into the Godot rebuild. It is not a substitute for a full rules audit of the previous builds.

## Product direction
- Project title: **Spilt Wine**.
- End goal: installable Android APK.
- Mobile-first, portrait layout, touch interactions.
- Godot 4 is the selected engine for the rebuild.
- New implementation is built from scratch; old Gemini HTML is a reference for established rules and behaviour only, not the new UI or architecture.
- Keep the rebuild on the separate `godot-android` branch. Do not overwrite Alpha 5, Alpha 6, or the existing asset library.

## Visual direction
- Gothic, dark-fantasy presentation.
- Green-and-gold UI treatment.
- Worn burgundy velvet and the tavern tabletop with spilled wine are approved environmental artwork.
- Use the approved custom creature, weapon, potion, special-card and scroll artwork.
- These are game entities/cards, not standard playing cards. Do not bring back suits, ranks, or standard Jack/Queen/King playing-card art.
- Keep the existing green-and-gold player/reward deck back and black/silver skull enemy deck back unchanged.
- Creature art is the final no-printed-HP version. Render current HP dynamically in the game.
- Use a clean, bold, readable sans-serif interface font. The image files named as font character sheets are visual references, not installable font files.
- Do not substitute generic artwork, SVG stand-ins, sprite sheets, or collage art for the approved individual assets.
- Keep original asset files intact.

## Interface and interaction constraints
- Portrait, phone-first layout with usable touch targets.
- Keep Help, Music, and Restart controls.
- Remove the difficulty selector from the base game.
- Tutorial presentation must stay simple, restrained, and unflashy; do not add elaborate tutorial animation.
- Dynamic gameplay values must remain live text, not baked into images.

## Known gameplay progression constraints
- Base game is the current scope.
- Complete 20 rooms to unlock Ruthless.
- Ruthless mode rules are deferred and are not to be invented in this rebuild stage.
- Preserve the established combat, enemy behaviour, damage, weapon durability, counterattacks, rooms, treasure, rewards, inventory/bag and scroll ability interactions.
- The bag/inventory has six slots.
- The three named royal scrolls are Scroll of the Pierce, Scroll of the Lifebringer, and Scroll of the Executioner. Preserve their existing effects; verify exact effect rules from the previous implementation before coding them.

## Rules fidelity
The prior Alpha 5/Alpha 6 builds are references for rule extraction only. Before implementing a mechanic, inspect the source and record its exact current rule, edge cases and interaction sequence in a dedicated rules specification. Where the prior source is ambiguous, flag it for user confirmation instead of guessing.

## Import inventory
All image files listed in `assets/alpha2/asset-manifest.json` are copied into `godot/assets/alpha2/`, preserving their relative paths. This includes:
- Weapons, potions, royal scrolls and special cards.
- Thirteen individual creature images.
- Player and enemy deck backs.
- Spilled-wine tabletop and burgundy velvet environment textures.
- UI controls and green/gold layout reference images.
- Typography character-sheet reference images (reference only, not font files).

## Validation status
This branch currently contains a Godot project scaffold and local asset import. It has not yet been opened in the Godot editor, run on an Android device, or exported as an APK. Do not describe it as playable or APK-ready until those checks have actually passed.
