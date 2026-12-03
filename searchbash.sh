#!/bin/bash

# --- Настройки ---
ROOT="lab_project"
SEARCH_WORD="Ver"
OUT="z.log"

# Проверка: существует ли папка
if [ ! -d "$ROOT" ]; then
    echo "ОШИБКА: Папка '$ROOT' не найдена!"
    echo "Сначала запустите ./make_project.sh"
    exit 1
fi

# --- 1. Шапка отчета ---
echo "==================================================" > "$OUT"
echo "Отчёт о поиске" >> "$OUT"
echo "==================================================" >> "$OUT"
echo "Дата и время:     $(date '+%Y-%m-%d %H:%M:%S')" >> "$OUT"
echo "Пользователь:     $(whoami)" >> "$OUT"
echo "Компьютер:        $(hostname)" >> "$OUT"
echo "Рабочий каталог:  $(pwd)" >> "$OUT"
echo "Лог-файл:         $OUT" >> "$OUT"
echo "Искомый фрагмент: \"$SEARCH_WORD\"" >> "$OUT"
echo "--------------------------------------------------" >> "$OUT"
echo "" >> "$OUT"

# --- 2. Поиск файлов ---
# Добавлен "./" перед ROOT, чтобы в логе пути были вида ./lab_project/...
ALL_FILES=$(find "./$ROOT" -name "*.txt" | sort)
TOTAL_FILES=$(echo "$ALL_FILES" | grep -c .)

echo "Найдено .txt-файлов: $TOTAL_FILES" >> "$OUT"
echo "" >> "$OUT"

# --- 3. Обработка файлов ---
echo "$ALL_FILES" | while IFS= read -r FILE; do
    [ -z "$FILE" ] && continue
    
    # Ищем совпадения и запоминаем номера строк
    MATCHES=$(grep -n "$SEARCH_WORD" "$FILE")
    
    if [ -n "$MATCHES" ]; then
        COUNT=$(echo "$MATCHES" | grep -c .)
        
        echo "Файл: $FILE" >> "$OUT"
        echo "  Совпадений: $COUNT" >> "$OUT"
        echo "  Строки:" >> "$OUT"
        # Выводим найденные строки с отступом
        echo "$MATCHES" | while IFS= read -r line; do
            echo "    $line" >> "$OUT"
        done
        echo "" >> "$OUT"
    else
        echo "Файл: $FILE" >> "$OUT"
        echo "  Совпадений: 0" >> "$OUT"
        echo "" >> "$OUT"
    fi
done

# Пересчитываем итоги для сводки (из-за особенностей работы while в подоболочке)
FILES_WITH_MATCHES=$(grep -c "Совпадений: [1-9]" "$OUT" 2>/dev/null || echo 0)
TOTAL_MATCHES=$(grep -h "$SEARCH_WORD" $(find "./$ROOT" -name "*.txt") 2>/dev/null | wc -l)

# --- 4. Сводка ---
echo "==================================================" >> "$OUT"
echo "Сводка" >> "$OUT"
echo "==================================================" >> "$OUT"
echo "Всего .txt-файлов проверено:         $TOTAL_FILES" >> "$OUT"
echo "Файлов с совпадениями:               $FILES_WITH_MATCHES" >> "$OUT"
echo "Всего строк с фрагментом \"$SEARCH_WORD\": $TOTAL_MATCHES" >> "$OUT"
echo "" >> "$OUT"
echo "Результат: найдено $TOTAL_MATCHES совпадений." >> "$OUT"

echo "Готово! Отчет сохранен в $OUT"