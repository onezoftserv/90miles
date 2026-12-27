"""toc-toc: plays joining a friend's house between two real copies of the game, each behind a router of its own,
with the invitation alone and then with "Toc, toc", and says who got in and by which. The houses are Linux network namespaces and the routers real ones: the
kernel's own NAT and firewall, and miniupnpd for those that open a port when asked. Nothing leaves this machine.
Manual, never in CI: it needs root, iproute2, nftables and miniupnpd.

usage, from the repository root:
  python3 -I tools/net/two_homes.py --godot godot [--hosts abierto,sin-upnp] [--friends abierto] [--out DIR]
Each house is one of HOMES below; every host is tried with every friend. A pair takes 15 to 40 s; --at-once 4 plays
four of them at a time.
"""
import argparse, concurrent.futures, itertools, json, os, pathlib, shutil, signal, subprocess, sys, time

ROOT = pathlib.Path(__file__).resolve().parents[2]
NFT_TABLE = "filter"

# What stands between a computer and the street.
#   upnp: the router opens a port when a program asks. hand: somebody opened 7777 in it by hand.
#   above: another router over it: "box" (the company's, at home) or "company" (one address for many houses).
#   ports: "kept" as they are when the router can, or "random" for each one it speaks to.
#   windows: "allow" the game, or "block" it for whoever was not spoken to first.
#   answers: the router answers a stranger's packet ("nobody here") where most drop it, and so remembers who wrote.
#   six: the house has IPv6 too, which no router shares or changes: it only keeps out who was not called.
HOMES = {
    "abierto": {"upnp": True},
    "a-mano": {"hand": True},
    "sin-upnp": {},
    "contesta": {"answers": True},
    "windows-dijo-que-no": {"upnp": True, "windows": "block"},
    "dos-routers": {"upnp": True, "above": "box"},
    "dos-routers-abiertos": {"upnp": True, "above": "box", "above_upnp": True},
    "compartida": {"upnp": True, "above": "company"},
    "compartida-sin-cambiar": {"upnp": True, "above": "company", "ports": "kept"},
    "movil": {"above": "company", "ports": "random"},
    "compartida-con-ipv6": {"upnp": True, "above": "company", "six": True},
    "sin-upnp-con-ipv6": {"six": True},
}


def run(*command, check=True):
    done = subprocess.run(command, capture_output=True, text=True)
    if check and done.returncode != 0:
        raise SystemExit("%s\n%s%s" % (" ".join(command), done.stdout, done.stderr))
    return done.stdout


def inside(space, *command, check=True):
    return run("ip", "netns", "exec", space, *command, check=check)


