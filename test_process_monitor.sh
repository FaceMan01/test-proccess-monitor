#!/bin/bash

PROCESS_NAME="test"
API_ENDPOINT="https://test.com/monitoring/test/api"
LOG_FILE="/var/log/monitoring.log"
PID_FILE="/var/run/test_process.pid"

# Логирование
log() {
    echo "$(date -u --iso-8601=seconds) - $1" >> "${LOG_FILE}"
}

# Проверяем, существует ли файл лога и есть ли права на запись
if ! touch "${LOG_FILE}" 2>/dev/null; then
    echo "Ошибка: Невозможно создать или записать в лог-файл ${LOG_FILE}. Проверьте права доступа." >&2
    exit 1
fi

chmod 640 "${LOG_FILE}"

# Узнаем PID процесса
CURRENT_PID=$(pgrep -xo "${PROCESS_NAME}")

# Проверяем, запущен ли процесс
if [ -z "${CURRENT_PID}" ]; then
    # Если не запушен и PID-файл существует, значит процесс был завршен
    if [ -f "${PID_FILE}" ]; then
        log "Процесс '${PROCESS_NAME}' остановлен (ранее имел PID $(cat ${PID_FILE}))."
        rm "${PID_FILE}"
    fi
    exit 0
fi

# Проверяем, был ли процесс перезапущен
if [ -f "${PID_FILE}" ]; then
    # PID-файл существует, читаем из него старый PID
    STORED_PID=$(cat "${PID_FILE}")
    if [ "${CURRENT_PID}" != "${STORED_PID}" ]; then
        # PID изменился, значит процесс был перезапущен
        log "Обнаружен перезапуск процесса '${PROCESS_NAME}'. Старый PID: ${STORED_PID}, Новый PID: ${CURRENT_PID}."
        # Обновляем PID в файле
        echo "${CURRENT_PID}" > "${PID_FILE}"
    fi
else
    # PID-файла нет, значит это первый запуск нашего скрипта при работающем процессе
    log "Процесс '${PROCESS_NAME}' обнаружен с PID: ${CURRENT_PID}. Начинаем мониторинг."
    echo "${CURRENT_PID}" > "${PID_FILE}"
fi

# Отправляем запрос на эндпоинт мониторинга
if ! curl -sf --connect-timeout 5 --max-time 10 -o /dev/null "${API_ENDPOINT}"; then
    # При ошибке указываем это в логе
    log "Ошибка: Не удалось связаться с сервером мониторинга ${API_ENDPOINT}. Код выхода curl: $?."
fi

exit 0