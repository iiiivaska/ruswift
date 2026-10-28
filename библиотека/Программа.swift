// Программа.swift — точка входа и особые протоколы языка.

import Foundation

/// Точка входа программы по-русски.
///
/// ```
/// @главный
/// структура Программа: ГлавнаяПрограмма {
///     статично функция главная() асинх бросает { … }
/// }
/// ```
/// Атрибут `@главный` требует от типа `static func main()`; протокол выдаёт его
/// сам и зовёт русскую `главная()`.
public protocol ГлавнаяПрограмма {
    /// Точка входа (`main`).
    static func главная() async throws
}

public extension ГлавнаяПрограмма {
    /// Мост к `@main` — вызывает `главная()`.
    static func main() async throws {
        try await главная()
    }
}

/// Тип, значения которого можно копировать (`Copyable`).
public typealias Копируемый = Copyable
/// Тип, значения которого не обязаны жить вечно (`Escapable`).
public typealias Убегаемый = Escapable
/// Тип, копируемый побитово (`BitwiseCopyable`).
public typealias ПобитовоКопируемый = BitwiseCopyable
/// Протокол актора (`Actor`) — для `изолированно (любой Актор)?`.
public typealias Актор = Actor
/// Глобальный актор (`GlobalActor`).
public typealias ГлобальныйАкторТип = GlobalActor
