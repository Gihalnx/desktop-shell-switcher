# Desktop Shell Switcher for Hyprland

![Super+F12 переключает Serpantinum на Noctalia и обратно](assets/demo.gif)

**Super+F12** · Serpantinum → Noctalia → Serpantinum · [Смотреть MP4 в 1080p](assets/demo.mp4?raw=true)

**Super+F12** переключает оболочки рабочего стола в текущей сессии Hyprland. Порядок задаётся в конфиге. Переключатель запоминает последнюю выбранную оболочку и возвращает предыдущую, если новая не запустилась.

Cycle desktop shells inside Hyprland with **Super+F12**. Edit `order` and `units` in the Bash config to choose the shells and their order. The examples use Noctalia and a Quickshell configuration.

## Установка

Понадобятся Hyprland, Bash, пользовательский systemd, `flock` из util-linux и уже установленные оболочки. Для примеров ниже нужны [Noctalia 5](https://docs.noctalia.dev/noctalia/) и [Quickshell с конфигурацией](https://quickshell.org/docs/v0.3.0/guide/introduction/). `notify-send` из libnotify добавляет уведомление о переключении.

```bash
git clone https://github.com/Gihalnx/desktop-shell-switcher.git
cd desktop-shell-switcher

config_home="${XDG_CONFIG_HOME:-$HOME/.config}"
install -Dm755 desktop-shell-switcher "$HOME/.local/bin/desktop-shell-switcher"
mkdir -p "$config_home/desktop-shell-switcher" "$config_home/systemd/user"
cp -n examples/config.bash "$config_home/desktop-shell-switcher/config.bash"
cp -n examples/*.service "$config_home/systemd/user/"
```

В примере Quickshell путь к оболочке — `$XDG_CONFIG_HOME/quickshell/my-shell/shell.qml` (`~/.config/quickshell/my-shell/shell.qml` по умолчанию). Укажи свой путь в `desktop-shell-quickshell.service` и в функции `ready_quickshell` в `config.bash`.

Убери отдельный автозапуск оболочек, которыми будет управлять переключатель, включая старые `exec-once` и включённые пользовательские сервисы. После установки или правок файлов `.service` выполни:

```bash
systemctl --user daemon-reload
```

В `hyprland.lua` добавь:

```lua
hl.bind("SUPER + F12", hl.dsp.exec_cmd("~/.local/bin/desktop-shell-switcher toggle"))
hl.on("hyprland.start", function()
    hl.exec_cmd("~/.local/bin/desktop-shell-switcher apply")
end)
```

Для конфигурации Hyprland на Hyprlang (`hyprland.conf`):

```ini
bind = SUPER, F12, exec, ~/.local/bin/desktop-shell-switcher toggle
exec-once = ~/.local/bin/desktop-shell-switcher apply
```

При следующем входе `apply` запустит сохранённый профиль. Для первого запуска в текущей сессии останови экземпляры оболочек, запущенные старым автозапуском, выполни `hyprctl reload` и запусти из терминала:

```bash
~/.local/bin/desktop-shell-switcher apply
```

Документация Hyprland по [горячим клавишам](https://wiki.hypr.land/configuring/core/binds/) и [автозапуску](https://wiki.hypr.land/configuring/core/autostart/).

## Какие оболочки переключать

Открой `${XDG_CONFIG_HOME:-$HOME/.config}/desktop-shell-switcher/config.bash`. Массив `order` задаёт цикл. При первом запуске без активной оболочки стартует первая из списка. В `units` каждой оболочке соответствует свой пользовательский сервис systemd.

```bash
order=(noctalia quickshell)
units[noctalia]=desktop-shell-noctalia.service
units[quickshell]=desktop-shell-quickshell.service
```

- **Поменять порядок.** Переставь имена в `order`. Чтобы сменить уже сохранённую оболочку, используй `use ИМЯ` или нажми Super+F12.
- **Добавить оболочку.** Добавь её ID в `order` и укажи сервис в `units[ID]`. Если у оболочки уже есть пользовательский сервис, укажи его имя. В противном случае возьми один из файлов из `examples/`, дай ему уникальное имя и поменяй `ExecStart`. Команда должна оставаться на переднем плане, чтобы systemd мог остановить оболочку и её дочерние процессы. Примеры рассчитаны на одну сессию Hyprland на пользователя.
- **Убрать оболочку.** Сначала переключись с неё на другую, затем убери ID из `order`.
- **Подключить Serpantinum из нашей сборки.** Если уже установлен `serpantinum-local.service`, поменяй порядок на `order=(noctalia serpantinum)` и добавь `units[serpantinum]=serpantinum-local.service`. Для установки с нуля понадобится собственная конфигурация Serpantinum и сервис для её запуска.

ID начинается со строчной латинской буквы и может содержать строчные латинские буквы, цифры и подчёркивания. `config.bash` выполняется как Bash-скрипт. В нём можно определить функцию `ready_ID` для проверки IPC оболочки. Она должна завершаться быстро и возвращать 0, когда оболочка готова. Функция `locked_ID` может дополнить проверку блокировки через logind. Код 0 из `locked_ID` отменяет переключение.

Для локальной сборки Serpantinum можно добавить проверку её файла блокировки:

```bash
locked_serpantinum() {
    [[ -f "$XDG_RUNTIME_DIR/serpantinum/lock/locked" ]]
}
```

```bash
~/.local/bin/desktop-shell-switcher status        # сохранённый профиль
~/.local/bin/desktop-shell-switcher use noctalia  # выбрать профиль напрямую
~/.local/bin/desktop-shell-switcher toggle        # следующая оболочка
```

Если оболочка не запустилась, повтори команду из терминала, чтобы увидеть ошибку, и посмотри журнал её сервиса:

```bash
journalctl --user -u desktop-shell-quickshell.service -b -n 50
```
