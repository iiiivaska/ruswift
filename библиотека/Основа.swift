// Основа.swift — костяк имён РуСвифта.
//
// Здесь живут ТОЛЬКО псевдонимы типов и протоколов: это единый словарь имён,
// на который опираются все остальные файлы прелюдии. Методы и свойства
// добавляются в тематических файлах (Числа, Строки, Коллекции и т. д.).
//
// Правила именования:
//   • типы и протоколы — С Прописной Буквы;
//   • функции, методы, свойства — со строчной;
//   • никаких изменений семантики: русское имя — это ровно то же самое,
//     что и английское, просто по-русски.

import Foundation

// MARK: - Числовые типы

/// Целое число машинного размера (`Int`).
public typealias Целое = Int
/// 8-битное целое со знаком (`Int8`).
public typealias Целое8 = Int8
/// 16-битное целое со знаком (`Int16`).
public typealias Целое16 = Int16
/// 32-битное целое со знаком (`Int32`).
public typealias Целое32 = Int32
/// 64-битное целое со знаком (`Int64`).
public typealias Целое64 = Int64

/// Беззнаковое целое машинного размера (`UInt`).
public typealias Беззнаковое = UInt
/// 8-битное беззнаковое целое (`UInt8`).
public typealias Беззнаковое8 = UInt8
/// 16-битное беззнаковое целое (`UInt16`).
public typealias Беззнаковое16 = UInt16
/// 32-битное беззнаковое целое (`UInt32`).
public typealias Беззнаковое32 = UInt32
/// 64-битное беззнаковое целое (`UInt64`).
public typealias Беззнаковое64 = UInt64
/// Байт — синоним `UInt8`.
public typealias Байт = UInt8

/// Число с плавающей точкой двойной точности (`Double`).
public typealias Дробное = Double
/// Число с плавающей точкой одинарной точности (`Float`).
public typealias Дробное32 = Float
/// Число с плавающей точкой двойной точности (`Double`).
public typealias Дробное64 = Double
/// Синоним `Double` — «вещественное число».
public typealias Вещественное = Double

// MARK: - Базовые типы

/// Логическое значение: истина или ложь (`Bool`).
public typealias Логическое = Bool
/// Строка текста (`String`).
public typealias Строка = String
/// Отдельный символ (`Character`).
public typealias Символ = Character
/// Часть строки без копирования (`Substring`).
public typealias Подстрока = Substring
/// Скалярное значение Юникода (`Unicode.Scalar`).
public typealias Скаляр = Unicode.Scalar

/// Значение любого типа (`Any`).
public typealias Любой = Any
/// Значение любого ссылочного типа (`AnyObject`).
public typealias ЛюбойОбъект = AnyObject
/// Любой хешируемый (`AnyHashable`).
public typealias ЛюбойХешируемый = AnyHashable
/// Тип, значений которого не существует (`Never`).
public typealias Никогда = Never
/// Пустой кортеж — «ничего» (`Void`).
public typealias Пустота = Void

// MARK: - Контейнеры

/// Массив однотипных значений (`Array`).
public typealias Массив<Элемент> = Array<Элемент>
/// Словарь «ключ → значение» (`Dictionary`).
public typealias Словарь<Ключ: Hashable, Значение> = Dictionary<Ключ, Значение>
/// Множество уникальных значений (`Set`).
public typealias Множество<Элемент: Hashable> = Set<Элемент>
/// Необязательное значение (`Optional`).
public typealias Опционал<Обёрнутое> = Optional<Обёрнутое>
/// Успех или ошибка (`Result`).
public typealias Результат<Успех, Провал: Error> = Result<Успех, Провал>

/// Диапазон, не включающий верхнюю границу: `1..<5` (`Range`).
public typealias Диапазон<Граница: Comparable> = Range<Граница>
/// Диапазон, включающий обе границы: `1...5` (`ClosedRange`).
public typealias ЗамкнутыйДиапазон<Граница: Comparable> = ClosedRange<Граница>
/// Кусок последовательности (`ArraySlice`).
public typealias Срез<Элемент> = ArraySlice<Элемент>

