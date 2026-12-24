# Spilt Wine — Godot rebuild memory and acceptance specification

This is the authoritative transfer of the user's established design decisions into the clean Godot rebuild. It records requirements; it does not claim that every feature has been implemented.

## Product and delivery
- Game title everywhere: **Spilt Wine**.
- End goal: a directly installable Android APK.
- Engine: Godot 4.
- Portrait, mobile-first layout with proper touch input and touch-sized controls.
- Rebuild the implementation from scratch. Alpha 5 and Alpha 6 are references for extracting existing rules and interactions, not code/UI to inherit.
- Work only on the separate `godot-android` branch. Do not overwrite Alpha 5, Alpha 6, the original asset library, or protected branches.
- Preserve all approved artwork as individual source files.

## Start and progression flow
- The base game has no difficulty selector. Do not add one to the opening screen or gameplay UI.
- Launch directly into the gameplay experience; the tutorial follows as the simple introductory guidance, then the main 20-room dungeon run.
- Completing all 20 rooms unlocks the later **Ruthless** mode.
- Ruthless is not part of the initial base-game implementation. Do not invent or implement Ruthless rules until the user specifies them.
- Keep the game title consistently as Spilt Wine in menus, screens, labels and project presentation.

## Visual direction
- Gothic dark-fantasy atmosphere with the approved green-and-gold UI language.
- Use the approved background artwork supplied in the image assets as the game's background. Preserve that artwork; do not replace it with an invented table surface or alternate texture.
- Preserve the approved card borders and card-slot treatments.
- Use the approved individual creature, weapon, potion, special-card and royal-scroll artwork. Cards are bespoke game entities, not standard playing cards.
- Never restore standard playing-card suits/ranks or generic Jack/Queen/King playing-card art.
- Keep the existing green-and-gold player/reward deck back and black/silver skull enemy deck back exactly as approved; do not redesign them.
- Creature artwork is the final version without baked-in HP. Current HP must be drawn dynamically by the game.
- All other changing values (damage, durability, health, counters and similar gameplay values) must be live UI data, not baked into artwork.
- Use a clean, bold, readable sans-serif interface font. The character-sheet images are visual references only, not installable font files.
- Do not substitute generic artwork, SVG stand-ins, sprite sheets, collages or placeholder art for the approved individual assets.
- Keep all original artwork files intact.

## Interface and interaction requirements
- Keep the **Help**, **Music toggle**, and **Restart** controls.
- No difficulty selector in the base game.
- Retain the approved borders, card slots, card presentation and dynamic gameplay-value display.
- Touch interactions must work reliably on Android.
- **No animations or animated transitions.** The user accepted the approved visual/UI direction except for animation; do not add animations, flashy effects, animated card movement or transitions.
- The tutorial must remain simple, restrained and unflashy. Do not redesign it with elaborate effects or animations.
- Do not reintroduce the old Scoundrel interface or old playing-card conventions.

## Gameplay systems to preserve
The old builds are the source of truth for exact mechanics. Rebuild these systems cleanly in Godot:
- Room/dungeon progression and the 20-room base run.
- Enemy deck, enemy encounters and enemy behaviour.
- Enemy encounters must produce randomized outcomes rather than a fixed, repeated sequence. Randomize encounter selection/outcomes within the established game rules; inspect Alpha 5/Alpha 6 for the exact draw order, eligible enemies, count ranges, probabilities and room-scaling rules before implementation. Do not invent balancing values or randomization rules where the source builds do not specify them.
- Combat interactions, player/enemy health, attack/damage resolution and counterattacks.
- Weapons, equipped weapon handling and durability.
- Potions, healing and their individual effects.
- Treasure and reward handling.
- Six-slot bag/inventory.
- Special cards and all established interactions.
- The three named royal scrolls:
  - Scroll of the Pierce
  - Scroll of the Lifebringer
  - Scroll of the Executioner
- Help/tutorial, music toggle and restart behaviour.

Do not rebalance, add, remove or reinterpret mechanics while transferring them. Inspect Alpha 5/Alpha 6 and record exact values, triggers, order of operations, edge cases and UI interactions in a separate rules specification before implementing each system. If source builds conflict or a rule is unclear, flag it for the user instead of guessing.

## Asset import
All 59 files listed in the source `assets/alpha2/asset-manifest.json` were copied into `godot/assets/alpha2/` with relative paths preserved. The original source library remains in place. This includes:
- Individual weapon and potion cards.
- Three royal scroll cards and special cards.
- Thirteen individual creature artworks.
- Player and enemy deck backs.
- Approved game background artwork and other environment/reference images.
- UI icons and layout/reference images.
- Typography character-sheet reference images.

## Implementation and validation rules
- Keep game logic, presentation and data definitions separated in the new Godot project.
- Build reusable card/entity scenes and data-driven definitions; don't encode game rules inside artwork.
- No animations.
- Do not call the project playable until it has been opened and run in Godot and tested on an Android device.
- Do not call an APK ready until an actual APK has been exported and installed/tested.
- Distinguish clearly between scaffolded, implemented, syntax-checked, editor-tested, device-tested and user-approved work.

## Current status
The current branch has a Godot project scaffold, a minimal static startup scene, and the 59 approved asset files imported locally. The design memory is recorded here. Gameplay systems, the finished interface, tutorial flow, Android export configuration and device testing are still outstanding.
