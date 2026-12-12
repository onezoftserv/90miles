#!/usr/bin/env bash
# coop-full-run: a whole co-op run in two headless Godot processes, host and client, on localhost.
# Starts the host, then the client, waits for both and fails when either fails (a check, an engine
# or script error, or the deadline). Extra arguments go to both (for example --islands=2 or
# --seed=7). Run from the repository root:
#   GODOT=godot tools/net/coop_full_run.sh --seed=1
# Logs: $COOP_LOGS (default /tmp/coop_full_run_logs)/host.log and client.log.
set -uo pipefail

godot="${GODOT:-godot}"
port="${COOP_PORT:-7811}"
logs="${COOP_LOGS:-/tmp/coop_full_run_logs}"
limit_s="${COOP_TIMEOUT_S:-1700}"
dir="$(mktemp -d)"
mkdir -p "$logs"

timeout "$limit_s" "$godot" --headless --path game res://tests/manual/coop_full_run.tscn -- \
	--mode=host --port="$port" --dir="$dir" "$@" > "$logs/host.log" 2>&1 &
host_pid=$!
# The host clears the shared folder and opens the port first.
sleep 5
timeout "$limit_s" "$godot" --headless --path game res://tests/manual/coop_full_run.tscn -- \
	--mode=client --port="$port" --dir="$dir" "$@" > "$logs/client.log" 2>&1 &
client_pid=$!

wait "$host_pid"; host_status=$?
wait "$client_pid"; client_status=$?
rm -rf "$dir"

grep -h "^COOPRUN" "$logs/host.log" "$logs/client.log" | grep -E "FAIL|summary|engine error" || true
failed=0
for role in host client; do
	# The engine's exit report ("N resources still in use at exit") is left out: every headless
	# run on main prints it (smoke and GUT too), and it does not say the run went wrong.
	if sed 's/\x1b\[[0-9;]*m//g' "$logs/$role.log" | grep -E '^(ERROR|SCRIPT ERROR):' | grep -v 'still in use at exit' > /dev/null; then
		echo "errors in the $role log"; failed=1
	fi
done
if [ "$host_status" -ne 0 ] || [ "$client_status" -ne 0 ] || [ "$failed" -ne 0 ]; then
	echo "coop-full-run failed: host $host_status, client $client_status"
	exit 1
fi
echo "coop-full-run passed"
