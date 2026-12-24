import Phaser from 'phaser';
import './style.css';
import { BootScene } from './scenes/BootScene.js';

const config = {
  type: Phaser.AUTO,
  parent: 'game',
  backgroundColor: '#11130f',
  scale: {
    mode: Phaser.Scale.FIT,
    autoCenter: Phaser.Scale.CENTER_BOTH,
    width: 720,
    height: 1280
  },
  render: { antialias: true, pixelArt: false, roundPixels: true },
  input: { activePointers: 3 },
  scene: [BootScene]
};

const game = new Phaser.Game(config);
window.__SPILT_WINE_GAME__ = game;
