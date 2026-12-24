# Spilt Wine — Alpha 6 rules audit (source-derived)

This document records mechanics read directly from `Alpha6_Spilt_Wine_Playable_Visual_Test.html`. It is an extraction aid, not a claim that the Godot implementation is complete. Preserve the Alpha 6 file unchanged. Where the source is ambiguous or the current Godot port differs, the discrepancy is called out instead of silently normalised.

## Initial state
- Room 1; HP 50; max HP 50.
- Phase `step1`; no enemies, room items, vault rewards or active weapon.
- Two dedicated weapon bag slots and four dedicated item bag slots.
- Royal slots J, Q, K empty; no armed royal; potion-use flag false.
- Tutorial index resets to zero and tutorial opens on a new game.

## Encounter generation
- Room 1: exactly one easy enemy, HP/attack random integer 2–5.
- Room 2: exactly two easy enemies, each HP/attack random integer 2–6.
- Rooms 3–20: random integer 1–3 enemies.
- Each enemy independently gets a random suit: spade or club with equal probability.
- Enemy creature artwork is selected randomly from the approved creature-art list.
- Easy enemy HP and attack are equal, random integer 2–6.
- Medium enemy HP and attack are equal, random integer 7–11.
- Difficulty: rooms 1–5 always easy; room 20 always medium; rooms 6–19 have medium probability (room − 5) / 15, otherwise easy.
- Medium spades have IRON; medium clubs have BRUTAL. Easy enemies have no trait.
- After drawing foes, phase advances from `step1` to `step2`.

## Player reward draw
- Room 1: one starter weapon with value 6–8 inclusive.
- Rooms 2–20 use one roll from 0–100:
  - <30: weapon; value 4 + min(3, floor(room / 8)) through 10 inclusive.
  - 30–<60: potion; value 5–11 inclusive.
  - 60–<70: Mystery card.
  - 70–<76: Red Ace.
  - 76–<82: Joker.
  - 82–100: no reward.
- Drawing the player card moves phase to `combat`.
- Weapon durability is clamp(round(value / 2) + 1, 2, 6).
- Potion values are generated independently of their artwork; potion art is selected randomly from the approved potion-art list.
- Royal scrolls are generated as one of J/Q/K, with one of the four suits. Names/effects: J Scroll of the Pierce (+4 damage and ignores IRON); Q Scroll of the Lifebringer (+6 HP); K Scroll of the Executioner (+8 damage).

## Combat
- Combat only resolves when phase is `combat` and the selected enemy ID exists.
- Base attack is 2 unarmed, otherwise active weapon base value.
- Break Swing can be armed only when an active weapon has durability 1. It uses the weapon's base value and destroys it.
- An armed royal is consumed on the next attack:
  - J adds 4 damage and bypasses IRON armour.
  - Q heals 6 HP, capped at max HP.
  - K adds 8 damage.
- IRON reduces incoming raw damage by 2, minimum 1, unless J Pierce is active.
- Every normal weapon attack reduces durability by 1; at zero it is destroyed.
- If the enemy survives the hit, it counterattacks for its attack value. BRUTAL adds 2 counterattack damage once the enemy's current HP is below half its max HP.
- If the enemy dies, it is removed and increments kills-this-room; no counterattack is made.
- Player HP at or below zero becomes zero and phase becomes `gameover`.
- When weapon shatters, the source opens a post-break picker if spare weapons exist, allowing a spare to equip or the player to stay unarmed.
- Kill threshold: 1 enemy when initial encounter size is 1; otherwise 2 kills. Emptying the enemy list also clears the room.

## Item effects and inventory
- Weapon acquisition: if no active weapon, equip immediately. A stronger weapon replaces the active weapon and moves the old one to a free weapon-bag slot. If both spare slots are full, a picker lets the player choose which of the old active or two spares to discard. Equal/weaker weapons go to a free spare slot; if full, a picker offers replacement or leaving the new weapon behind.
- Potion: bag potions may always be used; a room potion may be used only once per room; vault potions may be used regardless of the room potion limit. Healing is capped at max HP. If the room potion limit has been reached, a room potion is stashed in a free item slot or remains if the bag is full.
- Red Ace: +10 HP, capped at max HP.
- Joker: max HP becomes at least 60 and current HP becomes min(60, HP + 10).
- Mystery: 50% chance of +7 HP capped at max HP; otherwise −4 HP, minimum 1.
- Royal scroll claimed from vault is stored in its corresponding J/Q/K slot.
- Bag composition is exactly 2 weapon slots + 4 item slots.

