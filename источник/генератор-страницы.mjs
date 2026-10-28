// генератор-страницы.mjs — собирает автономную веб-страницу РуСвифта.
//
//   node источник/генератор-страницы.mjs
//
// Берёт шаблон песочница/шаблон.html, вшивает в него настоящий транслятор
// (словарь + лексер + транслятор, без единой зависимости) и несколько примеров.
// Получается один файл, который работает офлайн и переводит код прямо в браузере.

import fs from 'node:fs';
import path from 'node:path';
import { КОРЕНЬ, ВЕРСИЯ } from './руссвифт.mjs';

const ИСТОЧНИК = path.join(КОРЕНЬ, 'источник');
const ШАБЛОН = path.join(КОРЕНЬ, 'песочница', 'шаблон.html');
const РЕЗУЛЬТАТ = path.join(КОРЕНЬ, 'песочница', 'руссвифт-онлайн.html');

/** Убрать из модуля import/export, чтобы его можно было склеить с другими. */
function расплести(текст) {
  return текст
    // import { … } from '…';  и  import что-то from '…';
    .replace(/^import\s+(?:\{[\s\S]*?\}|[^;]+?)\s+from\s+['"][^'"]+['"];?[ \t]*$/gm, '')
    // export { а as б, … };
    .replace(/^export\s*\{[\s\S]*?\};?[ \t]*$/gm, '')
    // export const/function/class/let → просто объявление
    .replace(/^export\s+(const|function|class|let|var|async)\b/gm, '$1')
    .trim();
}

const части = ['словарь.mjs', 'лексер.mjs', 'транслятор.mjs'].map((имя) => {
  const текст = fs.readFileSync(path.join(ИСТОЧНИК, имя), 'utf8');
  return `/* ——— ${имя} ——— */\n${расплести(текст)}`;
});

const жгут = части.join('\n\n');

// Проверяем, что склейка вообще исполнима и работает.
const проба = new Function(`${жгут}\nreturn перевести('пусть х = «да»\\n').свифт;`)();
if (проба.trim() !== 'let х = "да"') {
  throw new Error(`склеенный транслятор ведёт себя не так: ${JSON.stringify(проба)}`);
}

/** Примеры для страницы: короткие и показательные. */
const ЖЕЛАЕМЫЕ = ['01-привет.рсв', '04-фигуры.рсв', '06-ошибки.рсв', '08-дерево.рсв', '03-коллекции.рсв'];
const примеры = [];
for (const имя of ЖЕЛАЕМЫЕ) {
  const путь = path.join(КОРЕНЬ, 'примеры', имя);
  if (!fs.existsSync(путь)) continue;
  const код = fs.readFileSync(путь, 'utf8');
  const первая = код.split('\n')[0];
  примеры.push({
    название: первая.startsWith('//') ? первая.replace(/^\/\/\s*/, '') : имя,
    код: код.trimEnd() + '\n',
  });
}
if (!примеры.length) throw new Error('не нашлось ни одного примера');

const шаблон = fs.readFileSync(ШАБЛОН, 'utf8');
const страница = шаблон
  .replace('/*ТРАНСЛЯТОР*/', () => жгут)
  .replace('/*ПРИМЕРЫ*/', () => JSON.stringify(примеры, null, 2))
  .replace('<span id="версия">1.0</span>', `<span id="версия">${ВЕРСИЯ}</span>`);

if (страница.includes('/*ТРАНСЛЯТОР*/') || страница.includes('/*ПРИМЕРЫ*/')) {
  throw new Error('в шаблоне не нашлись метки для подстановки');
}

fs.writeFileSync(РЕЗУЛЬТАТ, страница, 'utf8');

const кб = (страница.length / 1024).toFixed(0);
process.stdout.write(`страница собрана: ${path.relative(process.cwd(), РЕЗУЛЬТАТ)} (${кб} КБ)\n`);
process.stdout.write(`  транслятор: ${(жгут.length / 1024).toFixed(0)} КБ, примеров: ${примеры.length}\n`);
