// Связи.swift — русские имена для связанных типов чужих протоколов.
//
// Псевдоним переименовывает сам тип, но не то, что объявлено внутри протокола:
// `Массив` — по-русски, а его `Element` — нет. Здесь это лечится: связанному
// типу можно дать русское имя расширением, и оно работает даже в ограничениях.
//
//     расширение Массив где Элемент: Сравнимый { … }
//     функция первый<Т: Коллекция>(_ к: Т) -> Т.Элемент? { к.первый }

import Foundation

// MARK: - Связанные типы последовательностей

public extension Sequence {
    /// Тип элемента последовательности (`Element`).
    typealias Элемент = Element
    /// Тип перебирающего механизма (`Iterator`).
    typealias ТипИтератора = Iterator
}

public extension Collection {
    /// Тип индекса коллекции (`Index`).
    typealias Индекс = Index
    /// Тип расстояния между индексами (`IndexDistance` — ныне `Int`).
    typealias ТипСреза = SubSequence
}

public extension IteratorProtocol {
    /// Тип выдаваемого элемента (`Element`).
    typealias Элемент = Element
}

public extension Dictionary {
    /// Тип ключа (`Key`).
    typealias Ключ = Key
    /// Тип значения (`Value`).
    typealias Значение = Value
}

public extension Optional {
    /// Тип обёрнутого значения (`Wrapped`).
    typealias Обёрнутое = Wrapped
}

public extension Result {
    /// Тип успешного значения (`Success`).
    typealias Успех = Success
    /// Тип ошибки (`Failure`).
    typealias Провал = Failure
}

public extension RangeExpression {
    /// Тип границы диапазона (`Bound`).
    typealias Граница = Bound
}

// MARK: - Перечисления с сырым значением

public extension RawRepresentable {
    /// Сырое значение варианта (`rawValue`).
    var сырое: RawValue { rawValue }

    /// Собрать значение из сырого (`init?(rawValue:)`).
    init?(сырое: RawValue) { self.init(rawValue: сырое) }
}

/// Тип, у которого можно перечислить все варианты (`CaseIterable`).
public typealias Перечислимый = CaseIterable

public extension CaseIterable {
    /// Все варианты перечисления (`allCases`).
    static var всеСлучаи: AllCases { allCases }
}

public extension CaseIterable where AllCases: Collection {
    /// Сколько всего вариантов.
    static var сколькоСлучаев: Целое { allCases.count }
}

// MARK: - Идентифицируемые значения

public extension Identifiable {
    /// Устойчивый идентификатор значения (`id`).
    var идентификатор: ID { id }
    /// Тип идентификатора (`ID`).
    typealias ТипИдентификатора = ID
}

// MARK: - Сравнение и хеширование по-русски

public extension Comparable {
    /// Не больше другого (`<=`).
    func неБольше(_ другой: Self) -> Логическое { self <= другой }
    /// Не меньше другого (`>=`).
    func неМеньше(_ другой: Self) -> Логическое { self >= другой }
}

public extension Equatable {
    /// Отличается от другого (`!=`).
    func отличаетсяОт(_ другой: Self) -> Логическое { self != другой }
}

// MARK: - Логическое по-русски

public extension Логическое {
    /// «да» или «нет» словами — `печать` сама выводит английские true/false.
    var словами: Строка { self ? "да" : "нет" }
    /// Обратное значение (`!`).
    var наоборот: Логическое { !self }
}

// MARK: - Словарь: поиск по значению с русскими именами полей

public extension Dictionary {
    /// Пара с наибольшим ключом сравнения (`max(by:)`), поля — по-русски.
    func максимумПо<Сравнение: Сравнимый>(
        _ ключСравнения: ((ключ: Key, значение: Value)) throws -> Сравнение
    ) rethrows -> Опционал<(ключ: Key, значение: Value)> {
        try парыКлючЗначение.максимумПо(ключСравнения)
    }

    /// Пара с наименьшим ключом сравнения (`min(by:)`), поля — по-русски.
    func минимумПо<Сравнение: Сравнимый>(
        _ ключСравнения: ((ключ: Key, значение: Value)) throws -> Сравнение
    ) rethrows -> Опционал<(ключ: Key, значение: Value)> {
        try парыКлючЗначение.минимумПо(ключСравнения)
    }
}
