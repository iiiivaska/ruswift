// генератор-редактора.mjs — собирает расширение для VS Code из словаря.
//
//   node источник/генератор-редактора.mjs
//
// Грамматика подсветки строится из тех же таблиц, что и транслятор, поэтому
// редактор никогда не разойдётся с языком.

import fs from 'node:fs';
import path from 'node:path';
import {
  КЛЮЧЕВЫЕ_СЛОВА, АТРИБУТЫ, ДИРЕКТИВЫ, УСЛОВИЯ_СБОРКИ, КОНТЕКСТНЫЕ_ИМЕНА,
} from './словарь.mjs';
import { КОРЕНЬ, ВЕРСИЯ } from './руссвифт.mjs';

const ПАПКА = path.join(КОРЕНЬ, 'редактор', 'vscode-руссвифт');

/** Слова Swift, сгруппированные по смыслу, — для разных цветов. */
const ГРУППЫ = {
  объявление: ['let', 'var', 'func', 'struct', 'class', 'enum', 'protocol', 'extension',
    'typealias', 'associatedtype', 'import', 'init', 'deinit', 'subscript', 'operator',
    'precedencegroup', 'macro', 'actor'],
  управление: ['if', 'else', 'for', 'in', 'while', 'repeat', 'switch', 'case', 'default',
    'break', 'continue', 'return', 'fallthrough', 'guard', 'defer', 'do', 'catch',
    'throw', 'throws', 'rethrows', 'try', 'where'],
  выражение: ['as', 'is', 'nil', 'true', 'false', 'self', 'Self', 'super', 'inout',
    'some', 'any', 'each', 'borrowing', 'consuming', 'consume', 'copy', 'discard',
    'sending', 'using', 'await', 'async'],
  модификатор: ['get', 'set', 'willSet', 'didSet', 'isolated', 'nonisolated', 'public',
    'open', 'package', 'private', 'fileprivate', 'internal', 'static', 'final', 'mutating',
    'nonmutating', 'weak', 'unowned', 'safe', 'unsafe', 'lazy', 'override', 'required',
    'convenience', 'indirect', 'dynamic', 'optional', 'distributed', 'infix', 'prefix', 'postfix'],
};

function словаГруппы(имена) {
  const набор = new Set(имена);
  const слова = Object.entries(КЛЮЧЕВЫЕ_СЛОВА)
    .filter(([, свифт]) => набор.has(свифт))
    .map(([рус]) => рус);
  // Длинные первыми, чтобы «переключить» не съедалось «пере…».
  слова.sort((а, б) => б.length - а.length);
  return слова.join('|');
}

const контекстные = Object.values(КОНТЕКСТНЫЕ_ИМЕНА)
  .flatMap((таблица) => Object.keys(таблица))
  .sort((а, б) => б.length - а.length).join('|');

