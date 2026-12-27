"""sin-brincos: plays co-op between real copies of the game over a bad line and says what a player noticed.
Starts tools/net/udp_relay.py, a host and its clients (game/tests/manual/bad_line.tscn), and reads the
traces they wrote. Manual, never in CI.

usage, from the repository root:
  python3 -I tools/net/bad_line.py --godot godot --lines casa,movil --party 2 [--acts walk,chase] [--out DIR]
  python3 -I tools/net/bad_line.py --read DIR        only reads the traces of an earlier run
Each line is one of LINES below or "delay/jitter/loss" in ms, ms and %; "casa+movil+cuba" gives each client
its own. One table a line goes to DIR/<line>.md
and all of them side by side to DIR/all.md.
"""
import argparse, bisect, json, os, pathlib, shutil, signal, statistics, subprocess, sys, time

ROOT = pathlib.Path(__file__).resolve().parents[2]

# What a line does, each way: delay, jitter (ms), loss (%), then the relay's own options. Where the numbers
# come from: openspec/changes/sin-brincos/design.md, "The lines".
LINES = {
    "misma-casa": ("0", "0", "0"),
    "casa": ("15", "5", "0"),
    "lejos": ("55", "8", "0.2"),
    "movil": ("30", "30", "1", "--burst=2", "--stall=8:150"),
    "cuba": ("75", "50", "2", "--burst=3", "--stall=6:300", "--client-up=3500"),
    "mala": ("120", "100", "5", "--burst=4", "--stall=5:500"),
}
NAMES = ["Yuni", "Papo", "Cuca", "Lele"]
FREEZE_MS = 50.0
JUMP_PX = 4.0


# --- playing ------------------------------------------------------------------------------------

def play(godot, line, party, acts, out, port, seed, limit_s, extra, relay_extra=()):
    """One session over `line`; its traces and logs go to `out`."""
    shutil.rmtree(out, ignore_errors=True)
    shared = out / "shared"
    shared.mkdir(parents=True)
    lines = [LINES.get(each) or tuple(each.split("/")) for each in line.split("+")]
    started = []

    def start(name, command, home=None):
        env = dict(os.environ)
        if home is not None:
            env["XDG_DATA_HOME"] = str(out / home)
            (out / home).mkdir(exist_ok=True)
        log = open(out / (name + ".log"), "w")
        proc = subprocess.Popen(command, cwd=ROOT, env=env, stdout=log, stderr=subprocess.STDOUT, start_new_session=True)
        started.append((name, proc))
        return proc

    def program(name, to, *args):
        return start(name, [godot, "--headless", "--path", "game", "res://tests/manual/bad_line.tscn", "--",
                            "--port=%d" % to, "--dir=%s" % shared, "--seed=%d" % seed, "--acts=" + ",".join(acts),
                            "--deadline=%d" % limit_s, *args, *extra], "home_" + name)

    try:
        # One relay for all, or one each when every client has a line of its own; the host cuts the first's.
        for i, numbers in enumerate(lines):
            start("relay%s" % (i + 1 if i else ""), [
                sys.executable, "-I", "tools/net/udp_relay.py", str(port + 1 + 2 * i), str(port), *numbers[:3],
                str(limit_s + 60), "0", "--control=%d" % (port + 2 + 2 * i), "--seed=%d" % (seed + i), *numbers[3:], *relay_extra])
        host = program("host", port, "--mode=host", "--party=%d" % party, "--control=%d" % (port + 2))
        time.sleep(5)
        for slot in range(1, party):
            program("client%d" % slot, port + 1 + 2 * ((slot - 1) % len(lines)), "--mode=client", "--slot=%d" % slot)
            time.sleep(1)
        host.wait(limit_s + 30)
        for name, proc in started:
            if name.startswith("client"):
                try:
                    proc.wait(20)
                except subprocess.TimeoutExpired:
                    print("%s: %s did not end" % (line, name))
    finally:
        for _, proc in started:
            if proc.poll() is None:
                os.killpg(proc.pid, signal.SIGKILL)
    for file in shared.glob("trace_*.csv"):
        shutil.copy(file, out / file.name)


# --- reading ------------------------------------------------------------------------------------

