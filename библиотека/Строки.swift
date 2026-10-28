// Строки.swift — русские имена для String, Character и Substring.
//
// Ничего нового: каждое имя — тонкая обёртка над стандартным поведением.
// Общие имена коллекций (количество, пусто, первый, содержит, преобразовать…)
// живут в Коллекции.swift и достаются строке автоматически через Sequence.

import Foundation

// MARK: - Строка: размер и разбор на части

public extension Строка {

    /// Количество символов (`count`).
    var длина: Целое { count }

    /// Все символы строки массивом (`Array(self)`).
    var символы: Массив<Символ> { Array(self) }

    /// Скалярные значения Юникода массивом (`unicodeScalars`).
    var скаляры: Массив<Скаляр> { Array(unicodeScalars) }

    /// Байты в кодировке UTF-8 (`utf8`).
    var байты: Массив<Байт> { Array(utf8) }

    /// Строки текста, разбитые по переводу строки (`components(separatedBy: "\n")`).
    var строки: Массив<Строка> { components(separatedBy: "\n") }

    /// Слова — непустые куски между пробельными символами
    /// (`split(whereSeparator: { $0.isWhitespace })`).
    var слова: Массив<Строка> {
        split(whereSeparator: { $0.isWhitespace }).map { Строка($0) }
    }
}

// MARK: - Строка: регистр

public extension Строка {

    /// Строка в верхнем регистре (`uppercased()`).
    var верхнийРегистр: Строка { uppercased() }

    /// Строка в нижнем регистре (`lowercased()`).
    var нижнийРегистр: Строка { lowercased() }

    /// Строка с первой буквой в верхнем регистре, остальное не тронуто
    /// (`prefix(1).uppercased() + dropFirst()`).
    var сЗаглавной: Строка {
        guard let первая = first else { return self }
        return Строка(первая).uppercased() + Строка(dropFirst())
    }

    /// То же, что `сЗаглавной`: первая буква в верхнем регистре
    /// (`prefix(1).uppercased() + dropFirst()`).
    var вВерхнийРегистрПервойБуквы: Строка { сЗаглавной }

    /// Каждое слово с заглавной буквы (`capitalized`).
    var заглавныеСлова: Строка { capitalized }
}

// MARK: - Строка: обрезка

public extension Строка {

    /// Строка без пробелов и переводов строк по краям
    /// (`trimmingCharacters(in: .whitespacesAndNewlines)`).
    var обрезанная: Строка {
        trimmingCharacters(in: .whitespacesAndNewlines)
    }

    /// Строка без пробельных символов слева (`drop(while: { $0.isWhitespace })`).
    var обрезаннаяСлева: Строка {
        Строка(drop(while: { $0.isWhitespace }))
    }

    /// Строка без пробельных символов справа (`dropLast` пока символ пробельный).
    var обрезаннаяСправа: Строка {
        var кусок = self[...]
        while let последняя = кусок.last, последняя.isWhitespace {
            кусок = кусок.dropLast()
        }
        return Строка(кусок)
    }

    /// Строка без указанных символов по обоим краям
    /// (аналог `trimmingCharacters(in:)` для набора символов).
    func обрезать(символы набор: Множество<Символ>) -> Строка {
        var кусок = self[...]
        while let первая = кусок.first, набор.contains(первая) {
            кусок = кусок.dropFirst()
        }
        while let последняя = кусок.last, набор.contains(последняя) {
            кусок = кусок.dropLast()
        }
        return Строка(кусок)
    }
}

// MARK: - Строка: проверки

public extension Строка {

    /// Начинается ли строка с указанного префикса (`hasPrefix(_:)`).
    func начинаетсяС(_ префикс: Строка) -> Логическое { hasPrefix(префикс) }

    /// Заканчивается ли строка указанным суффиксом (`hasSuffix(_:)`).
    func заканчиваетсяНа(_ суффикс: Строка) -> Логическое { hasSuffix(суффикс) }

