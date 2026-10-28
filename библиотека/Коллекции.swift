// Коллекции.swift — русские имена для последовательностей, коллекций,
// массивов и диапазонов.
//
// Этот файл — хозяин ОБЩИХ имён коллекций. Всё, что объявлено здесь на
// `Sequence` и `Collection`, автоматически достаётся строкам, словарям,
// множествам, диапазонам и срезам. Никакой новой семантики: каждое имя —
// тонкая обёртка над стандартным методом.

import Foundation

// MARK: - Последовательность: перебор и преобразования

public extension Sequence {

    /// Применить преобразование к каждому элементу (`map`).
    func преобразовать<Результат>(
        _ преобразование: (Element) throws -> Результат
    ) rethrows -> Массив<Результат> {
        try map(преобразование)
    }

    /// Преобразовать и выбросить `ничто` (`compactMap`).
    func сжать<Результат>(
        _ преобразование: (Element) throws -> Опционал<Результат>
    ) rethrows -> Массив<Результат> {
        try compactMap(преобразование)
    }

    /// Преобразовать в последовательности и склеить их в один массив (`flatMap`).
    func развернуть<Внутренняя: Последовательность>(
        _ преобразование: (Element) throws -> Внутренняя
    ) rethrows -> Массив<Внутренняя.Element> {
        try flatMap(преобразование)
    }

    /// Оставить только элементы, удовлетворяющие условию (`filter`).
    func отфильтровать(
        _ условие: (Element) throws -> Логическое
    ) rethrows -> Массив<Element> {
        try filter(условие)
    }

    /// Свернуть последовательность в одно значение (`reduce`).
    func свернуть<Накопитель>(
        _ начальное: Накопитель,
        _ шаг: (Накопитель, Element) throws -> Накопитель
    ) rethrows -> Накопитель {
        try reduce(начальное, шаг)
    }

    /// Свернуть, изменяя накопитель на месте (`reduce(into:_:)`).
    func свернуть<Накопитель>(
        начиная начальное: Накопитель,
        _ шаг: (inout Накопитель, Element) throws -> Пустота
    ) rethrows -> Накопитель {
        try reduce(into: начальное, шаг)
    }

    /// Выполнить действие для каждого элемента (`forEach`).
    func дляКаждого(_ действие: (Element) throws -> Пустота) rethrows {
        try forEach(действие)
    }

    /// Есть ли элемент, удовлетворяющий условию (`contains(where:)`).
    func содержитГде(_ условие: (Element) throws -> Логическое) rethrows -> Логическое {
        try contains(where: условие)
    }

    /// Все ли элементы удовлетворяют условию (`allSatisfy`).
    func всеУдовлетворяют(_ условие: (Element) throws -> Логическое) rethrows -> Логическое {
        try allSatisfy(условие)
    }

    /// Ни один элемент не удовлетворяет условию (`!contains(where:)`).
    func никтоНеУдовлетворяет(_ условие: (Element) throws -> Логическое) rethrows -> Логическое {
        try !contains(where: условие)
    }

    /// Первый элемент, удовлетворяющий условию (`first(where:)`).
    func первыйГде(_ условие: (Element) throws -> Логическое) rethrows -> Опционал<Element> {
        try first(where: условие)
    }

    /// Последний элемент, удовлетворяющий условию (`last(where:)`).
    func последнийГде(_ условие: (Element) throws -> Логическое) rethrows -> Опционал<Element> {
        var найденный: Опционал<Element> = nil
        for элемент in self {
            if try условие(элемент) { найденный = элемент }
        }
        return найденный
    }

    /// Сколько элементов удовлетворяют условию (`count(where:)`).
    func количествоГде(_ условие: (Element) throws -> Логическое) rethrows -> Целое {
        var счёт: Целое = 0
        for элемент in self {
            if try условие(элемент) { счёт += 1 }
        }
        return счёт
    }