class Trace:
    """What one program wrote."""

    def __init__(self, path):
        self.frames, self.events = {}, []
        for row in open(path, encoding="utf-8"):
            if row.startswith("F,"):
                parts = row.rstrip("\n").split(",")
                if len(parts) < 6:
                    continue
                self.frames.setdefault(parts[2], []).append((float(parts[1]), float(parts[3]), float(parts[4]), float(parts[5])))
            elif row.startswith("E,"):
                _, at, what, data = row.rstrip("\n").split(",", 3)
                self.events.append((float(at), what, json.loads(data)))

    def of(self, what):
        return [(at, data) for at, name, data in self.events if name == what]

    def first(self, what, after=0.0):
        return next(((at, data) for at, data in self.of(what) if at >= after), None)

    def between(self, who, begin, end):
        rows = self.frames.get(who, [])
        times = [r[0] for r in rows]
        return rows[bisect.bisect_left(times, begin):bisect.bisect_right(times, end)]


def spans(trace, act):
    """[(begin, end)] of every time the host played `act`."""
    out = []
    for at, _ in trace.of("begin_" + act):
        end = trace.first("end_" + act, at)
        out.append((at, end[0] if end else at + 1e9))
    return out


def motion(rows):
    """How somebody who never stands still is drawn: the time it stood still in FREEZE_MS or more (ms a
    second), the longest of those, and every step of more than JUMP_PX in one frame."""
    if len(rows) < 10:
        return None
    frozen, longest, since, jumps = 0.0, 0.0, None, []
    for before, now in zip(rows, rows[1:]):
        step = ((now[1] - before[1]) ** 2 + (now[2] - before[2]) ** 2) ** 0.5
        if step < 0.02:
            since = before[0] if since is None else since
            continue
        if since is not None:
            still = before[0] - since
            if still >= FREEZE_MS:
                frozen += still
                longest = max(longest, still)
            since = None
        # A frame that took long moves far without a jump.
        if step > JUMP_PX * max((now[0] - before[0]) / 16.7, 1.0):
            jumps.append(step)
    seconds = (rows[-1][0] - rows[0][0]) / 1000.0
    return {"frozen": frozen / seconds, "longest": longest, "jumps": 60.0 * len(jumps) / seconds, "biggest": max(jumps, default=0.0)}


def behind(shown, true):
    """How far behind the truth it is drawn, in ms: the shift that fits best."""
    if len(shown) < 60 or len(true) < 60:
        return None
    times = [r[0] for r in true]
    best = None
    for shift in range(0, 900, 10):
        errors = []
        for at, x, y, _ in shown[::4]:
            i = bisect.bisect_left(times, at - shift)
            if 0 < i < len(true):
                errors.append((x - true[i][1]) ** 2 + (y - true[i][2]) ** 2)
        if len(errors) > 20:
            fit = sum(errors) / len(errors)
            if best is None or fit < best[0]:
                best = (fit, shift)
    return None if best is None else {"ms": best[1], "off_px": best[0] ** 0.5}


def dodges(host, viewer, who, by):
    """Every step back from a moray by `who`, as (out of its reach when they saw it strike, bitten)."""
    out = []
    for at, data in host.of("dodged"):
        if data["by"] != by:
            continue
        rows = viewer.frames.get(data["name"], [])
        risen = next((i for i, r in enumerate(rows) if r[3] > 0.0), None)
        if risen is None:
            continue
        struck = next((r[0] for r in rows[risen:] if r[3] >= 0.999 or r[3] <= 0.0), None)
        own = viewer.between(who, 0.0, struck) if struck else []
        if own:
            gap = ((own[-1][1] - data["at"][0]) ** 2 + (own[-1][2] - data["at"][1]) ** 2) ** 0.5
            out.append((gap > data["reach"], data["bitten"]))
    return out


def middle(values):
    return statistics.median(values) if values else None


