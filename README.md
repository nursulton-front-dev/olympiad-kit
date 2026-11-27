# Olympiad Kit

Минималистичное окружение для олимпиадного программирования на Windows 10/11 x64.
React + Vite + TypeScript, размещение на Vercel. GitHub Pages не используется.

- [Сайт](https://olympiad-kit.vercel.app)
- [Релиз v1.1.0](https://github.com/nursulton-front-dev/olympiad-kit/releases/tag/v1.1.0)
- [SETUP.bat](https://github.com/nursulton-front-dev/olympiad-kit/releases/download/v1.1.0/SETUP.bat)
- [Публичный ZIP](https://github.com/nursulton-front-dev/olympiad-kit/releases/download/v1.1.0/Olympiad_Kit.zip)

## Запуск

Скачайте `SETUP.bat` и запустите на Windows. Самостоятельный скрипт создаёт рядом
папку `Olympiad_Kit`. Внутри распакованного комплекта работает в текущей папке.
Существующие шаблоны не перезаписываются. Следующие запуски — через `START.bat`.

Проверяются рабочие GCC/G++, Python, Git и совместимый VS Code. Недостающие
программы извлекаются локально; расширения устанавливаются в отдельный профиль.
Настройки VS Code: C++17, `-O2`, автосохранение, ввод в CMD, запуск только после
успешной компиляции, F6 / Ctrl+Shift+B / Ctrl+Alt+B. Оригинальный main.cpp сохранён.

Публичный ZIP **требует интернет при первой подготовке**, поскольку лицензии
VS Code, Microsoft C/C++ и Pylance не позволяют разместить их бинарники здесь.
MinGW, Git и CPH также скачиваются у издателей, не зеркалируются.
Разрешённые PSF/MIT архивы размещены в Releases с неизменёнными лицензиями.

Для личной подготовки без сети: `SETUP.bat /prepare` заранее скачивает все
компоненты и проверяет SHA-256. Затем переносите всю папку и запускайте START.
Такую личную папку с проприетарными файлами не публикуйте.

Copilot выключен по умолчанию. Только при разрешении ИИ правилами:
`SETUP.bat /copilot`. Нужны сеть и самостоятельная авторизация GitHub.
Системный PATH и политики безопасности не меняются. Скрипт не требует UAC.

## Разработка

Node.js 22.12+ или 24+, Python 3.9+ только для генерации BAT.

```sh
npm ci
python3 scripts/build_kit.py
npm test
npm run build
npm run dev
```

`kit/` — скрипты, настройки и шаблоны; `scripts/setup.ps1` — читаемый источник
встроенного установщика; `scripts/components.json` — закреплённые URLs и SHA-256.
`src/release.json` — версия и точные размеры опубликованных файлов.
Сборка копирует небольшие скачиваемые файлы в `public/downloads/`.
Бинарники, VSIX, `.env`, `.vercel` и `node_modules` исключены из Git.

Vercel подключён к GitHub: push в `main` запускает production deployment.
Бинарники распространяются через Releases, не через Git и не через Vercel.

## Проверки и ограничения

Сборка TypeScript/Vite, статические проверки установщика, архивы и хеши,
совместимость engines.vscode, функциональные проверки C/C++ и Python в Wine.
Полный Windows SETUP и расширения на Windows 10/11 пока **не тестировались**.
Проверьте комплект на целевом компьютере до олимпиады.

[Лицензии и правила публикации](docs/THIRD_PARTY.md).
