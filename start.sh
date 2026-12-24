#!/usr/bin/env bash
# Starts River Raiders 3D in the background. Extra arguments go to Godot.
# Set GODOT=/path/to/godot if the executable has another name.
set -euo pipefail
cd "$(dirname "$(readlink -f "$0")")"

PID_FILE=.godot/game.pid
LOG_FILE=.godot/game.log

godot=${GODOT:-$(command -v godot4 || command -v godot || true)}
if [ -z "$godot" ]; then
	echo "Godot não encontrado. Use: GODOT=/caminho/do/godot ./start.sh" >&2
	exit 1
fi

# The command line check avoids trusting a PID reused by another program.
pid=$(cat "$PID_FILE" 2>/dev/null || true)
if [ -n "$pid" ] && tr '\0' ' ' 2>/dev/null <"/proc/$pid/cmdline" | grep -qF -- "--path $PWD "; then
	echo "O jogo já está em execução (PID $pid)."
	exit 0
fi

if [ ! -d .godot/imported ]; then
	echo "Primeira execução: importando os assets..."
	timeout 600 "$godot" --headless --path "$PWD" --import
fi

mkdir -p .godot
nohup "$godot" --path "$PWD" "$@" >"$LOG_FILE" 2>&1 &
pid=$!
echo "$pid" >"$PID_FILE"

sleep 2
if ! kill -0 "$pid" 2>/dev/null; then
	rm -f "$PID_FILE"
	echo "O jogo não iniciou. Últimas linhas de $LOG_FILE:" >&2
	tail -n 20 "$LOG_FILE" >&2
	exit 1
fi
echo "Jogo iniciado (PID $pid). Log: $LOG_FILE. Para encerrar: ./stop.sh"
