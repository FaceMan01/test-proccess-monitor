# Мониторинг процесса
Данный скрипт предназначен для мониторинга процесса "test" и отправления https запросов. Результаты отправления запросов, и информация о перезапуске процесса записываются в логе `/var/log/monitoring.log`.

Для запуска скрипта не забудьте добавить ему права на исполнение:

```bash
chmod +x test_process_monitor.sh
```

Чтобы мониторинг активировался при запуске системы и производился каждую минуту необходимо в директорию `/etc/systemd/system` перенести systemd Service Unit и systemd Timer Unit. Для корректной работы также необходимо перенести сам скрипт в директорию `/usr/local/bin/`:

```bash
sudo cp test-process-monitor.service /etc/systemd/system
sudo cp test-process-monitor.timer /etc/systemd/system
cp test_process_monitor.sh /usr/local/bin/
```

После этого нужно запустить таймер, который в свою очередь будет запускать сервис.

```bash
sudo systemctl enable process-monitor.timer
sudo systemctl start process-monitor.timer
``` 

Для проверки статуса таймера можно воспользоваться командой:

```bash
systemctl status process-monitor.timer
```

# Проверка
Для проверки работы можно создать тестовый процесс:

```bash
echo '#!/bin/bash' > test
echo 'sleep 300' >> test
chmod +x test
./test &
```