    /// Есть ли внутри строки такая подстрока (`range(of:) != nil`).
    func содержитПодстроку(_ подстрока: Строка) -> Логическое {
        range(of: подстрока) != nil
    }

    /// Есть ли внутри строки такая подстрока без учёта регистра
    /// (`range(of:options: .caseInsensitive)`).
    func содержитПодстрокуБезРегистра(_ подстрока: Строка) -> Логическое {
        range(of: подстрока, options: .caseInsensitive) != nil
    }

    /// Строка пуста или состоит только из пробельных символов
    /// (`trimmingCharacters(in: .whitespacesAndNewlines).isEmpty`).
    var пустаяИлиПробелы: Логическое {
        trimmingCharacters(in: .whitespacesAndNewlines).isEmpty
    }

    /// Разбирается ли строка целиком как число (`Double(self) != nil`).
    var этоЧисло: Логическое { Дробное(self) != nil }

    /// Разбирается ли строка целиком как целое число (`Int(self) != nil`).
    var этоЦелое: Логическое { Целое(self) != nil }

    /// Равны ли строки без учёта регистра
    /// (`caseInsensitiveCompare(_:) == .orderedSame`).
    func равнаБезРегистра(_ другая: Строка) -> Логическое {
        caseInsensitiveCompare(другая) == .orderedSame
    }
}

// MARK: - Строка: поиск и замена

public extension Строка {

    /// Все вхождения подстроки заменены на новую
    /// (`replacingOccurrences(of:with:)`).
    func заменить(_ что: Строка, на новое: Строка) -> Строка {
        replacingOccurrences(of: что, with: новое)
    }

    /// Первое вхождение подстроки заменено на новую
    /// (`range(of:)` + `replacingCharacters(in:with:)`).
    func заменитьПервое(_ что: Строка, на новое: Строка) -> Строка {
        guard let место = range(of: что) else { return self }
        return replacingCharacters(in: место, with: новое)
    }

    /// Все вхождения подстроки удалены
    /// (`replacingOccurrences(of:with: "")`).
    func удалить(_ что: Строка) -> Строка {
        replacingOccurrences(of: что, with: "")
    }

    /// Номер символа, с которого начинается первое вхождение подстроки,
    /// или `ничто` (`range(of:)`).
    func индексПодстроки(_ что: Строка) -> Опционал<Целое> {
        guard let место = range(of: что) else { return nil }
        return distance(from: startIndex, to: место.lowerBound)
    }

    /// Номера символов, с которых начинаются все вхождения подстроки
    /// (повторный `range(of:range:)`).
    func всеВхождения(_ что: Строка) -> Массив<Целое> {
        guard !что.isEmpty else { return [] }
        var найденные: Массив<Целое> = []
        var откуда = startIndex
        while откуда < endIndex,
              let место = range(of: что, range: откуда..<endIndex) {
            найденные.append(distance(from: startIndex, to: место.lowerBound))
            откуда = index(after: место.lowerBound)
        }
        return найденные
    }

    /// Строка без указанного префикса, если он есть (`hasPrefix` + `dropFirst`).
    func безПрефикса(_ префикс: Строка) -> Строка {
        hasPrefix(префикс) ? Строка(dropFirst(префикс.count)) : self
    }

    /// Строка без указанного суффикса, если он есть (`hasSuffix` + `dropLast`).
    func безСуффикса(_ суффикс: Строка) -> Строка {
        hasSuffix(суффикс) ? Строка(dropLast(суффикс.count)) : self
    }
}

// MARK: - Строка: разбиение и склейка

public extension Строка {

    /// Разбить строку по строке-разделителю (`components(separatedBy:)`).
    func разделить(по разделитель: Строка) -> Массив<Строка> {
        components(separatedBy: разделитель)
    }

