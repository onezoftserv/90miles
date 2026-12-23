"""Tests of the bad line itself (udp_relay.py): what it does to each packet is what it says.

python3 -I -m unittest discover -s tools/net -p 'test_*.py'
"""
import collections, importlib.util, json, os, random, unittest

_SPEC = importlib.util.spec_from_file_location("udp_relay", os.path.join(os.path.dirname(os.path.abspath(__file__)), "udp_relay.py"))
relay = importlib.util.module_from_spec(_SPEC)
_SPEC.loader.exec_module(relay)


class Clock:
    """An event loop's clock and timers, moved by hand."""

    def __init__(self):
        self.now, self.timers = 0.0, []

    def time(self):
        return self.now

    def call_at(self, when, what, *args):
        self.timers.append((when, len(self.timers), what, args))
        return self.timers[-1]

    def run_to(self, until):
        while True:
            due = [t for t in self.timers if t[0] <= until]
            if not due:
                break
            first = min(due, key=lambda t: t[:2])
            self.timers.remove(first)
            self.now = max(self.now, first[0])
            first[2](*first[3])
        self.now = until


def lane(clock, line, kbps=0.0, queue_s=0.4, seed=1):
    came = []
    stats = collections.Counter()
    made = relay.Lane(clock, "down", lambda d: came.append((clock.now, d)), line, relay.Uplink(kbps, queue_s), random.Random(seed), stats)
    return made, came, stats


class TestLane(unittest.TestCase):
    def test_a_packet_waits_the_delay_and_no_more_than_the_jitter(self):
        clock = Clock()
        made, came, stats = lane(clock, relay.Line(50, 20, 0))
        for i in range(200):
            clock.run_to(i * 0.1)
            made.push(b"x")
        clock.run_to(30)
        waits = [at - i * 0.1 for i, (at, _) in enumerate(came)]
        self.assertEqual(len(came), 200)
        self.assertGreaterEqual(min(waits), 0.05 - 1e-9)
        self.assertLessEqual(max(waits), 0.07 + 1e-9)
        self.assertGreater(max(waits) - min(waits), 0.015)
        self.assertEqual(stats["down_bytes"], 200 * (1 + relay.HEADERS))

    def test_packets_never_change_places_unless_asked(self):
        clock = Clock()
        made, came, _ = lane(clock, relay.Line(30, 100, 0))
        for i in range(300):
            clock.run_to(i * 0.005)
            made.push(b"%d" % i)
        clock.run_to(10)
        self.assertEqual([int(d) for _, d in came], list(range(300)))
        made, came, stats = lane(clock, relay.Line(30, 0, 0, reorder_pct=20))
        for i in range(300):
            clock.run_to(10 + i * 0.005)
            made.push(b"%d" % i)
        clock.run_to(20)
        self.assertNotEqual([int(d) for _, d in came], list(range(300)))
        self.assertEqual(sorted(int(d) for _, d in came), list(range(300)))
        self.assertGreater(stats["down_late"], 30)

    def test_the_share_lost_is_the_share_asked_for_in_runs_as_long_as_asked(self):
        for burst in (1.0, 4.0):
            losses = relay.Losses(random.Random(5))
            line = relay.Line(0, 0, 5, burst=burst)
            lost = [losses.lose(line) for _ in range(200000)]
            self.assertAlmostEqual(sum(lost) / len(lost), 0.05, delta=0.006)
            runs = sum(1 for a, b in zip([False] + lost, lost) if b and not a)
            self.assertAlmostEqual(sum(lost) / runs, burst if burst > 1 else 1.05, delta=0.25)

    def test_a_cut_loses_what_was_on_its_way_and_a_hold_does_not(self):
        clock = Clock()
        made, came, _ = lane(clock, relay.Line(100, 0, 0))
        made.push(b"on its way")
        made.cut(1.0)
        clock.run_to(0.5)
        made.push(b"in the cut")
        clock.run_to(1.2)
        made.push(b"after")
        clock.run_to(2.0)
        self.assertEqual([d for _, d in came], [b"after"])
        made.push(b"held")
        made.hold(3.0)
        clock.run_to(4.9)
        made.push(b"held too")
        self.assertEqual(len(came), 1)
        clock.run_to(6.0)
        self.assertEqual([d for _, d in came], [b"after", b"held", b"held too"])

    def test_a_slow_upload_makes_a_queue_and_a_full_one_drops(self):
        clock = Clock()
        made, came, stats = lane(clock, relay.Line(0, 0, 0), kbps=80, queue_s=0.4)
        size = 100 - relay.HEADERS  # 100 bytes on the wire: 10 ms at 80 kbit/s
        for _ in range(100):
            made.push(b"x" * size)
        clock.run_to(5)
        self.assertAlmostEqual(came[0][0], 0.01)
        self.assertAlmostEqual(came[9][0], 0.1)
        self.assertAlmostEqual(len(came), 40, delta=1)
        self.assertEqual(stats["down_full"], 100 - len(came))

    def test_stalls_come_as_often_as_asked_and_let_all_through_at_the_end(self):
        clock = Clock()
        made, came, stats = lane(clock, relay.Line(10, 0, 0, stall=(5.0, 0.3)))
        for i in range(20000):
            clock.run_to(i * 0.02)
            made.push(b"x")
        clock.run_to(500)
        self.assertEqual(len(came), 20000)
        self.assertAlmostEqual(stats["down_stall"], 400 / 5.3, delta=25)
        self.assertAlmostEqual(max(b[0] - a[0] for a, b in zip(came, came[1:])), 0.31, delta=0.03)


