# Scoundrel — Alpha 2 Development Blueprint

## Purpose
Evolve the existing Spilt Wine Edition into a polished, mobile-first gothic card dungeon game while preserving its established rules and interactions.

## Protected baseline
- Development branch: `alpha-2-development`
- Protected reference branch: `main`
- Current source: `Alpha5_Spilt_Wine_Gothic_Overhaul.html`
- Alpha 5 / main must not be overwritten by experimental work.
- All changes must be incremental and independently reviewable.

## Technical decision
Do not migrate to Phaser 3 as part of the initial visual pass. The current deliverable is a single-file HTML game. First audit and stabilize its existing rendering, interaction and state logic. A Phaser migration is a separate architectural proposal requiring a feature-parity plan and user approval.

## Visual direction
An ancient, cursed card game discovered in an abandoned gothic castle:
- Deep, worn burgundy velvet table surface.
- Antique parchment cards with aged edges and ornate metalwork.
- Gothic display typography with readable body text.
- Rich, legible dark-fantasy card illustrations.
- Mobile-first layout and touch targets.

## Specialist workstreams
1. Typography: display/body font pairing, hierarchy, mobile legibility.
2. Environment: velvet texture, lighting, shadows and atmosphere.
3. Card construction: frames, parchment, backs, consistent card geometry.
4. Artwork: enemies, weapons, potions, royals and specialist cards.
5. Integration / QA: preserve mechanics, resolve conflicts, test interactions and performance.

These are coordinated specialist workstreams, not independent background agents. Each contribution must have a bounded scope and reviewable deliverable.

## Alpha 2 sequence
1. Typography prototype (CSS-only; first implementation).
2. Environment treatment.
3. Card frame and back system.
4. Card artwork integration.
5. Integrated regression and mobile testing.

## Engineering rules
- Do not rewrite whole files for small changes.
- Keep gameplay logic unchanged during visual-only stages.
- Record exact files and selectors/functions changed.
- Run syntax checks after JavaScript edits.
- Test in a real browser on a mobile viewport before calling a build playable.
- Clearly distinguish implemented, syntax-checked, browser-tested and user-approved work.
- Prefer external assets and modular files when the architecture is ready; avoid premature migration.
- No feature is merged into the protected baseline without explicit approval.

## Acceptance criteria
- Existing game starts and remains playable.
- Existing combat, inventory, specialist cards, room progression and rewards remain intact.
- Typography is visibly different and remains readable at phone size.
- No overflow, clipped controls or blocked touch interactions.
- Visual changes do not cause measurable, unacceptable mobile performance regressions.

## Implementation record — Alpha 2

### Completed visual work
- Typography uses Cinzel for display headings and Source Serif 4 for readable interface text, with local fallback fonts.
- The environment treatment layers burgundy gradients, velvet-like texture, highlights and vignette effects.
- Card construction adds parchment shading, worn edges, layered card backs and gold detailing.
- Specialist cards have distinct Joker, Red Ace and Mystery illustrations.
- Enemy cards use a compact embedded 3×3 WebP atlas for nine creature portraits. The atlas remains inside the HTML so the game can still be distributed as a single file.
- Weapon cards use three visual grades based on their existing printed damage value; potion cards use a more detailed shaded healing-vial illustration.
- Court-card art continues to use standard J/Q/K playing-card artwork from Wikimedia Commons, with a local text fallback if those images cannot load.

### Validation and remaining checks
- GitHub Actions extracts the embedded JavaScript and runs `node --check`.
- The workflow checks basic HTML document structure and validates the embedded WebP atlas signature, base64 data and creature/item art hooks.
- Automated checks do not replace a real browser test. The latest visual changes still need a fresh Android/mobile playtest for image sizing, clipping, touch behavior and performance.
- Gameplay values and rules were not changed during these visual artwork passes.
