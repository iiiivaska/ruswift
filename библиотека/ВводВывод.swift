// ВводВывод.swift — ввод и вывод, файлы, окружение, дата и время, JSON.
//
// Правила те же, что и везде в прелюдии: русское имя — ровно тот же смысл,
// что и у английского оригинала. Никакой новой семантики, только перевод.
//
// Хозяин этого файла: печать и чтение с консоли, `ФайловаяСистема`,
// `Окружение`, расширение `Date`, `JSON`, измерение времени.

import Foundation

// MARK: - Печать

/// Напечатать значения в стандартный вывод (`print`).
/// - Parameters:
///   - элементы: значения, которые надо напечатать.
///   - разделитель: что вставлять между значениями (`separator`), по умолчанию пробел.
///   - конец: чем завершить строку (`terminator`), по умолчанию перевод строки.
public func печать(_ элементы: Любой..., разделитель: Строка = " ", конец: Строка = "\n") {
    печатьСписка(элементы, разделитель: разделитель, конец: конец)
}

/// Напечатать значения в поток ошибок (`FileHandle.standardError`).
public func печатьОшибки(_ элементы: Любой..., разделитель: Строка = " ", конец: Строка = "\n") {
    let текст = собратьСтроку(элементы, разделитель: разделитель) + конец
    FileHandle.standardError.write(Данные(текст.utf8))
}

/// Напечатать значение подробно, как при отладке (`debugPrint`).
public func отладочнаяПечать(_ элементы: Любой..., разделитель: Строка = " ", конец: Строка = "\n") {
    let текст = элементы.map { Строка(reflecting: $0) }.joined(separator: разделитель)
    print(текст, terminator: конец)
}

/// Общая часть печати: склеить и вывести (`print`).
private func печатьСписка(_ элементы: Массив<Любой>, разделитель: Строка, конец: Строка) {
    print(собратьСтроку(элементы, разделитель: разделитель), terminator: конец)
}

/// Склеить значения в строку через разделитель (`joined(separator:)`).
private func собратьСтроку(_ элементы: Массив<Любой>, разделитель: Строка) -> Строка {
    элементы.map { "\($0)" }.joined(separator: разделитель)
}

// MARK: - Чтение с консоли

/// Прочитать строку со стандартного ввода, показав приглашение (`readLine`).
/// Возвращает `ничто`, если ввод закончился.
public func ввод(_ приглашение: Строка = "") -> Опционал<Строка> {
    if !приглашение.isEmpty {
        print(приглашение, terminator: "")
    }
    return readLine()
}

/// Прочитать целое число со стандартного ввода (`readLine` + `Int.init`).
/// Возвращает `ничто`, если ввод закончился или это не число.
public func вводЦелое(_ приглашение: Строка = "") -> Опционал<Целое> {
    guard let строка = ввод(приглашение) else { return nil }
    return Целое(строка.trimmingCharacters(in: .whitespacesAndNewlines))
}

/// Прочитать дробное число со стандартного ввода (`readLine` + `Double.init`).
/// Возвращает `ничто`, если ввод закончился или это не число.
public func вводДробное(_ приглашение: Строка = "") -> Опционал<Дробное> {
    guard let строка = ввод(приглашение) else { return nil }
    return Дробное(строка.trimmingCharacters(in: .whitespacesAndNewlines))
}

// MARK: - Файловая система

/// Работа с файлами и папками (`FileManager`).
public enum ФайловаяСистема {

    /// Общий менеджер файлов (`FileManager.default`).
    public static var менеджер: FileManager { FileManager.default }

    /// Превратить путь в адрес (`URL(fileURLWithPath:)`).
    private static func адрес(_ путь: Строка) -> Адрес {
        Адрес(fileURLWithPath: путь)
    }

    /// Прочитать файл как текст в UTF-8 (`String(contentsOf:encoding:)`).
    public static func прочитатьТекст(_ путь: Строка) throws -> Строка {
        let данные = try Данные(contentsOf: адрес(путь))
        return Строка(decoding: данные, as: UTF8.self)
    }

    /// Записать текст в файл, перезаписав его (`String.write(to:atomically:encoding:)`).
    public static func записатьТекст(_ текст: Строка, в путь: Строка) throws {
        try Данные(текст.utf8).write(to: адрес(путь), options: .atomic)
    }

