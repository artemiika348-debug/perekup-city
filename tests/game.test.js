const test = require('node:test');
const assert = require('node:assert/strict');
test('game package exposes offline web entry point', () => {
  const fs = require('node:fs');
  assert.ok(fs.existsSync('www/index.html'));
  assert.ok(fs.existsSync('www/game.js'));
  assert.match(fs.readFileSync('www/index.html','utf8'), /Перекуп: большой город/);
});
test('Capacitor app id is stable', () => {
  const config = require('../capacitor.config.json');
  assert.equal(config.appId, 'ru.perekup.city');
});