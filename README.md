# Spilt Wine — Phaser browser build

This is the separate browser-development branch for **Spilt Wine**. It does not replace the original Alpha builds or the Godot experiment.

## Current status

- Phaser 3 browser scaffold created.
- Portrait 720 × 1280 canvas with touch input enabled.
- Structural UI test shell only; not the finished approved interface.
- GitHub Actions workflow builds, checks and deploys the browser test to GitHub Pages.
- No gameplay rules have been invented or ported in this first scaffold.
- The approved tavern background and transparent green-and-gold UI reference still need to be identified and integrated from the source assets. The similarly named tabletop image is not being substituted.
- Alpha 5 / Alpha 6 mechanics must be extracted into a rules specification before implementation.

## Local development

Requires Node.js 22 or newer.

```bash
npm ci
npm run check
npm run dev
```

Open http://localhost:4173.

## Production build

```bash
npm run build
npm run preview
```

The static browser build is written to `dist/`. Phaser is loaded from its public CDN, so the test device needs an internet connection.

## GitHub Pages

The workflow runs on pushes to `phaser-browser`. In repository Settings → Pages, set the build/deployment source to **GitHub Actions** if it is not already selected. The deployed test URL will be:

`https://pattc1992.github.io/-its-not-scoundrel-anymore./`

The URL becomes usable after the first successful Pages deployment.

## First test

When the page is live, tap **TEST TOUCH INPUT** on a phone or click it on desktop. A confirmation panel should appear. This confirms the Phaser scene receives pointer input; it does not yet represent a playable game.