    /// Дописать текст в конец файла (`FileHandle.seekToEnd` + `write`).
    /// Если файла нет — он будет создан.
    public static func дописатьТекст(_ текст: Строка, в путь: Строка) throws {
        let данные = Данные(текст.utf8)
        guard менеджер.fileExists(atPath: путь) else {
            try данные.write(to: адрес(путь), options: .atomic)
            return
        }
        let дескриптор = try FileHandle(forWritingTo: адрес(путь))
        defer { try? дескриптор.close() }
        try дескриптор.seekToEnd()
        try дескриптор.write(contentsOf: данные)
    }

    /// Прочитать файл как двоичные данные (`Data(contentsOf:)`).
    public static func прочитатьДанные(_ путь: Строка) throws -> Данные {
        try Данные(contentsOf: адрес(путь))
    }

    /// Записать двоичные данные в файл (`Data.write(to:)`).
    public static func записатьДанные(_ данные: Данные, в путь: Строка) throws {
        try данные.write(to: адрес(путь), options: .atomic)
    }

    /// Есть ли файл или папка по этому пути (`fileExists(atPath:)`).
    public static func существует(_ путь: Строка) -> Логическое {
        менеджер.fileExists(atPath: путь)
    }

    /// Папка ли это (`fileExists(atPath:isDirectory:)`).
    public static func этоПапка(_ путь: Строка) -> Логическое {
        var это = ObjCBool(false)
        let есть = менеджер.fileExists(atPath: путь, isDirectory: &это)
        return есть && это.boolValue
    }

    /// Удалить файл или папку (`removeItem(atPath:)`).
    public static func удалить(_ путь: Строка) throws {
        try менеджер.removeItem(atPath: путь)
    }

    /// Создать папку вместе с промежуточными (`createDirectory(atPath:withIntermediateDirectories:)`).
    public static func создатьПапку(_ путь: Строка) throws {
        try менеджер.createDirectory(atPath: путь, withIntermediateDirectories: true)
    }

    /// Имена файлов и папок внутри папки (`contentsOfDirectory(atPath:)`).
    public static func содержимоеПапки(_ путь: Строка) throws -> Массив<Строка> {
        try менеджер.contentsOfDirectory(atPath: путь)
    }

    /// Скопировать файл или папку (`copyItem(atPath:toPath:)`).
    public static func скопировать(_ откуда: Строка, в куда: Строка) throws {
        try менеджер.copyItem(atPath: откуда, toPath: куда)
    }

    /// Переместить или переименовать файл (`moveItem(atPath:toPath:)`).
    public static func переместить(_ откуда: Строка, в куда: Строка) throws {
        try менеджер.moveItem(atPath: откуда, toPath: куда)
    }

    /// Размер файла в байтах (`attributesOfItem(atPath:)[.size]`).
    public static func размерФайла(_ путь: Строка) throws -> Целое {
        let атрибуты = try менеджер.attributesOfItem(atPath: путь)
        return (атрибуты[.size] as? NSNumber)?.intValue ?? 0
    }

    /// Текущая рабочая папка (`FileManager.currentDirectoryPath`).
    public static var текущаяПапка: Строка {
        менеджер.currentDirectoryPath
    }

    /// Домашняя папка пользователя (`NSHomeDirectory`).
    public static var домашняяПапка: Строка {
        NSHomeDirectory()
    }

    /// Папка для временных файлов (`NSTemporaryDirectory`).
    public static var временнаяПапка: Строка {
        NSTemporaryDirectory()
    }
}

// MARK: - Окружение

/// Переменные окружения и аргументы командной строки (`ProcessInfo`, `CommandLine`).
public enum Окружение {

    /// Значение переменной окружения (`ProcessInfo.environment[имя]`).
    public static func значение(_ имя: Строка) -> Опционал<Строка> {
        ProcessInfo.processInfo.environment[имя]
    }

    /// Все переменные окружения (`ProcessInfo.environment`).
    public static var переменные: Словарь<Строка, Строка> {
        ProcessInfo.processInfo.environment
    }

    /// Аргументы командной строки (`CommandLine.arguments`).
    public static var аргументы: Массив<Строка> {
        CommandLine.arguments
    }

    /// Имя процесса (`ProcessInfo.processName`).
    public static var имяПроцесса: Строка {
        ProcessInfo.processInfo.processName
    }
}

// MARK: - Дата и время

public extension Дата {

    /// Текущий момент времени (`Date()`).
    static var сейчас: Дата { Дата() }

    /// Год по текущему календарю (`Calendar.component(.year, from:)`).
    var год: Целое { Календарь.current.component(.year, from: self) }

