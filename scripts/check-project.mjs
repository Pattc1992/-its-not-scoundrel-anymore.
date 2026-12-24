import fs from 'node:fs';
import path from 'node:path';

const required = [
  'index.html',
  'package.json',
  'vite.config.js',
  'src/main.js',
  'src/style.css',
  'src/scenes/BootScene.js'
];
const missing = required.filter(file => !fs.existsSync(file));
if (missing.length) {
  console.error('Missing required project files:', missing.join(', '));
  process.exit(1);
}
const scene = fs.readFileSync(path.join('src', 'scenes', 'BootScene.js'), 'utf8');
for (const marker of ['class BootScene', 'TEST TOUCH INPUT', 'ENCOUNTER AREA', 'BAG']) {
  if (!scene.includes(marker)) {
    console.error('Missing expected browser test-shell marker:', marker);
    process.exit(1);
  }
}
console.log('Spilt Wine browser scaffold checks passed.');
