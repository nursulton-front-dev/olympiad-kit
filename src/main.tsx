import { StrictMode, useEffect, useState } from 'react';
import { createRoot } from 'react-dom/client';
import release from './release.json';
import './style.css';

const repository = 'https://github.com/nursulton-front-dev/olympiad-kit';
const compileCommand = 'g++ -std=c++17 -O2 main.cpp -o main.exe';
const pythonCommand = 'python main.py';
const extensions = [
  ['C/C++', 'ms-vscode.cpptools', 'Microsoft'],
  ['Python', 'ms-python.python', 'Microsoft'],
  ['Competitive Programming Helper', 'DivyanshuAgrawal.competitive-programming-helper', 'Judge включён'],
  ['Code Runner', 'formulahendry.code-runner', 'Запуск в терминале'],
];
function Arrow({ down = false }: { down?: boolean }) {
  return <svg aria-hidden="true" width="18" height="18" viewBox="0 0 24 24" fill="none" stroke="currentColor" strokeWidth="1.7"><path d={down ? 'M12 3v13m-5-5 5 5 5-5M4 17v4h16v-4' : 'M5 12h14m-6-6 6 6-6 6'} /></svg>;
}
function CopyCommand({ label, command, accessibleLabel }: { label: string; command: string; accessibleLabel: string }) {
  const [message, setMessage] = useState('');
  useEffect(() => { if (!message) return; const timer = setTimeout(() => setMessage(''), 4500); return () => clearTimeout(timer); }, [message]);
  async function copy() {
    try { await navigator.clipboard.writeText(command); setMessage('Скопировано'); }
    catch { setMessage('Не удалось скопировать. Выделите команду вручную.'); }
  }
  return <div className="command-row"><div><span className="mono command-label">{label}</span><code>{command}</code></div><button className="copy" onClick={copy} aria-label={accessibleLabel}><svg aria-hidden="true" width="18" height="18" viewBox="0 0 24 24" fill="none" stroke="currentColor" strokeWidth="1.6"><rect x="8" y="8" width="12" height="13" rx="2"/><path d="M15 8V3H3v12h5"/></svg><span>Копировать</span></button><span className="copy-status" role="status">{message}</span></div>;
}
function App() {
  const [theme, setTheme] = useState(() => document.documentElement.dataset.theme === 'dark' ? 'dark' : 'light');
  useEffect(() => { document.documentElement.dataset.theme = theme; try { localStorage.setItem('olympiad-theme', theme); } catch { /* Theme still works when storage is unavailable. */ } }, [theme]);
  return <>
    <a className="skip" href="#main">Перейти к содержимому</a>
    <header className="container"><a className="brand" href="#" aria-label="Olympiad Kit — главная"><span className="brand-symbol">[ok]</span> olympiad<span className="muted">/</span>kit</a><nav aria-label="Основная навигация"><a href="#install">Как установить</a><a href={repository} className="repo-link">GitHub <span aria-hidden="true">↗</span></a><button className="theme-toggle" aria-label={theme === 'dark' ? 'Включить светлую тему' : 'Включить тёмную тему'} onClick={() => setTheme(theme === 'dark' ? 'light' : 'dark')}>{theme === 'dark' ? '☀' : '☾'}</button></nav></header>
    <main id="main" className="container">
      <section className="hero" aria-labelledby="hero-title"><div className="eyebrow mono"><span className="status-dot"/> WINDOWS 10 / 11 · x64 <span className="version">v{release.version}</span></div><h1 id="hero-title">Меньше настройки.<br/><span>Больше решений.</span></h1><div className="hero-bottom"><p>Рабочее окружение для олимпиадного программирования.<br className="desktop-break"/> C++, Python и VS Code — с готовыми настройками и вашим шаблоном.</p><div className="stack mono"><span>C++17</span><span>-O2</span><span>Python</span></div></div></section>
      <section className="downloads" aria-label="Скачать Olympiad Kit">
        <article className="download-card primary"><span className="card-index mono">01 / БЫСТРЫЙ СТАРТ</span><h2>Один скрипт.<br/>Всё необходимое.</h2><p>Обнаружит рабочие программы и загрузит только недостающие.</p><a className="download-button" href={`${repository}/releases/download/v${release.version}/SETUP.bat`}>Download Setup <Arrow down/></a><span className="download-meta mono">SETUP.bat · {release.setupSize} · нужен интернет</span></article>
        <article className="download-card"><span className="card-index mono">02 / КОМПЛЕКТ</span><h2>Архив<br/>для подготовки.</h2><p>Скрипты, настройки, шаблон и разрешённые к распространению компоненты.</p><a className="download-button secondary" href={`${repository}/releases/download/v${release.version}/Olympiad_Kit.zip`}>Download Full Kit <Arrow down/></a><span className="download-meta mono">ZIP · {release.zipSize} · v{release.version}</span></article>
        <article className="download-card"><span className="card-index mono">03 / ЧИСТЫЙ ШАБЛОН</span><h2>Ваш main.cpp.<br/>Без изменений.</h2><p>Быстрый ввод-вывод, solve() и цикл тестов. Можно сразу писать решение.</p><a className="download-button secondary" href="/downloads/main.cpp" download="main.cpp">Download main.cpp <Arrow down/></a><span className="download-meta mono">C++17 · оригинальный файл</span></article>
      </section>
      <aside className="license-note"><span className="mono note-label">ОФЛАЙН-РЕЖИМ</span><p>Публичный ZIP требует интернет при первой подготовке: VS Code, C/C++, Pylance и другие отсутствующие компоненты загружаются напрямую от издателей. Для своего компьютера выполните <code>SETUP.bat /prepare</code> заранее — затем комплект работает без сети. Полностью автономный архив с проприетарными компонентами здесь не распространяется.</p></aside>
      <section className="commands" aria-labelledby="commands-title"><div className="section-heading"><h2 id="commands-title">Две команды. Можно начинать.</h2><span className="mono muted">ТЕРМИНАЛ / CMD</span></div><div className="command-box"><CopyCommand label="C++ / COMPILE" command={compileCommand} accessibleLabel="Copy Compile Command"/><CopyCommand label="PYTHON / RUN" command={pythonCommand} accessibleLabel="Copy Python Command"/></div><p className="section-footnote">В VS Code нажмите <kbd>F6</kbd> для компиляции и запуска. При ошибке сборки старый .exe не запускается.</p></section>
      <div className="details-grid"><section id="install" aria-labelledby="install-title"><div className="section-heading"><h2 id="install-title">Готовность в три шага.</h2></div><ol className="steps"><li><span className="step-number mono">01</span><div><h3>Скачайте и запустите</h3><p>Откройте SETUP.bat на Windows. Для ZIP сначала полностью распакуйте папку.</p></div></li><li><span className="step-number mono">02</span><div><h3>Дождитесь проверки</h3><p>Установщик проверит компиляторы, Python и Git, добавит расширения и откроет VS Code.</p></div></li><li><span className="step-number mono">03</span><div><h3>Решайте задачи</h3><p>Откройте main.cpp или main.py. Для следующего запуска используйте START.bat.</p></div></li></ol><div className="shortcuts"><span><kbd>Ctrl</kbd> + <kbd>Shift</kbd> + <kbd>B</kbd> сборка</span><span><kbd>Ctrl</kbd> + <kbd>Alt</kbd> + <kbd>B</kbd> тесты CPH</span></div></section>
      <section aria-labelledby="extensions-title"><div className="section-heading"><h2 id="extensions-title">Инструменты на месте.</h2><span className="mono muted">VS CODE</span></div><ul className="extensions">{extensions.map(([name, id, note]) => <li key={id}><a href={`https://marketplace.visualstudio.com/items?itemName=${id}`}><span><strong>{name}</strong><small>{note}</small></span><span aria-hidden="true">↗</span></a></li>)}</ul><p className="section-footnote">Зависимости Python включены. CPH Judge — часть CPH.</p><details><summary>GitHub Copilot — только если ИИ разрешён</summary><p>По умолчанию ИИ отключён. Если правила разрешают, запустите <code>SETUP.bat /copilot</code>. Понадобятся интернет и вход в GitHub. Установщик не выполняет вход за вас.</p></details></section></div>
      <div className="closing-note"><span className="mono">БЕЗ ЛИШНЕГО</span><p>Без прав администратора для переносимых программ. Без изменения системного PATH. Без обхода ограничений школьного компьютера.</p></div>
    </main>
    <footer className="container"><div><a className="brand" href="#">olympiad<span className="muted">/</span>kit</a><span className="mono muted">v{release.version} · {release.zipSize}</span></div><div><a href={`${repository}/releases/tag/v${release.version}`}>Release & SHA-256 ↗</a><a href={repository}>GitHub Repository ↗</a></div><p>Подготовлено и проверено на Linux / Wine. Полное тестирование Windows 10/11 пока не проводилось.</p></footer>
  </>;
}

createRoot(document.getElementById('root')!).render(<StrictMode><App/></StrictMode>);