class Street:
    """The internet: one wire that every company and every house with an address of its own hangs from."""

    def __init__(self, tag):
        self.tag, self.spaces, self.daemons = tag, [], []
        self.wire = self.space("calle")
        inside(self.wire, "ip", "link", "add", "br0", "type", "bridge")
        inside(self.wire, "ip", "link", "set", "br0", "up")

    def space(self, name):
        full = "%s-%s" % (self.tag, name)
        run("ip", "netns", "add", full)
        self.spaces.append(full)
        inside(full, "ip", "link", "set", "lo", "up")
        return full

    def cable(self, a, a_name, b, b_name):
        run("ip", "link", "add", a_name, "netns", a, "type", "veth", "peer", "name", b_name, "netns", b)
        inside(a, "ip", "link", "set", a_name, "up")
        inside(b, "ip", "link", "set", b_name, "up")

    def router(self, name, address, over=None, gateway=None, lan="192.168.1.1/24", upnp=False, hand=None, ports="kept", answers=False):
        """A router whose `wan` hangs from `over` (the street by default) and serves `lan`."""
        me = self.space(name)
        if over is None:
            port = "p%d" % len(self.spaces)
            self.cable(self.wire, port, me, "wan")
            inside(self.wire, "ip", "link", "set", port, "master", "br0")
        else:
            port = "l%d" % len(self.spaces)
            self.cable(over, port, me, "wan")
            inside(over, "ip", "link", "set", port, "master", "lan")
        inside(me, "ip", "addr", "add", address, "dev", "wan")
        if gateway:
            inside(me, "ip", "route", "add", "default", "via", gateway)
        inside(me, "ip", "link", "add", "lan", "type", "bridge")
        inside(me, "ip", "addr", "add", lan, "dev", "lan")
        inside(me, "ip", "link", "set", "lan", "up")
        inside(me, "sysctl", "-qw", "net.ipv4.ip_forward=1")
        opened = ""
        if hand:
            opened = "iif \"wan\" udp dport 7777 dnat ip to %s:7777" % hand
        rules = """
table inet filter {
  chain miniupnpd { }
  chain forward { type filter hook forward priority 0; policy drop;
    ct state established,related accept
    ct status dnat accept
    iifname "lan" accept
    jump miniupnpd; }
  chain input { type filter hook input priority 0; policy %s;
    ct state established,related accept
    iifname { "lan", "lo" } accept; }
  chain prerouting_miniupnpd { }
  chain postrouting_miniupnpd { }
  chain prerouting { type nat hook prerouting priority -100; %s
    jump prerouting_miniupnpd; }
  chain postrouting { type nat hook postrouting priority 100;
    jump postrouting_miniupnpd
    meta nfproto ipv4 oifname "wan" masquerade%s; }
}""" % ("accept" if answers else "drop", opened, " fully-random" if ports == "random" else "")
        file = pathlib.Path("/tmp/%s.nft" % me)
        file.write_text(rules)
        inside(me, "nft", "-f", str(file))
        file.unlink()
        if upnp:
            conf = pathlib.Path("/tmp/%s.conf" % me)
            conf.write_text("\n".join([
                "ext_ifname=wan", "listening_ip=lan", "enable_upnp=yes", "enable_natpmp=yes", "enable_pcp_pmp=yes", "secure_mode=yes",
                "friendly_name=El router", "uuid=33ba3bfd-f203-426d-bff5-ac5fec246d%02x" % len(self.spaces),
                "upnp_table_name=filter", "upnp_nat_table_name=filter", "upnp_forward_chain=miniupnpd",
                "upnp_nat_chain=prerouting_miniupnpd", "upnp_nat_postrouting_chain=postrouting_miniupnpd",
                "allow 1024-65535 0.0.0.0/0 1024-65535", "deny 0-65535 0.0.0.0/0 0-65535", ""]))
            self.daemons.append(subprocess.Popen(
                ["ip", "netns", "exec", me, "miniupnpd", "-d", "-f", str(conf), "-P", "/tmp/%s.pid" % me],
                stdout=open("/tmp/%s.log" % me, "w"), stderr=subprocess.STDOUT, start_new_session=True))
        return me

    def computer(self, name, router, address="192.168.1.50/24", gateway="192.168.1.1", windows="allow"):
        me = self.space(name)
        port = "c%d" % len(self.spaces)
        self.cable(router, port, me, "eth0")
        inside(router, "ip", "link", "set", port, "master", "lan")
        inside(me, "ip", "addr", "add", address, "dev", "eth0")
        inside(me, "ip", "route", "add", "default", "via", gateway)
        if windows == "block":
            inside(me, "nft", "add table inet fw; add chain inet fw input { type filter hook input priority 0; policy drop; };"
                   " add rule inet fw input ct state established,related accept; add rule inet fw input iifname lo accept;"
                   " add rule inet fw input udp sport 1900 accept")
        return me

    def house(self, number, kind):
        """A computer behind what HOMES says. {computer, public}: public is what a page would say its address is."""
        told = HOMES[kind]
        name, street = "casa%d" % number, "45.0.%d.1" % number
        above = told.get("above")
        computer = "192.168.1.50"
        if above is None:
            router = self.router(name, street + "/16", upnp=told.get("upnp", False),
                                 hand=computer if told.get("hand") else None, ports=told.get("ports", "kept"),
                                 answers=told.get("answers", False))
        else:
            lan = "192.168.0.1/24" if above == "box" else "100.64.0.1/16"
            mine = "192.168.0.10/24" if above == "box" else "100.64.0.%d/16" % (10 + number)
            over = self.router(name + "-arriba", street + "/16", lan=lan, upnp=told.get("above_upnp", False),
                               ports=told.get("ports", "random" if above == "company" else "kept"))
            router = self.router(name, mine, over=over, gateway=lan.split("/")[0], upnp=told.get("upnp", False),
                                 ports=told.get("ports", "kept"))
        house = {"computer": self.computer(name + "-pc", router, windows=told.get("windows", "allow")), "public": street, "six": ""}
        if told.get("six"):
            house["six"] = self.six(number, router, house["computer"], above is not None)
        return house

    def six(self, number, router, computer, over):
        """IPv6 for the house: a prefix of its own, straight to the street, and a router that lets in only answers."""
        leg = "wan"
        if over:
            leg, port = "wan6", "s%d" % len(self.spaces)
            self.cable(self.wire, port, router, leg)
            inside(self.wire, "ip", "link", "set", port, "master", "br0")
            inside(router, "nft", "add rule inet filter input ip6 nexthdr icmpv6 accept")
        else:
            inside(router, "nft", "add rule inet filter input ip6 nexthdr icmpv6 accept")
        inside(router, "sysctl", "-qw", "net.ipv6.conf.all.forwarding=1")
        inside(router, "ip", "addr", "add", "2600:ff::%d/64" % number, "dev", leg, "nodad")
        inside(router, "ip", "addr", "add", "2600:%d::1/64" % number, "dev", "lan", "nodad")
        for other in range(1, 5):
            if other != number:
                inside(router, "ip", "route", "add", "2600:%d::/64" % other, "via", "2600:ff::%d" % other)
        mine = "2600:%d::50" % number
        inside(computer, "ip", "addr", "add", mine + "/64", "dev", "eth0", "nodad")
        inside(computer, "ip", "route", "add", "default", "via", "2600:%d::1" % number)
        return mine

    def pull_the_cable(self, house, seconds):
        """The computer finds itself with no network at all, says goodbye to nobody, and then has it again."""
        pc = house["computer"]
        inside(pc, "ip", "link", "set", "eth0", "down")
        time.sleep(seconds)
        inside(pc, "ip", "link", "set", "eth0", "up")
        inside(pc, "ip", "route", "add", "default", "via", "192.168.1.1")
        if house["six"]:
            inside(pc, "ip", "addr", "add", house["six"] + "/64", "dev", "eth0", "nodad", check=False)
            inside(pc, "ip", "route", "add", "default", "via", house["six"].replace("::50", "::1"), check=False)

    def pull_down(self):
        for each in self.daemons:
            if each.poll() is None:
                os.killpg(each.pid, signal.SIGKILL)
        for full in self.spaces:
            run("ip", "netns", "del", full, check=False)


