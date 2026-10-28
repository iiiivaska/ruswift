// swift-tools-version: 5.9
// Обычный пакет SwiftPM. Ничего необычного: РуСвифт заранее превращает
// Исходники/*.рсв в Sources/Приложение/*.swift, а дальше работает Swift.

import PackageDescription

let package = Package(
    name: "МоёПриложение",
    // Прелюдия пользуется современными API Foundation и параллелизмом Swift.
    platforms: [.macOS(.v13)],
    targets: [
        // Русские имена стандартной библиотеки.
        .target(name: "Прелюдия", path: "Sources/Прелюдия"),
        // Собственно программа — переведённые .рсв файлы.
        .executableTarget(
            name: "МоёПриложение",
            dependencies: ["Прелюдия"],
            path: "Sources/МоёПриложение"
        ),
    ]
)
