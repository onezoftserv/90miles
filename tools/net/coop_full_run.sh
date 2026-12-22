#!/usr/bin/env bash
# coop-full-run, coop-party-run: a whole co-op run in headless Godot processes on localhost, a host
# and COOP_PARTY - 1 clients (COOP_PARTY 2 to 4, default 4). Starts the host, then each client,
# waits for all and fails when any fails (a check, an engine or script error, or the deadline).
# Client 2 is killed by the run on island 4 (a crash): this script starts its program again with
# --resume, as a player would. Extra arguments go to every process (for example --islands=2 or
# --seed=7). Run from the repository root:
#   GODOT=godot tools/net/coop_full_run.sh --seed=1
# COOP_LINK puts a bad line between the clients and the host (tools/net/udp_relay.py, on COOP_PORT + 1):
# "<delay ms> <jitter ms> <loss %> [reorder %]" each way, for example COOP_LINK="80 30 2". Never in CI.
# COOP_SCENE plays another scene of game/tests/manual the same way: one_press_coop (with COOP_PARTY=2 and
# COOP_LINK="0 0 0", so the run can stop the line) checks "one press" between two programs.
# Logs: $COOP_LOGS (default /tmp/coop_full_run_logs)/host.log, client1.log, client2.log, client3.log.
set -uo pipefail

godot="${GODOT:-godot}"
port="${COOP_PORT:-7811}"
logs="${COOP_LOGS:-/tmp/coop_full_run_logs}"
limit_s="${COOP_TIMEOUT_S:-1700}"
party="${COOP_PARTY:-4}"
link="${COOP_LINK:-}"
scene="${COOP_SCENE:-coop_full_run}"
join_port="$port"
dir="$(mktemp -d)"
mkdir -p "$logs"
rm -f "$logs"/host.log "$logs"/client*.log

run() {
	local to="$1"
	shift
	timeout "$limit_s" "$godot" --headless --path game "res://tests/manual/$scene.tscn" -- \
		--port="$to" --dir="$dir" --relay-pid="${relay_pid:-0}" "$@"
}

relay_pid=""
if [ -n "$link" ]; then
	join_port=$((port + 1))
	read -r delay jitter loss reorder <<< "$link"
	python3 -I tools/net/udp_relay.py "$join_port" "$port" "$delay" "$jitter" "$loss" "$limit_s" "${reorder:-0}" > "$logs/relay.log" 2>&1 &
	relay_pid=$!
fi

run "$port" --mode=host --party="$party" "$@" > "$logs/host.log" 2>&1 &
pids=($!)
roles=(host)
# The host clears the shared folder and opens the port first.
sleep 5
for slot in $(seq 1 $((party - 1))); do
	if [ "$slot" -eq 2 ]; then
		(
			run "$join_port" --mode=client --slot=2 "$@" >> "$logs/client2.log" 2>&1
			status=$?
			if grep -q "^COOPRUN crashing" "$logs/client2.log"; then
				echo "--- started again after the crash ---" >> "$logs/client2.log"
				run "$join_port" --mode=client --slot=2 --resume "$@" >> "$logs/client2.log" 2>&1
				status=$?
			fi
			exit "$status"
		) &
	else
		run "$join_port" --mode=client --slot="$slot" "$@" > "$logs/client$slot.log" 2>&1 &
	fi
	pids+=($!)
	roles+=("client$slot")
	sleep 1
done

failed=0
for i in "${!pids[@]}"; do
	wait "${pids[$i]}"
	status=$?
	if [ "$status" -ne 0 ]; then
		echo "${roles[$i]} exited with $status"
		failed=1
	fi
done
rm -rf "$dir"
if [ -n "$relay_pid" ]; then
	kill "$relay_pid" 2> /dev/null || true
fi

grep -h "^COOPRUN" "$logs"/host.log "$logs"/client*.log | grep -E "FAIL|summary|engine error" || true
for role in "${roles[@]}"; do
	# The engine's exit report ("N resources still in use at exit") is left out: every headless
	# run on main prints it (smoke and GUT too), and it does not say the run went wrong.
	if sed 's/\x1b\[[0-9;]*m//g' "$logs/$role.log" | grep -E '^(ERROR|SCRIPT ERROR):' | grep -v 'still in use at exit' > /dev/null; then
		echo "errors in the $role log"; failed=1
	fi
done
if [ "$failed" -ne 0 ]; then
	echo "coop-full-run failed"
	exit 1
fi
echo "coop-full-run passed"