    /// Пары «индекс, значение» (`enumerated`).
    var перечисленный: Массив<(индекс: Целое, значение: Element)> {
        enumerated().map { (индекс: $0.offset, значение: $0.element) }
    }

    /// Элементы в обратном порядке (`reversed`).
    var обратный: Массив<Element> {
        reversed()
    }

    /// Первые `сколько` элементов (`prefix`).
    func префикс(_ сколько: Целое) -> Массив<Element> {
        Массив(prefix(сколько))
    }

    /// Начальные элементы, пока выполняется условие (`prefix(while:)`).
    func префиксПока(_ условие: (Element) throws -> Логическое) rethrows -> Массив<Element> {
        try Массив(prefix(while: условие))
    }

    /// Последние `сколько` элементов (`suffix`).
    func суффикс(_ сколько: Целое) -> Массив<Element> {
        Массив(suffix(сколько))
    }

    /// Пропустить первые `сколько` элементов (`dropFirst`).
    func пропустить(_ сколько: Целое = 1) -> Массив<Element> {
        Массив(dropFirst(сколько))
    }

    /// Пропускать элементы, пока выполняется условие (`drop(while:)`).
    func пропуститьПока(_ условие: (Element) throws -> Логическое) rethrows -> Массив<Element> {
        try Массив(drop(while: условие))
    }

    /// Отбросить последние `сколько` элементов (`dropLast`).
    func пропуститьСКонца(_ сколько: Целое = 1) -> Массив<Element> {
        Массив(dropLast(сколько))
    }

    /// Элементы в случайном порядке (`shuffled`).
    var перемешанный: Массив<Element> {
        shuffled()
    }

    /// Сгруппировать элементы по ключу (`Dictionary(grouping:by:)`).
    func сгруппировать<Ключ: Хешируемый>(
        по ключ: (Element) throws -> Ключ
    ) rethrows -> Словарь<Ключ, Массив<Element>> {
        try Словарь(grouping: self, by: ключ)
    }

    /// Отсортировать по правилу сравнения (`sorted(by:)`).
    func отсортированныйПо(
        _ сравнение: (Element, Element) throws -> Логическое
    ) rethrows -> Массив<Element> {
        try sorted(by: сравнение)
    }

    /// Отсортировать по возрастанию ключа (`sorted(by:)` по ключу).
    func отсортированныйПо<Ключ: Сравнимый>(
        _ ключ: (Element) throws -> Ключ
    ) rethrows -> Массив<Element> {
        try sorted { try ключ($0) < ключ($1) }
    }

    /// Элемент с наибольшим ключом (`max(by:)`).
    func максимумПо<Ключ: Сравнимый>(
        _ ключ: (Element) throws -> Ключ
    ) rethrows -> Опционал<Element> {
        try self.max { try ключ($0) < ключ($1) }
    }

    /// Элемент с наименьшим ключом (`min(by:)`).
    func минимумПо<Ключ: Сравнимый>(
        _ ключ: (Element) throws -> Ключ
    ) rethrows -> Опционал<Element> {
        try self.min { try ключ($0) < ключ($1) }
    }
}

// MARK: - Последовательность: сравнимые элементы

public extension Sequence where Element: Сравнимый {

    /// Отсортированные по возрастанию элементы (`sorted`).
    var отсортированный: Массив<Element> {
        sorted()
    }

    /// Наибольший элемент (`max`).
    var максимум: Опционал<Element> {
        self.max()
    }

    /// Наименьший элемент (`min`).
    var минимум: Опционал<Element> {
        self.min()
    }
}

// MARK: - Последовательность: равнимые элементы

public extension Sequence where Element: Равнимый {

    /// Есть ли такой элемент (`contains`).
    func содержит(_ элемент: Element) -> Логическое {
        contains(where: { $0 == элемент })
    }
}

// MARK: - Последовательность: числа

public extension Sequence where Element: AdditiveArithmetic {

