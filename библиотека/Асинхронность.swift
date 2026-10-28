// Асинхронность.swift — русские имена для Swift Concurrency.
//
// Хозяин файла: `Task`, `async`/`await`, сон, группы задач, простые примитивы.
// Ничего нового не изобретаем: каждое русское имя — тонкая обёртка над
// стандартным поведением. Псевдонимы типов берутся из `Основа.swift`.

// MARK: - Сон

/// Приостановить текущую задачу на заданное число секунд (`Task.sleep(nanoseconds:)`).
/// Отрицательное значение считается нулём.
public func подождать(_ секунды: Дробное) async throws {
    let наносекунды: Беззнаковое64 = секунды <= 0
        ? 0
        : Беззнаковое64((секунды * 1_000_000_000).rounded())
    try await Task.sleep(nanoseconds: наносекунды)
}

/// Приостановить текущую задачу на заданное число миллисекунд (`Task.sleep(nanoseconds:)`).
/// Отрицательное значение считается нулём.
public func подождатьМиллисекунды(_ мс: Целое) async throws {
    let миллисекунды = мс <= 0 ? 0 : Беззнаковое64(мс)
    try await Task.sleep(nanoseconds: миллисекунды * 1_000_000)
}

// MARK: - Отмена

/// Бросить ошибку, если текущая задача отменена (`Task.checkCancellation()`).
public func проверитьОтмену() throws {
    try Task.checkCancellation()
}

// MARK: - Запуск задач

/// Запустить задачу, наследующую текущий контекст (`Task.init`).
@discardableResult
public func задача<Т: Пересылаемый>(
    _ работа: @escaping @Sendable () async -> Т
) -> Задача<Т, Никогда> {
    Task { await работа() }
}

/// Запустить задачу, которая может бросить ошибку (`Task.init`).
@discardableResult
public func задачаБросающая<Т: Пересылаемый>(
    _ работа: @escaping @Sendable () async throws -> Т
) -> Задача<Т, Ошибка> {
    Task { try await работа() }
}

/// Запустить задачу, не наследующую контекст вызывающего (`Task.detached`).
@discardableResult
public func отсоединённаяЗадача<Т: Пересылаемый>(
    _ работа: @escaping @Sendable () async -> Т
) -> Задача<Т, Никогда> {
    Task.detached { await работа() }
}

/// Запустить отсоединённую задачу, которая может бросить ошибку (`Task.detached`).
@discardableResult
public func отсоединённаяЗадачаБросающая<Т: Пересылаемый>(
    _ работа: @escaping @Sendable () async throws -> Т
) -> Задача<Т, Ошибка> {
    Task.detached { try await работа() }
}

// MARK: - Задача: общие члены

public extension Task {
    /// Дождаться результата задачи, пробрасывая её ошибку (`value`).
    var значение: Success {
        get async throws { try await self.value }
    }

    /// Дождаться завершения и получить успех или ошибку (`result`).
    var результат: Результат<Success, Failure> {
        get async { await self.result }
    }

    /// Дождаться завершения и вернуть ошибку задачи, если она была (`result`).
    var ошибкаЗадачи: Failure? {
        get async {
            switch await self.result {
            case .success:
                return nil
            case .failure(let ошибка):
                return ошибка
            }
        }
    }

    /// Отменена ли эта задача (`isCancelled`).
    var отменена: Логическое { self.isCancelled }

    /// Попросить задачу отмениться (`cancel()`).
    func отменить() { self.cancel() }
}

public extension Task where Failure == Never {
    /// Дождаться результата задачи, которая не бросает ошибок (`value`).
    var значение: Success {
        get async { await self.value }
    }
}

// MARK: - Задача: статические члены

public extension Task where Success == Never, Failure == Never {
    /// Уступить очередь другим задачам (`Task.yield()`).
    static func уступить() async {
        await Task.yield()
    }

    /// Отменена ли текущая задача (`Task.isCancelled`).
    static var отменена: Логическое { Task.isCancelled }
}

// MARK: - Параллельный запуск

/// Выполнить работы одновременно и вернуть результаты в исходном порядке
/// (`withThrowingTaskGroup`). Первая ошибка отменяет остальные работы.
public func параллельно<Т: Пересылаемый>(
    _ работы: Массив<@Sendable () async throws -> Т>
) async throws -> Массив<Т> {
    try await withThrowingTaskGroup(of: (Целое, Т).self) { группа in
        for (индекс, работа) in работы.enumerated() {
            группа.addTask { (индекс, try await работа()) }
        }
        var собранные = Массив<Опционал<Т>>(repeating: nil, count: работы.count)
        for try await (индекс, значение) in группа {
            собранные[индекс] = значение
        }
        return собранные.map { $0! }
    }
}

// MARK: - Асинхронные преобразования последовательности

public extension Sequence {
    /// Преобразовать элементы асинхронно, по одному, сохраняя порядок (`map` + `await`).
    func асинхронноеПреобразование<Т>(
        _ преобразование: (Element) async throws -> Т
    ) async rethrows -> Массив<Т> {
        var собранные = Массив<Т>()
        собранные.reserveCapacity(underestimatedCount)
        for элемент in self {
            собранные.append(try await преобразование(элемент))
        }
        return собранные
    }
}

public extension Sequence where Element: Пересылаемый {
    /// Преобразовать элементы одновременно, сохраняя порядок (`withThrowingTaskGroup`).
    func параллельноеПреобразование<Т: Пересылаемый>(
        _ преобразование: @escaping @Sendable (Element) async throws -> Т
    ) async throws -> Массив<Т> {
        let элементы = Массив(self)
        return try await withThrowingTaskGroup(of: (Целое, Т).self) { группа in
            for (индекс, элемент) in элементы.enumerated() {
                группа.addTask { (индекс, try await преобразование(элемент)) }
            }
            var собранные = Массив<Опционал<Т>>(repeating: nil, count: элементы.count)
            for try await (индекс, значение) in группа {
                собранные[индекс] = значение
            }
            return собранные.map { $0! }
        }
    }
}

// MARK: - Простой актор-пример

/// Потокобезопасный счётчик — маленький пример актора (`actor`).
public actor Счётчик {
    private var хранимое: Целое

    /// Создать счётчик с начальным значением (по умолчанию 0).
    public init(_ начальное: Целое = 0) {
        хранимое = начальное
    }

    /// Текущее значение счётчика.
    public var значение: Целое { хранимое }

    /// Увеличить счётчик и вернуть новое значение (`+=`).
    @discardableResult
    public func увеличить(на шаг: Целое = 1) -> Целое {
        хранимое += шаг
        return хранимое
    }

    /// Сбросить счётчик в ноль.
    public func сбросить() {
        хранимое = 0
    }
}
