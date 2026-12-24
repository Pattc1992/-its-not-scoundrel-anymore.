import Phaser from 'phaser';

const C = {
  background: 0x171914,
  panel: 0x24271e,
  panelDeep: 0x1b1e18,
  gold: 0xc6a45c,
  goldDim: 0x806b40,
  green: 0x435d43,
  parchment: 0xe6dcc2,
  muted: 0xb8b09d,
  red: 0x8e4940
};

export class BootScene extends Phaser.Scene {
  constructor() {
    super('BootScene');
    this.helpOpen = false;
    this.musicEnabled = false;
  }

  create() {
    this.cameras.main.setBackgroundColor(C.background);
    this.drawFrame();
    this.scale.on('resize', () => this.drawFrame());
  }

  drawFrame() {
    this.children.removeAll(true);
    const g = this.add.graphics();
    const text = (x, y, value, size, color = C.parchment, origin = 0.5, style = {}) =>
      this.add.text(x, y, value, {
        fontFamily: 'Arial, Helvetica, sans-serif', fontSize: size + 'px',
        color: '#' + color.toString(16).padStart(6, '0'),
        fontStyle: style.bold ? 'bold' : 'normal',
        align: style.align || 'center', wordWrap: { width: style.wrap || 600 },
        lineSpacing: 8
      }).setOrigin(origin, 0.5);

    // Restrained structural preview only. Approved background/UI artwork is not
    // substituted with generic textures; it will be integrated from source assets.
    g.fillStyle(C.background, 1).fillRect(0, 0, 720, 1280);
    g.lineStyle(3, C.gold, 1).strokeRoundedRect(18, 18, 684, 1244, 18);
    g.lineStyle(1, C.goldDim, 1).strokeRoundedRect(27, 27, 666, 1226, 14);

    text(360, 65, 'SPILT WINE', 38, C.gold, 0.5, { bold: true });
    text(360, 108, 'BROWSER DEVELOPMENT BUILD', 14, C.muted);
    this.drawButton(78, 142, 160, 54, 'HELP', () => this.toggleHelp());
    this.drawButton(280, 142, 160, 54, this.musicEnabled ? 'MUSIC: ON' : 'MUSIC: OFF', () => {
      this.musicEnabled = !this.musicEnabled;
      this.drawFrame();
    });
    this.drawButton(482, 142, 160, 54, 'RESTART', () => this.showNotice('Test shell reset. Gameplay rules are not connected yet.'));

    this.panel(g, 42, 220, 636, 124, 'DUNGEON STATUS');
    text(360, 280, 'ROOM  —  NOT STARTED', 24, C.parchment, 0.5, { bold: true });

    this.panel(g, 42, 366, 636, 340, 'ENCOUNTER AREA');
    text(360, 468, 'The approved creature artwork and encounter rules', 21, C.muted, 0.5, { wrap: 550 });
    text(360, 505, 'will be connected after the source mechanics are mapped.', 18, C.muted, 0.5, { wrap: 550 });
    this.drawSlot(g, 255, 545, 210, 132, 'ENEMY CARD');

    this.panel(g, 42, 730, 636, 170, 'PLAYER');
    text(84, 795, 'HEALTH', 16, C.gold, 0);
    text(84, 830, '— / —', 28, C.parchment, 0);
    text(400, 795, 'EQUIPPED WEAPON', 16, C.gold, 0);
    this.drawSlot(g, 530, 815, 110, 70, 'EMPTY');

    this.panel(g, 42, 924, 636, 142, 'BAG  ·  2 WEAPON SLOTS  ·  4 ITEM SLOTS');
    for (let i = 0; i < 6; i++) this.drawSlot(g, 67 + i * 98, 976, 82, 70, String(i + 1));

    this.panel(g, 42, 1090, 636, 124, 'TEST CONNECTION');
    text(360, 1152, 'Tap the button below to verify touch input.', 18, C.muted);
    this.drawButton(180, 1180, 360, 54, 'TEST TOUCH INPUT', () => this.showNotice('Touch input received. Phaser scene is responding.'));

    if (this.helpOpen) this.drawHelpOverlay();
  }

  panel(g, x, y, w, h, label) {
    g.fillStyle(C.panel, 0.94).fillRoundedRect(x, y, w, h, 12);
    g.lineStyle(2, C.goldDim, 1).strokeRoundedRect(x, y, w, h, 12);
    this.add.text(x + 18, y + 14, label, {
      fontFamily: 'Arial, Helvetica, sans-serif', fontSize: '15px',
      color: '#c6a45c', fontStyle: 'bold'
    });
  }

  drawSlot(g, x, y, w, h, label) {
    g.fillStyle(C.panelDeep, 1).fillRoundedRect(x, y, w, h, 8);
    g.lineStyle(2, C.goldDim, 1).strokeRoundedRect(x, y, w, h, 8);
    this.add.text(x + w / 2, y + h / 2, label, {
      fontFamily: 'Arial, Helvetica, sans-serif', fontSize: '14px',
      color: '#b8b09d'
    }).setOrigin(0.5);
  }

  drawButton(x, y, w, h, label, callback) {
    const bg = this.add.graphics();
    bg.fillStyle(C.green, 1).fillRoundedRect(x, y, w, h, 9);
    bg.lineStyle(2, C.gold, 1).strokeRoundedRect(x, y, w, h, 9);
    const t = this.add.text(x + w / 2, y + h / 2, label, {
      fontFamily: 'Arial, Helvetica, sans-serif', fontSize: '17px',
      color: '#f1e8d4', fontStyle: 'bold'
    }).setOrigin(0.5);
    const hit = this.add.rectangle(x + w / 2, y + h / 2, w, h, 0xffffff, 0.001)
      .setInteractive({ useHandCursor: true });
    hit.on('pointerdown', callback);
    return { bg, t, hit };
  }

  toggleHelp() {
    this.helpOpen = !this.helpOpen;
    this.drawFrame();
  }

  drawHelpOverlay() {
    const g = this.add.graphics();
    g.fillStyle(0x000000, 0.78).fillRect(0, 0, 720, 1280);
    g.fillStyle(C.panel, 1).fillRoundedRect(66, 390, 588, 430, 14);
    g.lineStyle(3, C.gold, 1).strokeRoundedRect(66, 390, 588, 430, 14);
    this.add.text(360, 445, 'DEVELOPMENT NOTES', {
      fontFamily: 'Arial', fontSize: '27px', color: '#c6a45c', fontStyle: 'bold'
    }).setOrigin(0.5);
    this.add.text(110, 510,
      'This is the first browser pipeline check, not the finished game.\n\nThe next build phase connects the approved artwork and ports\nthe verified Alpha 5 / Alpha 6 rules without rebalancing them.\n\nNo gameplay values are being guessed in this shell.',
      { fontFamily: 'Arial', fontSize: '18px', color: '#e6dcc2', lineSpacing: 10, wordWrap: { width: 500 } });
    this.drawButton(230, 740, 260, 54, 'CLOSE', () => {
      this.helpOpen = false;
      this.drawFrame();
    });
  }

  showNotice(message) {
    const g = this.add.graphics();
    g.fillStyle(C.panel, 1).fillRoundedRect(72, 540, 576, 170, 12);
    g.lineStyle(2, C.gold, 1).strokeRoundedRect(72, 540, 576, 170, 12);
    this.add.text(360, 595, message, {
      fontFamily: 'Arial', fontSize: '20px', color: '#e6dcc2',
      align: 'center', wordWrap: { width: 490 }
    }).setOrigin(0.5);
    this.drawButton(260, 650, 200, 46, 'OK', () => this.drawFrame());
  }
}
