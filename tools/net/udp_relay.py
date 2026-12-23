"""UDP relay that makes a bad line between clients and a host on this machine: delay, uneven delay, lost
packets (one by one or in bursts), packets out of order, a slow upload, stalls and short cuts. For the
co-op probes under game/tests/manual (OpenSpec changes intent-delivery and sin-brincos). Run by hand,
never in CI; `test_udp_relay.py` holds its parts to what is said here.

usage: python -I tools/net/udp_relay.py <listen_port> <target_port> <delay_ms> <jitter_ms> <loss_pct> <seconds> [reorder_pct] [options]
The client joins <listen_port>; the host listens on <target_port>, for example 7788 and 7789.
Each packet waits delay + uniform(0, jitter) ms. Packets leave in the order they came (FIFO, ties
broken by arrival order), except that reorder_pct of them are held 20 to 50 ms past their turn, so
later packets overtake them. loss_pct of them are dropped. Quits after <seconds> and prints
what it counted.

Options:
  --burst=N          lost packets come N in a row on average (default 1: each lost by itself); the
                     share lost stays loss_pct
  --stall=S:MS       every S seconds on average the line holds everything for MS ms, then lets it
                     all through at once, as a phone changing antenna or a busy wifi does
  --host-up=KBPS     the host's upload in kbit/s, shared by every client
  --client-up=KBPS   each client's upload in kbit/s
  --queue=MS         the longest a packet may wait for a slow upload before it is dropped (default 400,
                     a home router's buffer)
  --lines=D/J/L,...  a line of its own (delay/jitter/loss) for each client, in the order they
                     connect; clients past the list get the positional numbers
  --seed=N           fixed dice
  --control=PORT     a UDP port on 127.0.0.1 that takes one command a packet and answers it:
                       cut <seconds> [client]      nothing passes, either way, for that long
                       hold <seconds> [client]     nothing passes, and it all arrives at the end
                       line <delay> <jitter> <loss> [reorder] [client]
                       rate <host_up_kbps> <client_up_kbps>    0: no limit
                       stats                       JSON: packets and bytes each way since the last one
                     clients are counted from 1 in the order they connect; without one, all of them
A byte count is what crosses the internet: the packet and its 28 bytes of IPv4 and UDP headers.
"""
import argparse, asyncio, collections, json, random, sys

HEADERS = 28


class Line:
    """What one client's line does to a packet, the same both ways."""

    def __init__(self, delay_ms, jitter_ms, loss_pct, reorder_pct=0.0, burst=1.0, stall=None):
        self.set(delay_ms, jitter_ms, loss_pct, reorder_pct)
        self.burst = max(burst, 1.0)
        self.stall = stall  # (mean seconds between two, seconds each lasts) or None

    def set(self, delay_ms, jitter_ms, loss_pct, reorder_pct=0.0):
        self.delay, self.jitter = delay_ms / 1000, jitter_ms / 1000
        self.loss, self.reorder = loss_pct / 100, reorder_pct / 100


class Losses:
    """Lost packets, `burst` in a row on average, `loss` of them all in the long run (a two-state
    Gilbert line: every packet in the bad state is lost)."""

    def __init__(self, dice):
        self.dice, self.bad = dice, False

    def lose(self, line):
        if line.loss <= 0.0:
            self.bad = False
            return False
        if line.burst <= 1.0:
            return self.dice.random() < line.loss
        leave = 1.0 / line.burst
        enter = min(leave * line.loss / max(1.0 - line.loss, 1e-9), 1.0)
        self.bad = self.dice.random() >= leave if self.bad else self.dice.random() < enter
        return self.bad


class Uplink:
    """An upload of `kbps` that one or several lanes share: packets queue for their turn, and one that
    would wait longer than `queue_s` is dropped."""

    def __init__(self, kbps, queue_s):
        self.kbps, self.queue_s, self.free_at = kbps, queue_s, 0.0

    def leaves_at(self, now, size):
        """When the packet has left, or None when the queue is full."""
        if self.kbps <= 0:
            return now
        start = max(self.free_at, now)
        if start - now > self.queue_s:
            return None
        self.free_at = start + size * 8 / (self.kbps * 1000)
        return self.free_at