    /// Месяц, 1…12 (`Calendar.component(.month, from:)`).
    var месяц: Целое { Календарь.current.component(.month, from: self) }

    /// День месяца (`Calendar.component(.day, from:)`).
    var день: Целое { Календарь.current.component(.day, from: self) }

    /// Час, 0…23 (`Calendar.component(.hour, from:)`).
    var час: Целое { Календарь.current.component(.hour, from: self) }

    /// Минута, 0…59 (`Calendar.component(.minute, from:)`).
    var минута: Целое { Календарь.current.component(.minute, from: self) }

    /// Секунда, 0…59 (`Calendar.component(.second, from:)`).
    var секунда: Целое { Календарь.current.component(.second, from: self) }

    /// День недели по календарю: 1 — воскресенье (`Calendar.component(.weekday, from:)`).
    var деньНедели: Целое { Календарь.current.component(.weekday, from: self) }

    /// Отформатировать дату по шаблону вроде `"dd.MM.yyyy HH:mm"` (`DateFormatter.dateFormat`).
    func форматировать(_ шаблон: Строка) -> Строка {
        let форматтер = DateFormatter()
        форматтер.dateFormat = шаблон
        return форматтер.string(from: self)
    }

    /// Дата через указанное число дней (`Calendar.date(byAdding:.day,value:to:)`).
    /// Если календарь не смог посчитать, возвращается исходная дата.
    func плюсДней(_ дней: Целое) -> Дата {
        Календарь.current.date(byAdding: .day, value: дней, to: self) ?? self
    }

    /// Дата на указанное число дней раньше (`Calendar.date(byAdding:.day,value:to:)`).
    /// Если календарь не смог посчитать, возвращается исходная дата.
    func минусДней(_ дней: Целое) -> Дата {
        Календарь.current.date(byAdding: .day, value: -дней, to: self) ?? self
    }

    /// Сколько целых дней прошло с другой даты (`Calendar.dateComponents([.day], from:to:)`).
    func разницаВДнях(с другая: Дата) -> Целое {
        Календарь.current.dateComponents([.day], from: другая, to: self).day ?? 0
    }

    /// Строка в формате ISO 8601 (`ISO8601DateFormatter.string(from:)`).
    func вСтроку() -> Строка {
        ISO8601DateFormatter().string(from: self)
    }
}

/// Текущий момент времени (`Date()`).
public func сейчас() -> Дата { Дата() }

// MARK: - JSON

/// Кодирование и раскодирование JSON (`JSONEncoder`, `JSONDecoder`).
public enum JSON {

    /// Превратить значение в строку JSON (`JSONEncoder.encode`).
    /// - Parameter красиво: расставить отступы (`.prettyPrinted`).
    public static func вСтроку<Т: Записываемый>(_ значение: Т, красиво: Логическое = false) throws -> Строка {
        let кодировщик = JSONEncoder()
        if красиво {
            кодировщик.outputFormatting = [.prettyPrinted, .sortedKeys]
        }
        let данные = try кодировщик.encode(значение)
        return Строка(decoding: данные, as: UTF8.self)
    }

    /// Разобрать строку JSON в значение указанного типа (`JSONDecoder.decode`).
    public static func изСтроки<Т: Читаемый>(_ текст: Строка, как тип: Т.Type) throws -> Т {
        try JSONDecoder().decode(тип, from: Данные(текст.utf8))
    }

    /// Превратить значение в двоичные данные JSON (`JSONEncoder.encode`).
    public static func вДанные<Т: Записываемый>(_ значение: Т, красиво: Логическое = false) throws -> Данные {
        let кодировщик = JSONEncoder()
        if красиво {
            кодировщик.outputFormatting = [.prettyPrinted, .sortedKeys]
        }
        return try кодировщик.encode(значение)
    }

    /// Разобрать двоичные данные JSON в значение указанного типа (`JSONDecoder.decode`).
    public static func изДанных<Т: Читаемый>(_ данные: Данные, как тип: Т.Type) throws -> Т {
        try JSONDecoder().decode(тип, from: данные)
    }
}

// MARK: - Измерение времени

/// Измерить, сколько секунд выполнялась работа (`ProcessInfo.systemUptime`).
public func замерить(_ работа: () throws -> Пустота) rethrows -> Дробное {
    let начало = ProcessInfo.processInfo.systemUptime
    try работа()
    return ProcessInfo.processInfo.systemUptime - начало
}
