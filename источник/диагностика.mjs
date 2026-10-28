// диагностика.mjs — русские сообщения компилятора.
//
// swiftc ругается по-английски и в координатах сгенерированного файла.
// Благодаря директиве #sourceLocation строка и имя файла уже правильные,
// остаётся поправить колонку по карте и перевести текст.

import { КАНОНИЧЕСКИЕ } from './словарь.mjs';

/** Правила перевода сообщений: [образец, замена]. */
const ПРАВИЛА = [
  [/^cannot find '(.+?)' in scope$/, (м) => `имя «${м[1]}» не найдено — оно нигде не объявлено`],
  [/^cannot find type '(.+?)' in scope$/, (м) => `тип «${м[1]}» не найден`],
  [/^cannot find operator '(.+?)' in scope$/, (м) => `оператор «${м[1]}» не объявлен`],
  [/^cannot assign to value: '(.+?)' is a '?let'? constant$/, (м) => `нельзя присвоить: «${м[1]}» — константа, объявленная через «пусть»`],
  [/^cannot assign to value: '(.+?)' is immutable$/, (м) => `нельзя присвоить: «${м[1]}» неизменяемо`],
  [/^cannot assign to property: '(.+?)' is a '?let'? constant$/, (м) => `нельзя менять свойство: «${м[1]}» объявлено через «пусть»`],
  [/^cannot use mutating member on immutable value: '(.+?)' is a '?let'? constant$/, (м) => `нельзя вызвать изменяющий метод: «${м[1]}» — константа («пусть»)`],
  [/^value of type '(.+?)' has no member '(.+?)'$/, (м) => `у значения типа ${м[1]} нет члена «${м[2]}»`],
  [/^value of type '(.+?)' has no subscript members$/, (м) => `значение типа ${м[1]} нельзя индексировать квадратными скобками`],
  [/^type '(.+?)' has no member '(.+?)'$/, (м) => `у типа ${м[1]} нет члена «${м[2]}»`],
  [/^cannot convert value of type '(.+?)' to expected argument type '(.+?)'$/, (м) => `значение типа ${м[1]} не подходит: ожидается ${м[2]}`],
  [/^cannot convert value of type '(.+?)' to specified type '(.+?)'$/, (м) => `значение типа ${м[1]} не подходит объявленному типу ${м[2]}`],
  [/^cannot convert return expression of type '(.+?)' to return type '(.+?)'$/, (м) => `возвращается ${м[1]}, а объявлен возврат ${м[2]}`],
  [/^cannot convert value of type '(.+?)' to closure result type '(.+?)'$/, (м) => `замыкание возвращает ${м[1]}, а ожидается ${м[2]}`],
  [/^missing argument for parameter '(.+?)' in call$/, (м) => `в вызове не хватает аргумента «${м[1]}»`],
  [/^missing arguments? for parameters? (.+?) in call$/, (м) => `в вызове не хватает аргументов ${м[1]}`],
  [/^missing argument label '(.+?):' in call$/, (м) => `у аргумента не хватает метки «${м[1]}:»`],
  [/^incorrect argument label in call \(have '(.+?)', expected '(.+?)'\)$/, (м) => `не та метка аргумента: написано «${м[1]}», ожидается «${м[2]}»`],
  [/^extra argument '(.+?)' in call$/, (м) => `лишний аргумент «${м[1]}» в вызове`],
  [/^extra argument in call$/, () => `лишний аргумент в вызове`],
  [/^argument passed to call that takes no arguments$/, () => `функция не принимает аргументов`],
  [/^type '(.+?)' does not conform to protocol '(.+?)'$/, (м) => `тип ${м[1]} не соответствует протоколу ${м[2]}`],
  [/^value of optional type '(.+?)' must be unwrapped to a value of type '(.+?)'$/, (м) => `опциональное значение ${м[1]} надо развернуть до ${м[2]} — «если пусть», «??» или «!»`],
  [/^value of optional type '(.+?)' must be unwrapped/, (м) => `опциональное значение ${м[1]} надо развернуть — «если пусть», «??» или «!»`],
  [/^call can throw but is not marked with 'try'$/, () => `вызов может бросить ошибку — поставьте «попытка»`],
  [/^call can throw, but it is not marked with 'try' and the error is not handled$/, () => `вызов может бросить ошибку — нужна «попытка» и обработка`],
  [/^errors thrown from here are not handled$/, () => `брошенная здесь ошибка не обработана — нужен «делать … перехват» или «бросает» у функции`],
  [/^error is not handled because the enclosing function is not declared 'throws'$/, () => `ошибка не обработана: у окружающей функции нет «бросает»`],
  [/^expression is 'async' but is not marked with 'await'$/, () => `выражение асинхронное — поставьте «ждать»`],
  [/^'async' call in a function that does not support concurrency$/, () => `асинхронный вызов в обычной функции — объявите её «асинх»`],
  [/^missing return in (?:a )?(?:global )?(function|closure|instance method|initializer|getter) expected to return '(.+?)'$/, (м) => `не хватает «вернуть»: ожидается значение типа ${м[2]}`],
  [/^binary operator '(.+?)' cannot be applied to operands of type '(.+?)' and '(.+?)'$/, (м) => `оператор ${м[1]} не работает с ${м[2]} и ${м[3]}`],
  [/^binary operator '(.+?)' cannot be applied to two '(.+?)' operands$/, (м) => `оператор ${м[1]} не работает с двумя значениями ${м[2]}`],
  [/^unary operator '(.+?)' cannot be applied to an operand of type '(.+?)'$/, (м) => `оператор ${м[1]} не применим к ${м[2]}`],
  [/^no exact matches in call to (.+)$/, (м) => `нет подходящего варианта вызова ${м[1]}`],
  [/^no exact matches in reference to (.+)$/, (м) => `нет подходящего варианта для ${м[1]}`],
  [/^invalid redeclaration of '(.+?)'$/, (м) => `«${м[1]}» объявлено повторно`],
  [/^type annotation missing in pattern$/, () => `не указан тип — допишите его через двоеточие`],
  [/^consecutive statements on a line must be separated by ';'$/, () => `две инструкции на одной строке — разделите переносом или «;»`],
  [/^consecutive declarations on a line must be separated by ';'$/, () => `два объявления на одной строке — разделите переносом или «;»`],
  [/^unterminated string literal$/, () => `незакрытая строка`],
  [/^switch must be exhaustive$/, () => `«переключить» должен разобрать все случаи — добавьте «умолчание»`],
  [/^ambiguous use of '(.+?)'$/, (м) => `неоднозначное использование «${м[1]}»`],
  [/^cannot infer type of closure parameter '(.+?)' without a type annotation$/, (м) => `не выводится тип параметра замыкания «${м[1]}» — укажите явно`],
  [/^generic parameter '(.+?)' could not be inferred$/, (м) => `не выводится обобщённый параметр «${м[1]}»`],
  [/^cannot force unwrap value of non-optional type '(.+?)'$/, (м) => `${м[1]} не опционал — разворачивать нечего`],
  [/^initializer for conditional binding must have Optional type, not '(.+?)'$/, (м) => `в «если пусть» должно быть опциональное значение, а тут ${м[1]}`],
  [/^instance member '(.+?)' cannot be used on type '(.+?)'$/, (м) => `«${м[1]}» — член экземпляра, его нельзя звать у типа ${м[2]}`],
  [/^cannot call value of non-function type '(.+?)'$/, (м) => `${м[1]} — не функция, её нельзя вызвать`],
  [/^expected declaration$/, () => `ожидалось объявление`],
  [/^expected expression$/, () => `ожидалось выражение`],
  [/^expected pattern$/, () => `ожидался образец`],
  [/^expected '(.+?)' (.+)$/, (м) => `ожидалось «${м[1]}» ${перевестиХвост(м[2])}`],
  [/^expected (.+)$/, (м) => `ожидалось: ${м[1]}`],
  [/^escaping closure captures mutating 'self' parameter$/, () => `убегающее замыкание захватывает изменяемый «сам»`],
  [/^escaping (.+)$/, (м) => `убегающее ${м[1]}`],
  [/^left side of mutating operator isn't mutable: '(.+?)' is a '?let'? constant$/, (м) => `слева от изменяющего оператора константа «${м[1]}» («пусть»)`],
  [/^use of local variable '(.+?)' before its declaration$/, (м) => `«${м[1]}» используется до объявления`],
  [/^closure containing a declaration cannot be used with result builder/, () => `в замыкании строителя результата нельзя объявлять сущности`],
  [/^return invalid outside of a func$/, () => `«вернуть» вне функции`],
  [/^'(.+?)' is only available in (.+)$/, (м) => `«${м[1]}» доступно только в ${м[2]}`],
  [/^'(.+?)' is unavailable(.*)$/, (м) => `«${м[1]}» недоступно${м[2]}`],
  [/^'(.+?)' is deprecated(.*)$/, (м) => `«${м[1]}» устарело${м[2]}`],
  // предупреждения
  [/^variable '(.+?)' was never mutated; consider changing to 'let' constant$/, (м) => `«${м[1]}» ни разу не меняется — можно объявить через «пусть»`],
  [/^variable '(.+?)' was never used(.*)$/, (м) => `переменная «${м[1]}» нигде не используется`],
  [/^initialization of immutable value '(.+?)' was never used(.*)$/, (м) => `значение «${м[1]}» создано, но не используется`],
  [/^immutable value '(.+?)' was never used(.*)$/, (м) => `значение «${м[1]}» нигде не используется`],
  [/^result of call to '(.+?)' is unused$/, (м) => `результат вызова «${м[1]}» никуда не идёт`],
  [/^result of '(.+?)' initializer is unused$/, (м) => `созданный «${м[1]}» никуда не идёт`],
  [/^string literal is unused$/, () => `строка ни на что не влияет`],
  [/^expression of type '(.+?)' is unused$/, (м) => `выражение типа ${м[1]} ни на что не влияет`],
  [/^constant '(.+?)' inferred to have type '(.+?)', which may be unexpected$/, (м) => `тип «${м[1]}» выведен как ${м[2]} — возможно, это не то, что нужно`],
  [/^no calls to throwing functions occur within 'try' expression$/, () => `внутри «попытка» ничего не бросает — слово лишнее`],
  [/^'catch' block is unreachable because no errors are thrown in 'do' block$/, () => `«перехват» недостижим: в блоке «делать» ничего не бросается`],
  [/^conditional cast from '(.+?)' to '(.+?)' always succeeds$/, (м) => `приведение ${м[1]} к ${м[2]} всегда успешно — «как?» не нужно`],
  // подсказки
  [/^change '(.+?)' to '(.+?)' to make it mutable$/, (м) => `замените «${рус(м[1])}» на «${рус(м[2])}», чтобы значение можно было менять`],
  [/^did you mean '(.+?)'\?$/, (м) => `возможно, имелось в виду «${м[1]}»?`],
  [/^did you mean to use '(.+?)'\?$/, (м) => `возможно, нужно «${рус(м[1])}»?`],
  [/^did you mean to handle error as optional value\?$/, () => `или превратите ошибку в опционал: «попытка?»`],
  [/^did you mean to disable error propagation\?$/, () => `или оборвите распространение ошибки: «попытка!»`],
  [/^do you want to add a stub\?$/, () => `добавить заготовку?`],
  [/^do you want to add protocol stubs\?$/, () => `добавить заготовки требований протокола?`],
  [/^top-level code defined in this source file$/, () => `в этом файле есть код вне объявлений`],
  [/^pass '(.+?)' to compiler invocation if this is intentional$/, (м) => `если так и задумано, компилятору нужен ключ ${м[1]}`],
  [/^'main' attribute cannot be used in a module that contains top-level code$/, () => `«@главный» нельзя смешивать с кодом вне объявлений — уберите одно из двух`],
  [/^method '(.+?)' was used as a property; add \(\) to call it$/, (м) => `«${м[1]}» — метод, а не свойство: допишите ()`],
  [/^property '(.+?)' was used as a method; remove \(\)$/, (м) => `«${м[1]}» — свойство, а не метод: уберите ()`],
  [/^add arguments after the type to construct a value of the type$/, () => `добавьте скобки с аргументами, чтобы создать значение`],
  [/^use '\.self' to reference the type object$/, () => `чтобы сослаться на сам тип, напишите «.сам»`],
  [/^insert '(.+?)'$/, (м) => `вставьте «${м[1]}»`],
  [/^remove '(.+?)'$/, (м) => `уберите «${м[1]}»`],
  [/^add '(.+?)'(.*)$/, (м) => `добавьте «${м[1]}»${м[2]}`],
  [/^found this candidate$/, () => `вот один из вариантов`],
  [/^in call to function '(.+?)'$/, (м) => `в вызове функции «${м[1]}»`],
  [/^candidate expects value of type '(.+?)' for parameter #(\d+)$/, (м) => `вариант ждёт ${м[1]} в параметре №${м[2]}`],
  [/^coalesce using '\?\?' to provide a default when the optional value contains 'nil'$/, () => `подставьте значение по умолчанию через «??»`],
  [/^force-unwrap using '!' to abort execution if the optional value contains 'nil'$/, () => `разверните через «!», если уверены, что значение есть`],
  [/^chain the optional using '\?' to access member '(.+?)' only for non-'nil' base values$/, (м) => `используйте «?.», чтобы обратиться к «${м[1]}» только при наличии значения`],
];

/** Перевод хвостов вида "in class", "to match this opening '('" — грубо, но полезно. */
function перевестиХвост(текст) {
  return текст
    .replace(/^in (.+)$/, 'в $1')
    .replace(/^to match this opening '(.+?)'$/, 'в пару к «$1»')
    .replace(/^after (.+)$/, 'после $1');
}

/** Слово Swift → русское каноническое (для сообщений про let/var и прочее). */
function рус(слово) {
  return КАНОНИЧЕСКИЕ[слово] ?? слово;
}

const МЕТКИ = { error: 'ошибка', warning: 'предупреждение', note: 'замечание', remark: 'заметка' };

/** Перевести одно сообщение компилятора. */
export function перевестиСообщение(текст) {
  for (const [образец, замена] of ПРАВИЛА) {
    const м = текст.match(образец);
    if (м) return замена(м);
  }
  // Не знаем правила — хотя бы переведём ключевые слова в кавычках.
  return текст.replace(/'([A-Za-z_][A-Za-z0-9_]*)'/g, (всё, слово) =>
    КАНОНИЧЕСКИЕ[слово] ? `«${КАНОНИЧЕСКИЕ[слово]}»` : всё);
}

/**
 * Разобрать вывод swiftc (-diagnostic-style=llvm) в структуру.
 * @returns {Array<{файл, строка, колонка, уровень, сообщение}>}
 */
export function разобратьВывод(вывод) {
  const найденные = [];
  const образец = /^(.*?):(\d+):(\d+): (error|warning|note|remark): (.*)$/;
  for (const строка of вывод.split('\n')) {
    const м = строка.match(образец);
    if (м) {
      найденные.push({ файл: м[1], строка: +м[2], колонка: +м[3], уровень: м[4], сообщение: м[5] });
      continue;
    }
    const общая = строка.match(/^(?:<unknown>:0: )?(error|warning): (.*)$/);
    if (общая) найденные.push({ файл: null, строка: 0, колонка: 0, уровень: общая[1], сообщение: общая[2] });
  }
  return найденные;
}

const ЦВЕТА = {
  сброс: '[0m', жирный: '[1m', серый: '[90m',
  красный: '[31;1m', жёлтый: '[33;1m', синий: '[34;1m', голубой: '[36m',
};

/**
 * Красиво напечатать диагностику в координатах русского исходника.
 * @param {object} д — разобранная диагностика
 * @param {string[]} строкиИсходника — строки .рсв файла
 * @param {boolean} цвет
 */
export function оформить(д, строкиИсходника, цвет = true) {
  const ц = цвет ? ЦВЕТА : new Proxy({}, { get: () => '' });
  const краска = д.уровень === 'error' ? ц.красный : д.уровень === 'warning' ? ц.жёлтый : ц.синий;
  const метка = МЕТКИ[д.уровень] ?? д.уровень;
  const сообщение = перевестиСообщение(д.сообщение);
  const куски = [`${краска}${метка}${ц.сброс}${ц.жирный}: ${сообщение}${ц.сброс}`];
  if (д.файл) {
    const место = `${д.файл}:${д.строка}:${д.колонка}`;
    куски.push(`${ц.серый}  ┌─ ${место}${ц.сброс}`);
    const текстСтроки = строкиИсходника?.[д.строка - 1];
    if (текстСтроки !== undefined) {
      const номер = String(д.строка);
      const отступ = ' '.repeat(номер.length);
      куски.push(`${ц.серый}${отступ} │${ц.сброс}`);
      куски.push(`${ц.серый}${номер} │${ц.сброс} ${текстСтроки}`);
      const пробелы = [...текстСтроки.slice(0, Math.max(д.колонка - 1, 0))]
        .map((с) => (с === '\t' ? '\t' : ' ')).join('');
      куски.push(`${ц.серый}${отступ} │${ц.сброс} ${пробелы}${краска}^${ц.сброс}`);
    }
  }
  return куски.join('\n');
}
