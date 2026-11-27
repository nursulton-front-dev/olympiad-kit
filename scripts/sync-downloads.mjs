import { mkdir, copyFile } from 'node:fs/promises';
await mkdir('public/downloads', { recursive: true });
for (const [source, target] of [['kit/SETUP.bat', 'SETUP.bat'], ['kit/workspace/main.cpp', 'main.cpp']]) {
  await copyFile(source, `public/downloads/${target}`);
}