def play(godot, host_kind, friend_kind, out, tag, press, wait_s, limit_s, cut_s):
    """One try. What the two copies said, joined."""
    # What an earlier run left there would be read as said in this one.
    shutil.rmtree(out, ignore_errors=True)
    out.mkdir(parents=True, exist_ok=False)
    out.chmod(0o755)
    street, started = Street(tag), []
    try:
        host, friend = street.house(1, host_kind), street.house(2, friend_kind)
        time.sleep(1.5)
        for role, home in (("host", host), ("friend", friend)):
            data = out / ("home_" + role)
            data.mkdir()
            started.append(subprocess.Popen(
                ["ip", "netns", "exec", home["computer"], godot, "--headless", "--path", "game", "res://tests/manual/two_homes.tscn", "--",
                 "--role=" + role, "--dir=%s" % out, "--public=" + home["public"], "--press=%d" % press,
                 "--wait=%d" % wait_s],
                cwd=ROOT, env=dict(os.environ, XDG_DATA_HOME=str(data)), stdout=open(out / (role + ".log"), "w"),
                stderr=subprocess.STDOUT, start_new_session=True))
        until = time.time() + limit_s
        while started[1].poll() is None and time.time() < until:
            time.sleep(0.2)
            if (out / "pull.txt").exists() and not (out / "mended.txt").exists():
                street.pull_the_cable(friend, cut_s)
                (out / "mended.txt").write_text("")
        said = {}
        for role in ("host", "friend"):
            file = out / (role + ".json")
            said[role] = json.loads(file.read_text()) if file.exists() else {}
        return said
    finally:
        for each in started:
            if each.poll() is None:
                os.killpg(each.pid, signal.SIGKILL)
        street.pull_down()


def entered(said, what, how_long):
    if what not in said:
        return "-"
    return "in, %s s" % said[how_long] if said[what] else "no"


def main():
    ask = argparse.ArgumentParser()
    ask.add_argument("--godot", default="godot")
    ask.add_argument("--hosts", default=",".join(HOMES))
    ask.add_argument("--friends", default="sin-upnp")
    ask.add_argument("--press", type=int, default=1, help="0: neither asks a router")
    ask.add_argument("--at-once", type=int, default=1)
    ask.add_argument("--out", default="/tmp/two_homes")
    ask.add_argument("--limit", type=int, default=120)
    ask.add_argument("--wait", type=int, default=15, help="seconds for toc, toc; a host that is \"contesta\" needs 190, and --limit 260")
    ask.add_argument("--cut", type=int, default=5, help="seconds without a network once the friend is in")
    asked = ask.parse_args()
    if os.geteuid() != 0:
        raise SystemExit("two_homes.py builds networks, so it needs root")
    out = pathlib.Path(asked.out).resolve()
    out.mkdir(parents=True, exist_ok=True)
    rows = ["| host | friend | the host's router said | with the invitation | with toc, toc | back after a cut |", "|---|---|---|---|---|---|"]
    print("\n".join(rows))
    pairs = list(itertools.product(asked.hosts.split(","), asked.friends.split(",")))

    def one(numbered):
        i, (host, friend) = numbered
        return play(asked.godot, host, friend, out / ("%02d-%s-%s" % (i, host, friend)), "h%d%02d" % (os.getpid() % 1000, i), asked.press, asked.wait, asked.limit, asked.cut)

    with concurrent.futures.ThreadPoolExecutor(asked.at_once) as pool:
        for (host, friend), said in zip(pairs, pool.map(one, enumerate(pairs))):
            mine, theirs = said["host"], said["friend"]
            rows.append("| %s | %s | %s | %s | %s | %s |" % (
                host, friend, mine.get("router", "not asked"), entered(theirs, "in", "join_s"),
                entered(theirs, "knocked_in", "knock_s"), entered(theirs, "back_in", "back_s")))
            print(rows[-1], flush=True)
    (out / "table.md").write_text("\n".join(rows) + "\n")


if __name__ == "__main__":
    main()
