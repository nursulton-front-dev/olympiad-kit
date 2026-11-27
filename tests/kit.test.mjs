import test from 'node:test';
import assert from 'node:assert/strict';
import { readFileSync } from 'node:fs';
import { createHash } from 'node:crypto';
const read = (p) => readFileSync(new URL(`../${p}`, import.meta.url), 'utf8');
const setup = read('kit/SETUP.bat');
const tasks = JSON.parse(read('kit/workspace/.vscode/tasks.json')).tasks;
const settings = JSON.parse(read('kit/workspace/.vscode/settings.json'));
test('C++ compilation gates execution, including Code Runner', () => {
  for (const command of [tasks.find(t => t.label === 'C++: compile and run').command, settings['code-runner.executorMap'].cpp]) {
    assert.match(command, /-std=c\+\+17 -O2/);
    assert.match(command, / && /);
    assert.doesNotMatch(command, /;|\|\|/);
  }
});
test('templates are identical to original and generated default', () => {
  const main = read('kit/workspace/main.cpp');
  const embedded = setup.match(/'workspace\/main\.cpp' = '([^']+)'/)[1];
  assert.equal(Buffer.from(embedded, 'base64').toString(), main);
  assert.equal(createHash('sha256').update(main).digest('hex'), read('tests/template.sha256').trim());
});
test('all downloads are HTTPS, hashed, and from explicit publisher hosts', () => {
  const allowed = new Set(['github.com', 'www.python.org', 'vscode.download.prss.microsoft.com', 'ms-python.gallerycdn.vsassets.io', 'ms-vscode.gallerycdn.vsassets.io', 'formulahendry.gallerycdn.vsassets.io', 'divyanshuagrawal.gallerycdn.vsassets.io']);
  for (const asset of JSON.parse(read('scripts/components.json'))) {
    const url = new URL(asset.url);
    assert.equal(url.protocol, 'https:'); assert.ok(allowed.has(url.hostname), url.hostname);
    assert.match(asset.sha256, /^[a-f0-9]{64}$/);
    assert.ok(!asset.file.includes('..'));
  }
});
test('setup preserves files and system security policy', () => {
  assert.match(setup, /if \(-not \(Test-Path -LiteralPath \$target\)\)/);
  assert.match(setup, /if \(\$Copilot\)/);
  assert.match(setup, /'chat.disableAIFeatures' -NotePropertyValue \(-not \$Copilot\)/);
  assert.doesNotMatch(setup, /ExecutionPolicy|Set-MpPreference|Set-ExecutionPolicy|Start-Process.*RunAs|setx\s|reg\s+add/i);
  assert.match(setup, /Get-FileHash/);
});
