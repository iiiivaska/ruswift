#!/bin/sh
# Переводим .рсв в Swift и собираем пакет обычным swift build.
# (имена переменных латиницей — /bin/sh не умеет кириллические)
set -e
here=$(cd "$(dirname "$0")" && pwd)
root=$(cd "$here/../.." && pwd)
cd "$here"

mkdir -p Sources/Прелюдия Sources/МоёПриложение
cp "$root"/библиотека/*.swift Sources/Прелюдия/

for src in Исходники/*.рсв; do
    name=$(basename "$src" .рсв)
    "$root/бин/руссвифт" перевести "$src" --шапка -о "Sources/МоёПриложение/$name.swift" -т
    echo "переведено: $src → Sources/МоёПриложение/$name.swift"
done

swift build "$@"
echo "собрано: $(swift build --show-bin-path)/МоёПриложение"