    /// Разбить строку по символу-разделителю (`split(separator:)`).
    func разделить(по разделитель: Символ) -> Массив<Строка> {
        split(separator: разделитель).map { Строка($0) }
    }

    /// Разбить по пробельным символам, пустые куски отброшены
    /// (`split(whereSeparator: { $0.isWhitespace })`).
    var поПробелам: Массив<Строка> { слова }

    /// Разбить на строки по переводу строки (`components(separatedBy: "\n")`).
    var поСтрокам: Массив<Строка> { строки }

    /// Склеить части, вставив между ними эту строку (`joined(separator:)`).
    func склеить<Части: Последовательность>(_ части: Части) -> Строка
    where Части.Element: СтроковыйТип {
        части.map { Строка($0) }.joined(separator: self)
    }

    /// Склеить части через разделитель (`joined(separator:)`).
    static func склеить<Части: Последовательность>(
        _ части: Части,
        разделитель: Строка = ""
    ) -> Строка where Части.Element: СтроковыйТип {
        части.map { Строка($0) }.joined(separator: разделитель)
    }
}

// MARK: - Строка: части и индексация

public extension Строка {

    /// Подстрока с символа `от` (включительно) по символ `до` (не включая)
    /// (`index(_:offsetBy:)` + срез). Границы подрезаются под длину строки.
    func подстрока(от начало: Целое, до конец: Целое) -> Строка {
        let левая = Swift.max(0, Swift.min(начало, count))
        let правая = Swift.max(левая, Swift.min(конец, count))
        let первый = index(startIndex, offsetBy: левая)
        let последний = index(startIndex, offsetBy: правая)
        return Строка(self[первый..<последний])
    }

    /// Подстрока с символа `от` и до конца строки (`dropFirst(_:)`).
    func подстрока(от начало: Целое) -> Строка {
        подстрока(от: начало, до: count)
    }

    /// Первые `сколько` символов (`prefix(_:)`).
    func первые(_ сколько: Целое) -> Строка {
        Строка(prefix(Swift.max(0, сколько)))
    }

    /// Последние `сколько` символов (`suffix(_:)`).
    func последние(_ сколько: Целое) -> Строка {
        Строка(suffix(Swift.max(0, сколько)))
    }

    /// Строка без первых `сколько` символов (`dropFirst(_:)`).
    func безПервых(_ сколько: Целое = 1) -> Строка {
        Строка(dropFirst(Swift.max(0, сколько)))
    }

    /// Строка без последних `сколько` символов (`dropLast(_:)`).
    func безПоследних(_ сколько: Целое = 1) -> Строка {
        Строка(dropLast(Swift.max(0, сколько)))
    }

    /// Символ по номеру или `ничто`, если номер за границами (`index(_:offsetBy:)`).
    func символПоИндексу(_ номер: Целое) -> Опционал<Символ> {
        guard номер >= 0, номер < count else { return nil }
        let место: Строка.Index = index(startIndex, offsetBy: номер)
        return self[место]
    }

    /// Символ по номеру (`index(_:offsetBy:)`). Номер обязан быть в границах.
    subscript(номер: Целое) -> Символ {
        let место: Строка.Index = index(startIndex, offsetBy: номер)
        return self[место]
    }

    /// Подстрока по номерам символов `от..<до` (`index(_:offsetBy:)` + срез).
    subscript(промежуток: Диапазон<Целое>) -> Строка {
        подстрока(от: промежуток.lowerBound, до: промежуток.upperBound)
    }

    /// Подстрока по номерам символов `от...до` (`index(_:offsetBy:)` + срез).
    subscript(промежуток: ЗамкнутыйДиапазон<Целое>) -> Строка {
        подстрока(от: промежуток.lowerBound, до: промежуток.upperBound + 1)
    }
}

// MARK: - Строка: дополнение и повтор

public extension Строка {