## Room progression and treasure
- When room clears, leftover room items are transferred to the first free matching bag slot; excess items are dropped.
- The cleared room number is recorded, then room increments.
- After rooms 5, 10, 15 and 20, the game enters a vault/treasure phase rather than a normal next room.
- Vault rewards are exactly one weapon, one potion and one random royal scroll:
  - weapon value 6 + min(3, floor(milestoneRoom / 10)) through 11 inclusive;
  - potion value 7–13 inclusive;
  - royal rank uniformly selected from J/Q/K.
- In vault, potion can be used regardless of the once-per-room potion limit. Claimed royal scroll occupies its rank slot. The player can leave the vault; source leaves room number already incremented.
- Vault dialogue is milestone-specific (rooms 5, 10, 15, 20); retain source text when implementing.

## Required UI/flow behaviour evidenced in source
- New game resets state and opens the simple step-by-step tutorial.
- Tutorial is restrained and should remain unflashy; no animations or transitions in the rebuild.
- Keep Help, Music, Restart controls.
- The source has weapon replacement and post-break pickers; these are functional interactions, not optional decoration.
- Keep all dynamic health, attack, durability and counter values rendered by the game, not baked into artwork.

## Known gaps and port discrepancies to resolve before claiming parity
- Alpha 6 source uses an explicit player draw step (`step1` foes, `step2` player reward, then combat). The current Godot prototype uses different phase labels and its first encounter flow is not yet proven equivalent.
- Current Godot prototype's Room 1 enemy generator uses 2–5, but its reward flow currently equips a weapon directly rather than presenting the drawn starter card for player interaction.
- Current Godot prototype currently does not reproduce the full vault reward selection/claim flow; it auto-adds rewards to bag slots and can silently lose overflow.
- Current Godot prototype currently lacks the full weapon replacement picker and post-break picker interactions.
- Current Godot prototype's enemy generator, card generator and special-card handling must be checked field-by-field against the source; its current enemy artwork names and asset paths are not proven to match the Alpha 6 `CREATURE_ART` and asset manifest.
- Current Godot prototype's Joker and treasure handling must not be treated as authoritative until compared to source; in particular Joker is max HP at least 60 and current HP min(60, HP + 10).
- The exact user-approved tavern-scene background and transparent finished UI reference are not in the 54-entry Alpha2 manifest. The manifest's `tavern-tabletop-spilled-wine.webp` and burgundy velvet texture are explicitly not substitutes for the separately approved background. Import the exact approved image(s) before visual sign-off.
- Alpha 5 has not yet been audited against this Alpha 6 extraction. Any conflict must be surfaced and resolved rather than guessed.

## Validation status
- Source inspected: Alpha 6 HTML (repository source, unchanged).
- This rules extraction is not a test report.
- Godot is not installed in the current execution environment, so this project has not been parsed or run here.
- No Android APK has been exported or installed.

## Alpha 5 cross-check
A targeted comparison of the core generator and progression functions in `Alpha5_Spilt_Wine_Gothic_Overhaul.html` against Alpha 6 confirms the same:
- Initial player values and 2-weapon / 4-item bag structure.
- Room 1 and Room 2 encounter counts and value ranges.
- Random 1–3 encounters from Room 3 onward.
- Easy/medium room-scaling probability.
- Player reward probabilities and value ranges.
- Weapon durability formula.
- Kill threshold, IRON/BRUTAL traits, combat resolution and royal numeric effects.
- Fifth-room vault milestones and reward value ranges.

The visible evolution between these versions includes the bespoke creature-art data in Alpha 6 and the explicit royal-scroll naming used in the current approved design. Alpha 5's royal metadata still uses the older Jack/Queen/King labels, while Alpha 6 names them Scroll of the Pierce, Scroll of the Lifebringer and Scroll of the Executioner. The rebuild must use the approved scroll names, not revert to old court-card labels. This comparison is targeted to the mechanics listed above, not a full line-by-line audit of every UI callback.