class Lane:
    """One direction of one client's line: a FIFO with a single timer, so equal due times never swap."""

    def __init__(self, loop, name, send, line, uplink, dice, stats):
        self.loop, self.name, self.send, self.line = loop, name, send, line
        self.uplink, self.dice, self.stats = uplink, dice, stats
        self.losses = Losses(dice)
        self.queue = collections.deque()  # (due, data)
        self.last_due = 0.0
        self.cut_until = 0.0
        self.held_until = 0.0
        self.next_stall = None
        self.timer = None

    def count(self, what, amount=1):
        self.stats[self.name + what] += amount

    def push(self, data):
        now = self.loop.time()
        size = len(data) + HEADERS
        self.count("")
        self.count("_bytes", size)
        if now < self.cut_until or self.losses.lose(self.line):
            self.count("_drop")
            return
        left = self.uplink.leaves_at(now, size)
        if left is None:
            self.count("_full")
            return
        self._stall(now)
        due = max(self.last_due, left + self.line.delay + self.dice.uniform(0, self.line.jitter), self.held_until)
        self.last_due = due
        if self.line.reorder and self.dice.random() < self.line.reorder:
            self.count("_late")
            self.loop.call_at(due + self.dice.uniform(0.02, 0.05), self.send, data)
            return
        self.queue.append((due, data))
        self._arm()

    def _stall(self, now):
        if self.line.stall is None:
            return
        every, lasts = self.line.stall
        if self.next_stall is None:
            self.next_stall = now + self.dice.expovariate(1.0 / every)
        if now >= self.next_stall:
            self.count("_stall")
            self.hold(lasts)
            self.next_stall = now + lasts + self.dice.expovariate(1.0 / every)

    def cut(self, seconds):
        """Nothing passes for `seconds`: what is on its way is lost too."""
        self.cut_until = self.loop.time() + seconds
        self.count("_drop", len(self.queue))
        self.queue.clear()

    def hold(self, seconds):
        """Nothing arrives for `seconds`; then everything does, in order."""
        self.held_until = max(self.held_until, self.loop.time() + seconds)
        self.queue = collections.deque((max(due, self.held_until), data) for due, data in self.queue)

    def _arm(self):
        if self.timer is None and self.queue:
            self.timer = self.loop.call_at(self.queue[0][0], self._fire)

    def _fire(self):
        self.timer = None
        now = self.loop.time()
        while self.queue and self.queue[0][0] <= now:
            self.send(self.queue.popleft()[1])
        self._arm()


class Down(asyncio.DatagramProtocol):
    def __init__(self, lane):
        self.lane = lane

    def datagram_received(self, data, addr):
        self.lane.push(data)

    def error_received(self, exc):
        pass


