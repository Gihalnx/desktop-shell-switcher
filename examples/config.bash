# The first profile is the default. Toggle cycles through these IDs.
order=(noctalia quickshell)
units[noctalia]=desktop-shell-noctalia.service
units[quickshell]=desktop-shell-quickshell.service

ready_noctalia() {
    timeout 1s noctalia msg theme-mode-get
}

ready_quickshell() {
    timeout 1s quickshell --path "${XDG_CONFIG_HOME:-$HOME/.config}/quickshell/my-shell/shell.qml" ipc show
}
