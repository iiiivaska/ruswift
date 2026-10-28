// сервер.mjs — локальная песочница РуСвифта.
//
// Поднимает http://127.0.0.1:7777 — страницу, где можно писать программу,
// нажимать «Запустить» и видеть вывод и получившийся Swift.
//
// Сервер компилирует и выполняет код у вас на машине, поэтому слушает только
// localhost. Наружу его выставлять не надо.

import http from 'node:http';
import fs from 'node:fs';
import path from 'node:path';
import { fileURLToPath } from 'node:url';

import { выполнитьТекст, перевести, модульПрелюдии, ВЕРСИЯ, КОРЕНЬ } from '../источник/руссвифт.mjs';
import { КЛЮЧЕВЫЕ_СЛОВА, АТРИБУТЫ, ДИРЕКТИВЫ, ЧЛЕНЫ, МОДУЛИ } from '../источник/словарь.mjs';

const ПАПКА = path.dirname(fileURLToPath(import.meta.url));

function прочитатьТело(запрос) {
  return new Promise((готово, беда) => {
    let данные = '';
    запрос.on('data', (кусок) => {
      данные += кусок;
      if (данные.length > 1_000_000) { запрос.destroy(); беда(new Error('слишком большой запрос')); }
    });
    запрос.on('end', () => готово(данные));
    запрос.on('error', беда);
  });
}

function ответJSON(ответ, значение, код = 200) {
  const тело = JSON.stringify(значение);
  ответ.writeHead(код, { 'Content-Type': 'application/json; charset=utf-8', 'Cache-Control': 'no-store' });
  ответ.end(тело);
}

function собратьПримеры() {
  const папка = path.join(КОРЕНЬ, 'примеры');
  if (!fs.existsSync(папка)) return [];
  return fs.readdirSync(папка)
    .filter((и) => и.endsWith('.рсв'))
    .sort((а, б) => а.localeCompare(б, 'ru'))
    .map((и) => {
      const текст = fs.readFileSync(path.join(папка, и), 'utf8');
      const первая = текст.split('\n')[0];
      const название = первая.startsWith('//') ? первая.replace(/^\/\/\s*/, '') : и;
      return { файл: и, название, код: текст };
    });
}

export function запуститьСервер({ порт = 7777, адрес = '127.0.0.1' } = {}) {
  // Прогреваем модуль прелюдии, чтобы первый запуск не занимал минуту.
  process.stdout.write('готовлю прелюдию… ');
  const м = модульПрелюдии();
  process.stdout.write(м.путь ? 'готово\n' : 'не собралась, буду компилировать по исходникам\n');

  const сервер = http.createServer(async (запрос, ответ) => {
    const урл = new URL(запрос.url, `http://${запрос.headers.host}`);
    // Кириллица в пути приходит процентно-закодированной — раскодируем.
    let путь = урл.pathname;
    try { путь = decodeURIComponent(путь); } catch { /* оставим как есть */ }

    if (запрос.method === 'GET' && (путь === '/' || путь === '/index.html')) {
      const страница = fs.readFileSync(path.join(ПАПКА, 'страница.html'), 'utf8');
      ответ.writeHead(200, { 'Content-Type': 'text/html; charset=utf-8' });
      ответ.end(страница);
      return;
    }

    if (запрос.method === 'GET' && путь === '/данные') {
      ответJSON(ответ, {
        версия: ВЕРСИЯ,
        словарь: { ключевые: КЛЮЧЕВЫЕ_СЛОВА, атрибуты: АТРИБУТЫ, директивы: ДИРЕКТИВЫ, члены: ЧЛЕНЫ, модули: МОДУЛИ },
        примеры: собратьПримеры(),
      });
      return;
    }

    if (запрос.method === 'POST' && путь === '/выполнить') {
      try {
        const { код, ввод } = JSON.parse(await прочитатьТело(запрос));
        const начало = Date.now();
        const итог = выполнитьТекст(String(код ?? ''), { ввод: String(ввод ?? ''), таймаут: 20000 });
        ответJSON(ответ, { ...итог, миллисекунд: Date.now() - начало });
      } catch (е) {
        ответJSON(ответ, { успех: false, вывод: '', ошибки: е.message, свифт: '' }, 200);
      }
      return;
    }

    if (запрос.method === 'POST' && путь === '/перевести') {
      try {
        const { код } = JSON.parse(await прочитатьТело(запрос));
        ответJSON(ответ, { свифт: перевести(String(код ?? '')).свифт });
      } catch (е) {
        ответJSON(ответ, { свифт: '', ошибки: е.message });
      }
      return;
    }

    ответ.writeHead(404, { 'Content-Type': 'text/plain; charset=utf-8' });
    ответ.end('не найдено');
  });

  сервер.listen(порт, адрес, () => {
    const ссылка = `http://${адрес}:${порт}`;
    process.stdout.write(`\nПесочница РуСвифта: [36;1m${ссылка}[0m\n`);
    process.stdout.write('Ctrl+C — остановить.\n');
    открытьБраузер(ссылка);
  });

  сервер.on('error', (е) => {
    if (е.code === 'EADDRINUSE') {
      process.stderr.write(`порт ${порт} занят — попробуйте: руссвифт песочница --порт ${порт + 1}\n`);
      process.exit(1);
    }
    throw е;
  });

  return сервер;
}

function открытьБраузер(ссылка) {
  const команда = process.platform === 'darwin' ? 'open'
    : process.platform === 'win32' ? 'start' : 'xdg-open';
  import('node:child_process')
    .then(({ spawn }) => spawn(команда, [ссылка], { stdio: 'ignore', detached: true }).unref())
    .catch(() => { /* браузер откроют руками */ });
}