class Relay(asyncio.DatagramProtocol):
    def __init__(self, loop, opts):
        self.loop, self.opts, self.clients = loop, opts, {}
        self.dice = random.Random(opts.seed)
        self.stats = collections.Counter()
        self.host_up = Uplink(opts.host_up, opts.queue / 1000)

    def connection_made(self, transport):
        self.transport = transport

    def error_received(self, exc):
        pass

    def _line(self, number):
        o = self.opts
        own = o.lines[number - 1] if number <= len(o.lines) else (o.delay, o.jitter, o.loss)
        return Line(*own, reorder_pct=o.reorder, burst=o.burst, stall=o.stall)

    def datagram_received(self, data, addr):
        client = self.clients.get(addr)
        if client is None:
            number = len(self.clients) + 1
            line = self._line(number)
            down = Lane(self.loop, "down", lambda d: self.transport.sendto(d, addr), line, self.host_up, self.dice, self.stats)
            client = {"number": number, "line": line, "down": down, "up": None, "pending": [data]}
            self.clients[addr] = client
            fut = asyncio.ensure_future(self.loop.create_datagram_endpoint(
                lambda: Down(down), remote_addr=("127.0.0.1", self.opts.target_port)))

            def ready(f, client=client):
                transport = f.result()[0]
                uplink = Uplink(self.opts.client_up, self.opts.queue / 1000)
                client["up"] = Lane(self.loop, "up", transport.sendto, line, uplink, self.dice, self.stats)
                for d in client.pop("pending"):
                    client["up"].push(d)
            fut.add_done_callback(ready)
        elif client["up"] is None:
            client["pending"].append(data)
        else:
            client["up"].push(data)

    def _picked(self, words, at):
        number = int(words[at]) if len(words) > at else 0
        return [c for c in self.clients.values() if number in (0, c["number"]) and c["up"] is not None]

    def command(self, text):
        """Does one control command and returns its answer."""
        words = text.split()
        if not words:
            return "what?"
        if words[0] in ("cut", "hold") and len(words) > 1:
            picked = self._picked(words, 2)
            for client in picked:
                for lane in (client["up"], client["down"]):
                    getattr(lane, words[0])(float(words[1]))
            return "%s %d" % (words[0], len(picked))
        if words[0] == "line" and len(words) > 3:
            picked = self._picked(words, 5)
            numbers = [float(w) for w in words[1:5]]
            for client in picked:
                client["line"].set(*numbers)
            if len(words) <= 5:
                self.opts.delay, self.opts.jitter, self.opts.loss = numbers[:3]
                self.opts.lines = []
            return "line %d" % len(picked)
        if words[0] == "rate" and len(words) > 2:
            self.host_up.kbps, self.opts.client_up = float(words[1]), float(words[2])
            for client in self._picked(words, 99):
                client["up"].uplink.kbps = self.opts.client_up
            return "rate"
        if words[0] == "stats":
            said = json.dumps(dict(self.stats, clients=len(self.clients)))
            self.stats.clear()
            return said
        return "what?"


class Control(asyncio.DatagramProtocol):
    def __init__(self, relay):
        self.relay = relay

    def connection_made(self, transport):
        self.transport = transport

    def datagram_received(self, data, addr):
        try:
            said = self.relay.command(data.decode())
        except ValueError as why:
            said = "what? %s" % why
        self.transport.sendto(said.encode(), addr)


def read_args(argv):
    parser = argparse.ArgumentParser(description="A bad line on this machine; see the file's head.")
    for name, kind in (("listen_port", int), ("target_port", int), ("delay", float), ("jitter", float), ("loss", float), ("seconds", float)):
        parser.add_argument(name, type=kind)
    parser.add_argument("reorder", type=float, nargs="?", default=0.0)
    parser.add_argument("--burst", type=float, default=1.0)
    parser.add_argument("--stall", type=lambda t: (float(t.split(":")[0]), float(t.split(":")[1]) / 1000), default=None)
    parser.add_argument("--host-up", type=float, default=0.0)
    parser.add_argument("--client-up", type=float, default=0.0)
    parser.add_argument("--queue", type=float, default=400.0)
    parser.add_argument("--lines", type=lambda t: [tuple(float(n) for n in one.split("/")) for one in t.split(",")], default=[])
    parser.add_argument("--seed", type=int, default=None)
    parser.add_argument("--control", type=int, default=0)
    return parser.parse_args(argv)


async def main(opts):
    loop = asyncio.get_running_loop()
    _, relay = await loop.create_datagram_endpoint(lambda: Relay(loop, opts), local_addr=("127.0.0.1", opts.listen_port))
    if opts.control:
        await loop.create_datagram_endpoint(lambda: Control(relay), local_addr=("127.0.0.1", opts.control))
    await asyncio.sleep(opts.seconds)
    print("RELAY", dict(relay.stats), flush=True)


if __name__ == "__main__":
    asyncio.run(main(read_args(sys.argv[1:])))