    /// Сумма всех элементов (`reduce(.zero, +)`).
    var сумма: Element {
        reduce(.zero, +)
    }
}

// MARK: - Последовательность: хешируемые элементы

public extension Sequence where Element: Хешируемый {

    /// Элементы без повторов, порядок первых вхождений сохраняется.
    var уникальные: Массив<Element> {
        var виденные = Множество<Element>()
        var результат = Массив<Element>()
        for элемент in self where виденные.insert(элемент).inserted {
            результат.append(элемент)
        }
        return результат
    }
}

// MARK: - Последовательность: склейка

public extension Sequence where Element: Последовательность {

    /// Склеить вложенные последовательности в один массив (`joined`).
    var объединённый: Массив<Element.Element> {
        Массив(joined())
    }
}

public extension Sequence where Element: СтроковыйТип {

    /// Склеить строки через разделитель (`joined(separator:)`).
    func объединённый(разделитель: Строка) -> Строка {
        joined(separator: разделитель)
    }
}

// MARK: - Коллекция: размер и доступ

public extension Collection {

    /// Количество элементов (`count`).
    var количество: Целое { count }

    /// Нет ли элементов (`isEmpty`).
    var пусто: Логическое { isEmpty }

    /// Первый элемент или `ничто` (`first`).
    var первый: Опционал<Element> { first }

    /// Все допустимые индексы (`indices`).
    var индексы: Indices { indices }

    /// Случайный элемент или `ничто` (`randomElement`).
    var случайныйЭлемент: Опционал<Element> {
        randomElement()
    }

    /// Часть коллекции по диапазону индексов (`self[диапазон]`).
    func срез(_ диапазон: Диапазон<Index>) -> SubSequence {
        self[диапазон]
    }

    /// Безопасный доступ по индексу: `ничто` вместо падения.
    subscript(безопасно индекс: Index) -> Опционал<Element> {
        indices.contains(индекс) ? self[индекс] : nil
    }

    /// Безопасный доступ по индексу: `ничто` вместо падения.
    func элементПо(_ индекс: Index) -> Опционал<Element> {
        indices.contains(индекс) ? self[индекс] : nil
    }

    /// Разбить на куски длиной `размер` (последний может быть короче).
    func разбитьНа(_ размер: Целое) -> Массив<Массив<Element>> {
        guard размер > 0 else { return [] }
        var куски = Массив<Массив<Element>>()
        var кусок = Массив<Element>()
        кусок.reserveCapacity(размер)
        for элемент in self {
            кусок.append(элемент)
            if кусок.count == размер {
                куски.append(кусок)
                кусок.removeAll(keepingCapacity: true)
            }
        }
        if !кусок.isEmpty { куски.append(кусок) }
        return куски
    }

    /// Индекс первого элемента, удовлетворяющего условию (`firstIndex(where:)`).
    func первыйИндексГде(
        _ условие: (Element) throws -> Логическое
    ) rethrows -> Опционал<Index> {
        try firstIndex(where: условие)
    }
}

public extension Collection where Element: Равнимый {

    /// Индекс первого такого элемента (`firstIndex(of:)`).
    func первыйИндекс(_ элемент: Element) -> Опционал<Index> {
        firstIndex(of: элемент)
    }
}

// MARK: - Двунаправленная коллекция

public extension BidirectionalCollection {

    /// Последний элемент или `ничто` (`last`).
    var последний: Опционал<Element> { last }

    /// Индекс последнего элемента, удовлетворяющего условию (`lastIndex(where:)`).
    func последнийИндексГде(
        _ условие: (Element) throws -> Логическое
    ) rethrows -> Опционал<Index> {
        try lastIndex(where: условие)
    }
}

public extension BidirectionalCollection where Element: Равнимый {

    /// Индекс последнего такого элемента (`lastIndex(of:)`).
    func последнийИндекс(_ элемент: Element) -> Опционал<Index> {
        lastIndex(of: элемент)
    }
}