    /// Дополнить слева до нужной длины символом
    /// (`String(repeating:count:) + self`).
    func дополнитьСлева(до ширина: Целое, символом заполнитель: Символ = " ") -> Строка {
        let нехватка = ширина - count
        guard нехватка > 0 else { return self }
        return Строка(repeating: Строка(заполнитель), count: нехватка) + self
    }

    /// Дополнить справа до нужной длины символом
    /// (`self + String(repeating:count:)`).
    func дополнитьСправа(до ширина: Целое, символом заполнитель: Символ = " ") -> Строка {
        let нехватка = ширина - count
        guard нехватка > 0 else { return self }
        return self + Строка(repeating: Строка(заполнитель), count: нехватка)
    }

    /// Строка, повторённая нужное число раз (`String(repeating:count:)`).
    func повторить(_ сколько: Целое) -> Строка {
        Строка(repeating: self, count: Swift.max(0, сколько))
    }
}

// MARK: - Строка: преобразования

public extension Строка {

    /// Разбор целого числа или `ничто` (`Int(self)`).
    var вЦелое: Опционал<Целое> { Целое(self) }

    /// Разбор дробного числа или `ничто` (`Double(self)`).
    var вДробное: Опционал<Дробное> { Дробное(self) }

    /// Разбор логического значения или `ничто` (`Bool(self)`).
    var вЛогическое: Опционал<Логическое> { Логическое(self) }

    /// Байты строки в кодировке UTF-8 (`Data(self.utf8)`).
    var вДанные: Данные { Данные(utf8) }

    /// Перевёрнутая строка (`String(reversed())`).
    var перевёрнутая: Строка { Строка(reversed()) }
}

// MARK: - Символ

public extension Символ {

    /// Это буква (`isLetter`).
    var этоБуква: Логическое { isLetter }

    /// Это цифра или числовой знак (`isNumber`).
    var этоЦифра: Логическое { isNumber }

    /// Это пробельный символ (`isWhitespace`).
    var этоПробел: Логическое { isWhitespace }

    /// Это буква в верхнем регистре (`isUppercase`).
    var этоЗаглавная: Логическое { isUppercase }

    /// Это буква в нижнем регистре (`isLowercase`).
    var этоСтрочная: Логическое { isLowercase }

    /// Это буква или цифра (`isLetter || isNumber`).
    var этоБукваИлиЦифра: Логическое { isLetter || isNumber }

    /// Это знак препинания (`isPunctuation`).
    var этоЗнакПрепинания: Логическое { isPunctuation }

    /// Это перевод строки (`isNewline`).
    var этоПереводСтроки: Логическое { isNewline }

    /// Это шестнадцатеричная цифра (`isHexDigit`).
    var этоШестнадцатеричная: Логическое { isHexDigit }

    /// Символ строкой из одного символа (`String(self)`).
    var вСтроку: Строка { Строка(self) }

    /// Числовое значение символа-цифры или `ничто` (`wholeNumberValue`).
    var вЦифру: Опционал<Целое> { wholeNumberValue }

    /// Символ в верхнем регистре как строка (`uppercased()`).
    var верхнийРегистр: Строка { uppercased() }

    /// Символ в нижнем регистре как строка (`lowercased()`).
    var нижнийРегистр: Строка { lowercased() }
}

// MARK: - Подстрока

public extension Подстрока {

    /// Количество символов (`count`).
    var длина: Целое { count }

    /// Самостоятельная строка из этого куска (`String(self)`).
    var вСтроку: Строка { Строка(self) }

    /// Все символы куска массивом (`Array(self)`).
    var символы: Массив<Символ> { Array(self) }

    /// Кусок без пробелов и переводов строк по краям
    /// (`trimmingCharacters(in: .whitespacesAndNewlines)`).
    var обрезанная: Строка {
        trimmingCharacters(in: .whitespacesAndNewlines)
    }

    /// Перевёрнутая строка из этого куска (`String(reversed())`).
    var перевёрнутая: Строка { Строка(reversed()) }
}