def read(out):
    """Every number of one session, by a name a table can show."""
    traces = {p.stem.replace("trace_", ""): Trace(p) for p in sorted(out.glob("trace_*.csv"))}
    if "host" not in traces:
        return {}
    host, found = traces["host"], {}
    clients = {n: t for n, t in traces.items() if n != "host"}
    c1 = clients.get("client1")

    def put(name, value, digits=0):
        if value is not None:
            found[name] = round(value, digits) if digits else round(value)

    if c1 is None:
        return found
    # In the lobby once the host has them on its list; a client's own trace begins with the island.
    join = c1.first("join")
    lobby = next((row for row in host.of("now_lobby") if row[1]["v"] > len(clients)), None) if len(clients) == 1 else None
    began = host.first("begin_run")
    if join and lobby:
        put("join: from the button to the lobby, ms", lobby[0] - join[0])
    if began:
        in_run = c1.first("now_in_run", began[0])
        if in_run:
            put("join: from the host's start to playing, ms", in_run[0] - began[0])

    for begin, end in spans(host, "walk")[:1]:
        begin, end = begin + 1500, end - 1500
        own = motion(c1.between(NAMES[1], begin, end))
        if own:
            put("own steps: jumps a minute", own["jumps"], 1)
            put("own steps: biggest jump, px", own["biggest"], 1)
        others = []
        for name, trace in traces.items():
            for who in NAMES:
                truth = host.between(who, begin, end)
                shown = trace.between(who, begin, end)
                own_name = NAMES[0] if name == "host" else NAMES[int(name[-1])]
                if who == own_name or not shown:
                    continue
                seen = motion(shown)
                late = behind(shown, truth if name != "host" else traces["client%d" % NAMES.index(who)].between(who, begin, end))
                if seen:
                    others.append((name, seen, late, who))
        for label, picked in (("the host's player, seen by a client", [o for o in others if o[0] != "host" and o[3] == NAMES[0]]),
                              ("a friend, seen by another client", [o for o in others if o[0] != "host" and o[3] != NAMES[0]]),
                              ("a friend, seen by the host", [o for o in others if o[0] == "host"])):
            if picked:
                put(label + ": standing still by mistake, ms a second", statistics.mean(o[1]["frozen"] for o in picked))
                put(label + ": the longest stop, ms", max(o[1]["longest"] for o in picked))
                put(label + ": jumps a minute", statistics.mean(o[1]["jumps"] for o in picked), 1)
                put(label + ": biggest jump, px", max(o[1]["biggest"] for o in picked), 1)
                put(label + ": behind the truth, ms", middle([o[2]["ms"] for o in picked if o[2]]))

    for begin, end in spans(host, "chase")[:1]:
        spawned = host.first("spawned", begin)
        if spawned:
            name = spawned[1]["name"]
            shown, truth = c1.between(name, begin + 2000, end - 1500), host.between(name, begin + 2000, end - 1500)
            seen, base, late = motion(shown), motion(truth), behind(shown, truth)
            if seen and base:
                put("a dog that runs: frames drawn where they were the frame before, %", 100.0 * still_share(shown))
                put("a dog that runs: the same on the host, %", 100.0 * still_share(truth))
                put("a dog that runs: jumps a minute", seen["jumps"])
                put("a dog that runs: biggest jump, px", seen["biggest"], 1)
                put("a dog that runs: the longest stop, ms", seen["longest"])
            if late:
                put("a dog that runs: behind the truth, ms", late["ms"])

    for act in ("walk", "chase"):
        for begin, end in spans(host, act)[:1]:
            kept = [(max(at, begin), d["v"]) for at, d in c1.of("now_waits_ms") if at <= end]
            kept = kept[max((i for i, (at, _) in enumerate(kept) if at == begin), default=0):] + [(end, 0)]
            total = sum((b[0] - a[0]) * a[1] for a, b in zip(kept, kept[1:]))
            if len(kept) > 1:
                put("%s: how long a client waits for late states, ms" % act, total / (end - kept[0][0]))

    for begin, end in spans(host, "press")[:1]:
        for what, label in (("took", "pick up"), ("ate", "eat"), ("gave", "give"), ("swung", "swing")):
            for trace, who in ((host, "host"), (c1, "client")):
                times = [d["ms"] for at, d in trace.of(what) if begin <= at <= end and d["ok"]]
                put("%s: press to result, %s, ms" % (label, who), middle(times))
                lost = sum(1 for at, d in trace.of(what) if begin <= at <= end and not d["ok"])
                if lost:
                    put("%s: never came, %s" % (label, who), lost)
                if times and who == "client":
                    put("%s: slowest, client, ms" % label, max(times))
        for trace, who in ((host, "host"), (c1, "client")):
            waits = said(trace, begin, end)
            put("a word: said to shown, %s, ms" % who, middle(waits))

    for begin, end in spans(host, "fight")[:1]:
        for by, who in ((0, "host"), (1, "client")):
            for what, label in (("bitten", "a moray bites who steps back in time"), ("swung_at_dog", "a swing lands on a dog that runs past")):
                tries = [d["yes"] for at, d in host.of(what) if begin <= at <= end and d["by"] == by]
                if tries:
                    put("%s, %s, %%" % (label, who), 100.0 * sum(tries) / len(tries))

    for trace, who, by in ((host, "host", 0), (c1, "client", 1)):
        tries = dodges(host, trace, NAMES[by], by) if trace else []
        if tries:
            put("steps back from a moray, %s: seen out of its reach as it struck, of %d" % (who, len(tries)), sum(1 for clear, _ in tries if clear))
            put("steps back from a moray, %s: bitten all the same" % who, sum(1 for clear, hurt in tries if clear and hurt))
            put("steps back from a moray, %s: in its reach and not bitten" % who, sum(1 for clear, hurt in tries if not clear and not hurt))

    for kind, label in (("cut", "the line cut"), ("stall", "the host stopped")):
        for at, data in host.of(kind):
            seconds = data["s"]
            if seconds > 20:
                continue
            end = at + seconds * 1000.0 + 5500.0
            back = at + seconds * 1000.0
            name = "%s %g s: " % (label, seconds)
            own, friend = c1.between(NAMES[1], at, end), c1.between(NAMES[0], at, end)
            seen = motion(own)
            if seen:
                put(name + "own player stood still, ms", seen["longest"])
                put(name + "own player thrown, px", seen["biggest"])
                put(name + "own player walks again, ms after", after_stop(own, back))
            seen = motion(friend)
            if seen:
                put(name + "the friend moves again, ms after", after_stop(friend, back))
            shown = motion(host.between(NAMES[1], at, end))
            if shown and kind == "cut":
                put(name + "for the host the friend stood still, ms", shown["longest"])
                put(name + "for the host the friend was thrown, px", shown["biggest"])
            asked, heard = c1.first("say", at), c1.first("said", at)
            if asked and asked[0] < back:
                put(name + "a word said in it shows, ms after", heard[0] - back if heard else None)
            quiet = [d["v"] for t, d in host.of("now_silent_" + NAMES[1]) if at <= t <= end]
            if quiet:
                found[name + "said to be without signal"] = "yes" if True in quiet else "no"

    for begin, end in spans(host, "moon")[:1]:
        for at, d in host.of("moon"):
            when = "never answers" if d["answer_s"] < 0 else "a key %g s after the call" % d["answer_s"]
            found["called back, %s%s" % (when, d["line"] and ", line: " + d["line"])] = "%s, %.1f s" % (d["end"], d["after_s"])

    for begin, end in spans(host, "sea")[:1]:
        def lag(what, value=None):
            there = next(((t, d) for t, d in host.of(what) if t >= begin and (value is None or d["v"] == value)), None)
            here = next(((t, d) for t, d in c1.of(what) if t >= begin and (value is None or d["v"] == value)), None)
            return here[0] - there[0] if there and here else None
        put("at sea: the crossing starts, ms after the host's", lag("now_crossing", True))
        for phase in ("CALLED", "SWEEP", "CHASE", "LOST", "CAUGHT"):
            put("the cutter: %s here, ms after the host's" % phase.lower(), lag("now_cutter", phase))
        late = behind(c1.between("raft", begin, end), host.between("raft", begin, end))
        put("the landing: ms after the host's", lag("now_left", False))
        put("the next island: ms after the host's", lag("now_island"))
        row = c1.first("row", begin)
        if row:
            rows = host.between("raft", row[0], row[0] + 8000)
            if rows:
                moved = next((r[0] for r in rows if abs(r[1] - rows[0][1]) > 0.02), None)
                put("the paddle: press to the raft moving on the host, ms", moved - row[0] if moved else None)

    for begin, end in spans(host, "back")[:1]:
        lost, press, back = c1.first("lost_screen", begin), c1.first("press_back", begin), c1.first("back_in", begin)
        cut = host.first("cut", begin)
        if lost and cut:
            put("the line gone for good: the screen says so, s", (lost[0] - cut[0]) / 1000.0, 1)
        if press and back:
            put("coming back: from the button to playing, ms", back[0] - press[0])

    for begin, data in host.of("alive")[:1]:
        done = host.first("alive_end", begin)
        line = json.loads(done[1]["line"]) if done and done[1]["line"].startswith("{") else {}
        seconds = (done[0] - begin) / 1000.0 if done else 0.0
        put("a full island at night, %s: creatures" % data["island"], data["creatures"])
        if line and seconds > 1:
            put("a full island: the host sends, kbit/s in all", line.get("down_bytes", 0) * 8 / 1000.0 / seconds)
            put("a full island: the host sends, kbit/s a client", line.get("down_bytes", 0) * 8 / 1000.0 / seconds / max(line.get("clients", 1), 1))
            put("a full island: packets from the host, a second a client", line.get("down", 0) / seconds / max(line.get("clients", 1), 1))
            seen = [motion(c1.between(who, begin, done[0])) for who in c1.frames if who.startswith("Creature") or who == NAMES[0]]
            put("a full island: jumps a minute, everything a client sees", sum(s["jumps"] for s in seen if s))

    for act in ("walk", "chase", "press", "fight"):
        for at, data in host.of("end_" + act)[:1]:
            line = json.loads(data["line"]) if data["line"].startswith("{") else {}
            seconds = (at - host.of("begin_" + act)[0][0]) / 1000.0
            if line and seconds > 1:
                each = max(line.get("clients", 1), 1)
                put("bandwidth, %s: the host sends, kbit/s a client" % act, line.get("down_bytes", 0) * 8 / 1000.0 / seconds / each)
                put("bandwidth, %s: a client sends, kbit/s" % act, line.get("up_bytes", 0) * 8 / 1000.0 / seconds / each)
                put("packets, %s: from the host, a second a client" % act, line.get("down", 0) / seconds / each)
    return found