// MARK: - Массив: изменение на месте

public extension Массив {

    /// Добавить элемент в конец (`append`).
    mutating func добавить(_ элемент: Element) {
        append(элемент)
    }

    /// Добавить все элементы другого массива (`append(contentsOf:)`).
    mutating func добавитьВсе(_ другие: Массив<Element>) {
        append(contentsOf: другие)
    }

    /// Вставить элемент по индексу (`insert(_:at:)`).
    mutating func вставить(_ элемент: Element, по индекс: Целое) {
        insert(элемент, at: индекс)
    }

    /// Удалить элемент по индексу и вернуть его (`remove(at:)`).
    @discardableResult
    mutating func удалитьПо(_ индекс: Целое) -> Element {
        remove(at: индекс)
    }

    /// Удалить и вернуть первый элемент (`removeFirst`).
    @discardableResult
    mutating func удалитьПервый() -> Element {
        removeFirst()
    }

    /// Удалить и вернуть последний элемент (`removeLast`).
    @discardableResult
    mutating func удалитьПоследний() -> Element {
        removeLast()
    }

    /// Удалить все элементы (`removeAll`).
    mutating func удалитьВсе() {
        removeAll()
    }

    /// Удалить элементы, удовлетворяющие условию (`removeAll(where:)`).
    mutating func удалитьГде(_ условие: (Element) throws -> Логическое) rethrows {
        try removeAll(where: условие)
    }

    /// Перевернуть массив на месте (`reverse`).
    mutating func перевернуть() {
        reverse()
    }

    /// Отсортировать на месте по правилу сравнения (`sort(by:)`).
    mutating func отсортироватьПо(
        _ сравнение: (Element, Element) throws -> Логическое
    ) rethrows {
        try sort(by: сравнение)
    }

    /// Отсортировать на месте по возрастанию ключа (`sort(by:)` по ключу).
    mutating func отсортироватьПо<Ключ: Сравнимый>(
        ключ: (Element) throws -> Ключ
    ) rethrows {
        try sort { try ключ($0) < ключ($1) }
    }

    /// Перемешать на месте (`shuffle`).
    mutating func перемешать() {
        shuffle()
    }

    /// Поменять местами элементы с двумя индексами (`swapAt`).
    mutating func поменятьМестами(_ первый: Целое, _ второй: Целое) {
        swapAt(первый, второй)
    }
}

public extension Массив where Element: Сравнимый {

    /// Отсортировать на месте по возрастанию (`sort`).
    mutating func отсортировать() {
        sort()
    }
}

// MARK: - Диапазоны

public extension Диапазон {

    /// Нижняя граница, включительно (`lowerBound`).
    var начало: Bound { lowerBound }

    /// Верхняя граница, не включительно (`upperBound`).
    var конец: Bound { upperBound }

    /// Попадает ли значение в диапазон (`contains`).
    func включает(_ значение: Bound) -> Логическое {
        contains(значение)
    }
}

public extension ЗамкнутыйДиапазон {

    /// Нижняя граница, включительно (`lowerBound`).
    var начало: Bound { lowerBound }

    /// Верхняя граница, включительно (`upperBound`).
    var конец: Bound { upperBound }

    /// Попадает ли значение в диапазон (`contains`).
    func включает(_ значение: Bound) -> Логическое {
        contains(значение)
    }
}

// MARK: - Глобальные функции

/// Пары из двух последовательностей, длиной по короткой (`zip`).
public func парами<Первая: Последовательность, Вторая: Последовательность>(
    _ первая: Первая,
    _ вторая: Вторая
) -> Массив<(Первая.Element, Вторая.Element)> {
    Массив(zip(первая, вторая))
}

/// Массив из одного и того же значения (`Array(repeating:count:)`).
public func повторяя<Значение>(_ значение: Значение, раз сколько: Целое) -> Массив<Значение> {
    Массив(repeating: значение, count: сколько)
}
