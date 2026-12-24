#!/usr/bin/env bash
# Stops the game started by start.sh.
set -euo pipefail
cd "$(dirname "$(readlink -f "$0")")"

PID_FILE=.godot/game.pid

pid=$(cat "$PID_FILE" 2>/dev/null || true)
if [ -z "$pid" ] || ! tr '\0' ' ' 2>/dev/null <"/proc/$pid/cmdline" | grep -qF -- "--path $PWD "; then
	rm -f "$PID_FILE"
	echo "O jogo não está em execução."
	exit 0
fi

send_signal() {
	# AppArmor may deny signals from some terminals (e.g. VS Code) to the Godot
	# snap; the user's systemd instance is allowed to deliver them.
	kill "-$1" "$pid" 2>/dev/null ||
		systemd-run --user --quiet --collect --wait kill "-$1" "$pid"
}

send_signal TERM
for _ in $(seq 50); do
	kill -0 "$pid" 2>/dev/null || break
	sleep 0.1
done
if kill -0 "$pid" 2>/dev/null; then
	send_signal KILL
fi
rm -f "$PID_FILE"
echo "Jogo encerrado."