const грамматика = {
  $schema: 'https://raw.githubusercontent.com/martinring/tmlanguage/master/tmlanguage.json',
  name: 'РуСвифт',
  scopeName: 'source.ruswift',
  patterns: [
    { include: '#комментарии' },
    { include: '#строки' },
    { include: '#числа' },
    { include: '#атрибуты' },
    { include: '#директивы' },
    { include: '#ключевые' },
    { include: '#типы' },
    { include: '#вызовы' },
  ],
  repository: {
    комментарии: {
      patterns: [
        { name: 'comment.line.double-slash.ruswift', match: '//.*$' },
        { name: 'comment.block.ruswift', begin: '/\\*', end: '\\*/' },
      ],
    },
    строки: {
      patterns: [
        {
          name: 'string.quoted.other.ruswift',
          begin: '«', end: '»',
          patterns: [{ include: '#вставка' }, { name: 'constant.character.escape.ruswift', match: '\\\\.' }],
        },
        {
          name: 'string.quoted.triple.ruswift',
          begin: '"""', end: '"""',
          patterns: [{ include: '#вставка' }, { name: 'constant.character.escape.ruswift', match: '\\\\.' }],
        },
        {
          name: 'string.quoted.double.ruswift',
          begin: '"', end: '"',
          patterns: [{ include: '#вставка' }, { name: 'constant.character.escape.ruswift', match: '\\\\.' }],
        },
      ],
    },
    вставка: {
      name: 'meta.embedded.line.ruswift',
      begin: '\\\\\\(', end: '\\)',
      beginCaptures: { 0: { name: 'punctuation.section.embedded.begin.ruswift' } },
      endCaptures: { 0: { name: 'punctuation.section.embedded.end.ruswift' } },
      patterns: [{ include: '$self' }],
    },
    числа: {
      patterns: [
        { name: 'constant.numeric.ruswift', match: '\\b0[xX][0-9a-fA-F_]+\\b' },
        { name: 'constant.numeric.ruswift', match: '\\b0[bo][0-9_]+\\b' },
        { name: 'constant.numeric.ruswift', match: '\\b[0-9][0-9_]*(\\.[0-9][0-9_]*)?([eE][-+]?[0-9]+)?\\b' },
      ],
    },
    атрибуты: { name: 'storage.modifier.attribute.ruswift', match: '@[\\p{L}_][\\p{L}\\p{N}_]*' },
    директивы: { name: 'keyword.control.directive.ruswift', match: '#[\\p{L}_][\\p{L}\\p{N}_]*' },
    ключевые: {
      patterns: [
        { name: 'keyword.other.declaration.ruswift', match: `(?<![\\p{L}\\p{N}_.])(${словаГруппы(ГРУППЫ.объявление)})(?![\\p{L}\\p{N}_])` },
        { name: 'keyword.control.ruswift', match: `(?<![\\p{L}\\p{N}_.])(${словаГруппы(ГРУППЫ.управление)})(?![\\p{L}\\p{N}_])` },
        { name: 'keyword.other.expression.ruswift', match: `(?<![\\p{L}\\p{N}_.])(${словаГруппы(ГРУППЫ.выражение)})(?![\\p{L}\\p{N}_])` },
        { name: 'storage.modifier.ruswift', match: `(?<![\\p{L}\\p{N}_.])(${словаГруппы(ГРУППЫ.модификатор)})(?![\\p{L}\\p{N}_])` },
        { name: 'variable.language.ruswift', match: `(?<![\\p{L}\\p{N}_.])(${контекстные})(?![\\p{L}\\p{N}_])` },
        { name: 'support.function.builtin.ruswift', match: `(?<![\\p{L}\\p{N}_.])(${Object.keys(УСЛОВИЯ_СБОРКИ).sort((а, б) => б.length - а.length).join('|')})(?=\\s*\\()` },
      ],
    },
    типы: { name: 'entity.name.type.ruswift', match: '(?<![\\p{L}\\p{N}_])\\p{Lu}[\\p{L}\\p{N}_]*' },
    вызовы: { name: 'entity.name.function.ruswift', match: '(?<![\\p{L}\\p{N}_])[\\p{Ll}_][\\p{L}\\p{N}_]*(?=\\s*\\()' },
  },
};

const настройкиЯзыка = {
  comments: { lineComment: '//', blockComment: ['/*', '*/'] },
  brackets: [['{', '}'], ['[', ']'], ['(', ')']],
  autoClosingPairs: [
    { open: '{', close: '}' }, { open: '[', close: ']' }, { open: '(', close: ')' },
    { open: '"', close: '"', notIn: ['string'] }, { open: '«', close: '»', notIn: ['string'] },
  ],
  surroundingPairs: [['{', '}'], ['[', ']'], ['(', ')'], ['"', '"'], ['«', '»']],
  indentationRules: {
    increaseIndentPattern: '^.*\\{[^}"\']*$',
    decreaseIndentPattern: '^\\s*\\}',
  },
};