// MARK: - Протоколы

/// Значения можно сравнивать на равенство (`Equatable`).
public typealias Равнимый = Equatable
/// Значения можно упорядочивать: `<`, `>` (`Comparable`).
public typealias Сравнимый = Comparable
/// Значение можно положить в множество или словарь (`Hashable`).
public typealias Хешируемый = Hashable
/// Тип может быть брошен как ошибка (`Error`).
public typealias Ошибка = Error
/// По значению можно пройтись циклом «для … в» (`Sequence`).
public typealias Последовательность = Sequence
/// Последовательность с индексами (`Collection`).
public typealias Коллекция = Collection
/// Коллекция, в которой можно менять элементы (`MutableCollection`).
public typealias ИзменяемаяКоллекция = MutableCollection
/// Коллекция, по которой можно идти в обе стороны (`BidirectionalCollection`).
public typealias ДвунаправленнаяКоллекция = BidirectionalCollection
/// Коллекция с произвольным доступом (`RandomAccessCollection`).
public typealias КоллекцияПроизвольногоДоступа = RandomAccessCollection
/// Механизм перебора последовательности (`IteratorProtocol`).
public typealias Итератор = IteratorProtocol
/// У значения есть текстовое описание (`CustomStringConvertible`).
public typealias ТекстовоПредставимый = CustomStringConvertible
/// Значение умеет описывать себя для отладки (`CustomDebugStringConvertible`).
public typealias ОтладочноПредставимый = CustomDebugStringConvertible
/// Тип можно сохранять и восстанавливать (`Codable`).
public typealias Кодируемый = Codable
/// Тип можно сохранять (`Encodable`).
public typealias Записываемый = Encodable
/// Тип можно восстанавливать (`Decodable`).
public typealias Читаемый = Decodable
/// У значения есть устойчивый идентификатор (`Identifiable`).
public typealias Идентифицируемый = Identifiable
/// Тип можно создать «пустым» (`ExpressibleByNilLiteral` и родня — здесь общий случай).
public typealias ВыразимыйЦелымЛитералом = ExpressibleByIntegerLiteral
/// Тип выразим строковым литералом (`ExpressibleByStringLiteral`).
public typealias ВыразимыйСтроковымЛитералом = ExpressibleByStringLiteral
/// Тип выразим литералом массива (`ExpressibleByArrayLiteral`).
public typealias ВыразимыйМассивом = ExpressibleByArrayLiteral
/// Целочисленный тип (`BinaryInteger`).
public typealias ЦелочисленныйТип = BinaryInteger
/// Тип с плавающей точкой (`BinaryFloatingPoint`).
public typealias ДробныйТип = BinaryFloatingPoint
/// Числовой тип (`Numeric`).
public typealias Числовой = Numeric
/// Числовой тип со знаком (`SignedNumeric`).
public typealias ЧисловойСоЗнаком = SignedNumeric
/// Тип, безопасный для передачи между задачами (`Sendable`).
public typealias Пересылаемый = Sendable
/// Строковый протокол (`StringProtocol`).
public typealias СтроковыйТип = StringProtocol
/// Диапазонное выражение (`RangeExpression`).
public typealias ДиапазонноеВыражение = RangeExpression

// MARK: - Асинхронность и время (типы)

/// Асинхронная задача (`Task`).
public typealias Задача<Успех: Sendable, Провал: Error> = Task<Успех, Провал>
/// Актор, изолирующий состояние (`Actor`).
public typealias ТипАктора = Actor
/// Продолжительность (`Duration`).
public typealias Продолжительность = Duration
/// Дата и время (`Date`).
public typealias Дата = Date
/// Календарь (`Calendar`).
public typealias Календарь = Calendar
/// Часовой пояс (`TimeZone`).
public typealias ЧасовойПояс = TimeZone
/// Адрес ресурса (`URL`).
public typealias Адрес = URL
/// Двоичные данные (`Data`).
public typealias Данные = Data