class TestCommands(unittest.TestCase):
    def setUp(self):
        self.clock = Clock()
        self.relay = relay.Relay(self.clock, relay.read_args(["7788", "7789", "10", "5", "1", "60", "--seed=3", "--lines=20/0/0,40/0/0"]))
        for number in (1, 2):
            line = self.relay._line(number)
            lanes = [relay.Lane(self.clock, way, lambda d: None, line, relay.Uplink(0, 0.4), random.Random(1), self.relay.stats) for way in ("up", "down")]
            self.relay.clients[number] = {"number": number, "line": line, "up": lanes[0], "down": lanes[1]}

    def test_each_client_has_the_line_given_for_it(self):
        self.assertEqual([c["line"].delay for c in self.relay.clients.values()], [0.02, 0.04])
        self.assertEqual(self.relay._line(3).delay, 0.01)

    def test_a_cut_may_be_of_one_client_or_of_all(self):
        self.assertEqual(self.relay.command("cut 2 1"), "cut 1")
        self.assertEqual([c["up"].cut_until for c in self.relay.clients.values()], [2.0, 0.0])
        self.assertEqual(self.relay.command("cut 3"), "cut 2")
        self.assertEqual([c["down"].cut_until for c in self.relay.clients.values()], [3.0, 3.0])

    def test_the_line_and_the_rates_change_while_it_runs(self):
        self.relay.command("line 100 50 5 0 2")
        self.assertEqual([c["line"].delay for c in self.relay.clients.values()], [0.02, 0.1])
        self.relay.command("rate 2000 500")
        self.assertEqual(self.relay.host_up.kbps, 2000)
        self.assertEqual(self.relay.clients[1]["up"].uplink.kbps, 500)

    def test_the_counts_are_since_the_last_time_asked(self):
        self.relay.clients[1]["down"].push(b"x")
        self.assertEqual(json.loads(self.relay.command("stats"))["down"], 1)
        self.assertNotIn("down", json.loads(self.relay.command("stats")))

    def test_what_it_does_not_know_it_says(self):
        for text in ("", "dance", "cut"):
            self.assertEqual(self.relay.command(text), "what?")


if __name__ == "__main__":
    unittest.main()