const пакет = {
  name: 'ruswift',
  displayName: 'РуСвифт',
  description: 'Подсветка и запуск программ на РуСвифте — Swift по-русски.',
  version: ВЕРСИЯ + '.0',
  engines: { vscode: '^1.75.0' },
  categories: ['Programming Languages'],
  contributes: {
    languages: [{
      id: 'ruswift',
      aliases: ['РуСвифт', 'RuSwift'],
      extensions: ['.рсв', '.руссвифт', '.ruswift', '.rsw'],
      configuration: './language-configuration.json',
    }],
    grammars: [{ language: 'ruswift', scopeName: 'source.ruswift', path: './syntaxes/ruswift.tmLanguage.json' }],
    snippets: [{ language: 'ruswift', path: './snippets.json' }],
  },
};

const заготовки = {
  'функция': { prefix: 'функция', body: ['функция ${1:имя}(${2:параметр}: ${3:Целое}) -> ${4:Строка} {', '\t$0', '}'], description: 'Объявление функции' },
  'структура': { prefix: 'структура', body: ['структура ${1:Имя} {', '\tпусть ${2:поле}: ${3:Целое}', '$0', '}'], description: 'Структура' },
  'класс': { prefix: 'класс', body: ['класс ${1:Имя} {', '\tиниц() {', '\t\t$0', '\t}', '}'], description: 'Класс' },
  'перечисление': { prefix: 'перечисление', body: ['перечисление ${1:Имя} {', '\tслучай ${2:вариант}', '$0', '}'], description: 'Перечисление' },
  'если': { prefix: 'если', body: ['если ${1:условие} {', '\t$0', '}'], description: 'Условие' },
  'для': { prefix: 'для', body: ['для ${1:элемент} в ${2:список} {', '\t$0', '}'], description: 'Цикл по коллекции' },
  'защита': { prefix: 'защита', body: ['защита ${1:условие} иначе { вернуть }', '$0'], description: 'Ранний выход' },
  'переключить': { prefix: 'переключить', body: ['переключить ${1:значение} {', 'случай ${2:вариант}:', '\t$0', 'умолчание:', '\tпрервать', '}'], description: 'Выбор варианта' },
  'делать': { prefix: 'делать', body: ['делать {', '\tпопытка ${1:действие}()', '} перехват {', '\tпечать(ошибка)', '}'], description: 'Обработка ошибок' },
  'печать': { prefix: 'печать', body: ['печать(«$1»)'], description: 'Вывод в консоль' },
};

fs.mkdirSync(path.join(ПАПКА, 'syntaxes'), { recursive: true });
fs.writeFileSync(path.join(ПАПКА, 'syntaxes', 'ruswift.tmLanguage.json'), JSON.stringify(грамматика, null, 2), 'utf8');
fs.writeFileSync(path.join(ПАПКА, 'language-configuration.json'), JSON.stringify(настройкиЯзыка, null, 2), 'utf8');
fs.writeFileSync(path.join(ПАПКА, 'package.json'), JSON.stringify(пакет, null, 2), 'utf8');
fs.writeFileSync(path.join(ПАПКА, 'snippets.json'), JSON.stringify(заготовки, null, 2), 'utf8');
fs.writeFileSync(path.join(ПАПКА, 'ЧИТАЙ.md'), `# РуСвифт для VS Code

Подсветка синтаксиса и заготовки кода для файлов \`.рсв\`.

## Установка

    ln -s "${ПАПКА}" ~/.vscode/extensions/ruswift

и перезапустить VS Code. Или: \`code --install-extension\` после упаковки \`vsce package\`.

Файл собран из словаря языка: \`node источник/генератор-редактора.mjs\`.
`, 'utf8');

process.stdout.write(`расширение для VS Code собрано: ${path.relative(process.cwd(), ПАПКА)}\n`);
process.stdout.write(`  ключевых слов в грамматике: ${Object.keys(КЛЮЧЕВЫЕ_СЛОВА).length}\n`);
process.stdout.write(`  атрибутов: ${Object.keys(АТРИБУТЫ).length}, директив: ${Object.keys(ДИРЕКТИВЫ).length}\n`);
