// Опционалы.swift — опционалы, результаты и ошибки по-русски.
//
// Хозяин типов: `Optional`, `Result`, `Error`.
// Никакой новой семантики: каждое русское имя — тонкая обёртка над оригиналом.

import Foundation

// MARK: - Опционал

public extension Optional {

    /// Значение есть, то есть не `nil` (`!= nil`).
    var естьЗначение: Логическое {
        if case .some = self { return true }
        return false
    }

    /// Значения нет, то есть `nil` (`== nil`).
    var нетЗначения: Логическое {
        if case .some = self { return false }
        return true
    }

    /// Значение или запасное, если его нет (оператор `??`).
    func значениеИли(_ запасное: @autoclosure () throws -> Wrapped) rethrows -> Wrapped {
        if let значение = self { return значение }
        return try запасное()
    }

    /// Достать значение или бросить ошибку, если его нет (аналог `!`, но безопасный).
    func развернуть() throws -> Wrapped {
        guard let значение = self else {
            throw ПростаяОшибка("Попытка развернуть пустой опционал типа \(Wrapped.self)")
        }
        return значение
    }

    /// Преобразовать значение, если оно есть (`map`).
    func еслиЕсть<Другое>(_ преобразование: (Wrapped) throws -> Другое) rethrows -> Опционал<Другое> {
        try map(преобразование)
    }

    /// Преобразовать значение в другой опционал и «схлопнуть» вложенность (`flatMap`).
    func еслиЕстьРазвернуть<Другое>(
        _ преобразование: (Wrapped) throws -> Опционал<Другое>
    ) rethrows -> Опционал<Другое> {
        try flatMap(преобразование)
    }

    /// Выполнить действие, если значение есть (аналог `if let`).
    func приНаличии(_ действие: (Wrapped) throws -> Пустота) rethrows {
        if let значение = self { try действие(значение) }
    }

    /// Опционал без значения (`nil`).
    static var отсутствует: Опционал<Wrapped> { nil }
}

// MARK: - Результат

public extension Result {

    /// Результат — успех (`case .success`).
    var успешный: Логическое {
        if case .success = self { return true }
        return false
    }

    /// Результат — неудача (`case .failure`).
    var неудачный: Логическое {
        if case .failure = self { return true }
        return false
    }

    /// Значение успеха или `nil` (`try? get()`).
    var значение: Опционал<Success> {
        if case .success(let значение) = self { return значение }
        return nil
    }

    /// Ошибка неудачи или `nil`.
    var ошибка: Опционал<Failure> {
        if case .failure(let ошибка) = self { return ошибка }
        return nil
    }

    /// Выполнить действие при успехе; возвращает сам результат для цепочек.
    @discardableResult
    func приУспехе(_ действие: (Success) throws -> Пустота) rethrows -> Self {
        if case .success(let значение) = self { try действие(значение) }
        return self
    }

    /// Выполнить действие при ошибке; возвращает сам результат для цепочек.
    @discardableResult
    func приОшибке(_ действие: (Failure) throws -> Пустота) rethrows -> Self {
        if case .failure(let ошибка) = self { try действие(ошибка) }
        return self
    }

    /// Достать значение успеха или бросить ошибку (`get()`).
    func получитьЗначение() throws -> Success {
        try get()
    }

    /// Превратить результат в опционал успеха (`try? get()`).
    var вОпционал: Опционал<Success> {
        значение
    }
}

// MARK: - Ошибки

public extension Error {

    /// Человекочитаемое описание ошибки (`localizedDescription`).
    var описание: Строка { localizedDescription }
}

/// Ошибка с русской текстовой причиной (`Error` + `CustomStringConvertible`).
public protocol ОписаннаяОшибка: Ошибка, ТекстовоПредставимый {
    /// Причина ошибки — текст для человека.
    var причина: Строка { get }
}

public extension ОписаннаяОшибка {

    /// Текстовое представление — это причина (`description`).
    var description: Строка { причина }
}

/// Простейшая ошибка: только текст причины.
public struct ПростаяОшибка: ОписаннаяОшибка {

    /// Причина ошибки — текст для человека.
    public let причина: Строка

    /// Создать ошибку с указанной причиной.
    public init(_ причина: Строка) {
        self.причина = причина
    }
}

/// Создать простую ошибку с текстом (`ПростаяОшибка(текст)`).
public func ошибка(_ текст: Строка) -> ПростаяОшибка {
    ПростаяОшибка(текст)
}

/// Бросить `ПростаяОшибка`, если условие не выполнено (проверка с сообщением).
public func проверить(_ условие: Логическое, иначе сообщение: Строка) throws {
    if !условие { throw ПростаяОшибка(сообщение) }
}

// MARK: - Утверждения и завершение программы

/// Проверка, работающая только в отладочной сборке (`assert`).
public func утверждать(
    _ условие: @autoclosure () -> Логическое,
    _ сообщение: @autoclosure () -> Строка = Строка(),
    файл: StaticString = #file,
    номерСтроки: Беззнаковое = #line
) {
    assert(условие(), сообщение(), file: файл, line: номерСтроки)
}

/// Проверка, работающая в любой сборке (`precondition`).
public func предусловие(
    _ условие: @autoclosure () -> Логическое,
    _ сообщение: @autoclosure () -> Строка = Строка(),
    файл: StaticString = #file,
    номерСтроки: Беззнаковое = #line
) {
    precondition(условие(), сообщение(), file: файл, line: номерСтроки)
}

/// Немедленно уронить программу с сообщением (`fatalError`).
public func неисполнимо(
    _ сообщение: @autoclosure () -> Строка = Строка(),
    файл: StaticString = #file,
    номерСтроки: Беззнаковое = #line
) -> Никогда {
    fatalError(сообщение(), file: файл, line: номерСтроки)
}

/// Завершить процесс с кодом возврата (`exit`).
public func выход(_ код: Целое32 = 0) -> Никогда {
    exit(код)
}