def still_share(rows):
    steps = [abs(b[1] - a[1]) + abs(b[2] - a[2]) for a, b in zip(rows, rows[1:])]
    return sum(s < 0.02 for s in steps) / max(len(steps), 1)


def after_stop(rows, back):
    """ms from `back` to the first step after it."""
    for before, now in zip(rows, rows[1:]):
        if now[0] >= back and abs(now[1] - before[1]) + abs(now[2] - before[2]) > 0.02:
            return max(now[0] - back, 0.0)
    return None


def said(trace, begin, end):
    out = []
    for at, _ in trace.of("say"):
        if begin <= at <= end:
            shown = trace.first("said", at)
            if shown:
                out.append(shown[0] - at)
    return out


def table(found):
    """A markdown table with one column a line."""
    names = []
    for numbers in found.values():
        names += [n for n in numbers if n not in names]
    rows = ["| | " + " | ".join(found) + " |", "|---" * (len(found) + 1) + "|"]
    for name in names:
        rows.append("| %s | " % name + " | ".join(str(numbers.get(name, "")) for numbers in found.values()) + " |")
    return "\n".join(rows) + "\n"


def main():
    parser = argparse.ArgumentParser(description="Co-op over a bad line; see the file's head.")
    parser.add_argument("--godot", default="godot")
    parser.add_argument("--lines", default="casa")
    parser.add_argument("--party", type=int, default=2)
    parser.add_argument("--acts", default="walk,chase,press,fight,cuts,stalls,sea,back")
    parser.add_argument("--out", type=pathlib.Path, default=pathlib.Path("/tmp/bad_line"))
    parser.add_argument("--port", type=int, default=7850)
    parser.add_argument("--seed", type=int, default=1)
    parser.add_argument("--limit", type=int, default=900)
    parser.add_argument("--read", type=pathlib.Path)
    parser.add_argument("--relay", default="", help="more options for udp_relay.py, as in --relay=--host-up=1000")
    opts, extra = parser.parse_known_args()
    out = opts.read or opts.out
    found = {}
    if opts.read:
        for each in sorted(p for p in out.iterdir() if p.is_dir()):
            found[each.name] = read(each)
    else:
        for line in opts.lines.split(","):
            name = line.replace("/", "-")
            play(opts.godot, line, opts.party, opts.acts.split(","), out / name, opts.port, opts.seed, opts.limit, extra, opts.relay.split())
            found[name] = read(out / name)
            (out / (name + ".md")).write_text(table({name: found[name]}), encoding="utf-8")
    said_all = table(found)
    (out / "all.md").write_text(said_all, encoding="utf-8")
    print(said_all)


if __name__ == "__main__":
    main()
