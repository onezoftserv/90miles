"""toc-toc: asks a real Windows two things the game counts on, and fails when either is not so.

  1. The game reads right whether Windows shuts it out (game/scripts/net/windows_door.gd), in a folder with
     spaces and an accent, and also for whoever is no administrator.
  2. A rule against the program stops whoever calls from outside, and does not stop the answer to a call the
     program made first. A Windows container stands for the other house: what it sends passes the firewall.

usage, on Windows, as an administrator, with Docker for Windows containers:
  python -I tools/net/windows_wall.py --godot Godot_v4.7.2-stable_win64_console.exe
It switches the firewall on, adds rules of its own and takes the rules away. Run by .github/workflows/windows-wall.yml.
"""
import argparse, json, os, pathlib, shutil, socket, subprocess, sys, tempfile, time

ROOT = pathlib.Path(__file__).resolve().parents[2]
RULE = "90 Millas, la pared"
IMAGE = "mcr.microsoft.com/windows/servercore:ltsc2025"
# UDP ports of this end: one with a rule in favour, one with a rule against that only listens, one with the same
# rule that calls first.
LET_IN, SHUT, CALLS_FIRST = 7771, 7772, 7773
CALLER_PORT = 7001

PROBE = """extends SceneTree

func _init() -> void:
	var door: RefCounted = (load("res://windows_door.gd") as GDScript).new()
	var out: String = OS.get_cmdline_user_args()[0]
	var began: int = Time.get_ticks_msec()
	door.look()
	door.finish()
	var told := FileAccess.open(out + ".new", FileAccess.WRITE)
	told.store_string(JSON.stringify({"state": door.State.find_key(door.state), "ms": Time.get_ticks_msec() - began, "program": door.program}))
	told.close()
	DirAccess.rename_absolute(out + ".new", out)
	quit()
"""

# What the other house does: calls all three ports all the time and writes down who answers.
CALLER = """
$socket = New-Object System.Net.Sockets.UdpClient(%(caller)d)
$from = New-Object System.Net.IPEndPoint([System.Net.IPAddress]::Any, 0)
$bytes = [System.Text.Encoding]::ASCII.GetBytes("llamo")
$until = (Get-Date).AddSeconds(%(seconds)d)
while ((Get-Date) -lt $until) {
  foreach ($port in %(ports)s) { [void]$socket.Send($bytes, $bytes.Length, "%(to)s", $port) }
  while ($socket.Available -gt 0) { [void]$socket.Receive([ref]$from); Write-Output "heard $($from.Port)" }
  Start-Sleep -Milliseconds 200
}
"""


def run(*command, check=True):
    done = subprocess.run([str(part) for part in command], capture_output=True, text=True, errors="replace")
    if check and done.returncode != 0:
        raise SystemExit("%s\n%s%s" % (" ".join(map(str, command)), done.stdout, done.stderr))
    return done.stdout.strip()


def shell(command, check=True):
    return run("powershell", "-NoProfile", "-Command", command, check=check)


def forget():
    shell("Get-NetFirewallRule -DisplayName '%s' -ErrorAction SilentlyContinue | Remove-NetFirewallRule" % RULE, check=False)


def rule(program, action, *more):
    """As the firewall's own question leaves it: inbound, for one program."""
    shell("New-NetFirewallRule -DisplayName '%s' -Direction Inbound -Program '%s' -Action %s %s | Out-Null" % (RULE, program, action, " ".join(more)))


def the_game_reads_it(godot):
    """What windows_door.gd says after each rule, asked by a copy of Godot in a folder like a player's."""
    # Resolved: Windows may name the folder short ("RUNNER~1"), and its rules hold the long name.
    home = pathlib.Path(tempfile.mkdtemp()).resolve() / "José Ñico" / "90 Millas"
    home.mkdir(parents=True)
    program = home / "90 Millas.exe"
    shutil.copy(godot, program)
    (home / "project.godot").write_text("config_version=5\n", encoding="utf-8")
    shutil.copy(ROOT / "game/scripts/net/windows_door.gd", home)
    (home / "probe.gd").write_text(PROBE, encoding="utf-8")
    # `runas /trustlevel` cannot pass quotes on, so whoever is no administrator runs this.
    asked = home.parents[1] / "ask.cmd"
    answer = home.parents[1] / "answer.json"
    asked.write_text('@chcp 65001 >nul\r\n@"%s" --headless --path "%s" -s res://probe.gd -- "%s"\r\n' % (program, home, answer), encoding="utf-8")
    # A folder everybody may write in, as a player's own is for them.
    run("icacls", home.parents[1], "/grant", "*S-1-5-32-545:(OI)(CI)F", "/T", "/Q")

    def ask(as_nobody):
        answer.unlink(missing_ok=True)
        if as_nobody:
            # Since Windows 11 22H2 it wants to be told which machine, or it answers "error 87".
            told = subprocess.run(["runas", "/machine:amd64", "/trustlevel:0x20000", str(asked)], capture_output=True, text=True, errors="replace")
        else:
            run("cmd", "/c", asked, check=False)
        until = time.time() + 60
        while not answer.exists() and time.time() < until:
            time.sleep(0.2)
        if as_nobody and not answer.exists():
            print("  runas said %d: %s%s" % (told.returncode, told.stdout, told.stderr), flush=True)
        return json.loads(answer.read_text(encoding="utf-8")) if answer.exists() else {"state": "no answer", "ms": 0}

    cases = [("no rule", [], "UNKNOWN"),
             ("a rule against, on public networks", [("Block", "-Profile Public", "-Protocol UDP")], "SHUT"),
             ("in favour at home, against outside", [("Block", "-Profile Public", "-Protocol UDP"), ("Allow", "-Profile Private", "-Protocol UDP")], "SOME"),
             ("in favour", [("Allow",)], "FREE")]
    slips = []
    for called, rules, expected in cases:
        forget()
        for each in rules:
            rule(program, *each)
        for as_nobody in (False, True):
            said = ask(as_nobody)
            who = "no administrator" if as_nobody else "administrator"
            print("  %-36s %-17s %s in %d ms" % (called, who, said["state"], said["ms"]), flush=True)
            if said["state"] != expected:
                slips.append("%s, %s: %s and not %s" % (called, who, said["state"], expected))
    forget()
    return slips


def listen(port):
    ear = socket.socket(socket.AF_INET, socket.SOCK_DGRAM)
    ear.bind(("0.0.0.0", port))
    ear.setblocking(False)
    return ear


def heard(ear):
    count = 0
    while True:
        try:
            ear.recvfrom(2048)
            count += 1
        except ConnectionResetError:
            continue
        except BlockingIOError:
            return count


def docker_is_up(limit_s=180):
    """Windows may be up before its Docker is, or with it stopped."""
    shell("Start-Service docker", check=False)
    until = time.time() + limit_s
    while subprocess.run(["docker", "version"], capture_output=True).returncode != 0:
        if time.time() > until:
            raise SystemExit("Docker does not answer after %d s: %s" % (limit_s, shell("Get-Service docker | Format-List Status, StartType", check=False)))
        time.sleep(3)


def the_answer_gets_in():
    """The container calls all the time; this end, with a rule against it, only listens and then calls too."""
    me = getattr(sys, "_base_executable", None) or sys.executable
    slips = []
    folder = pathlib.Path(tempfile.mkdtemp()).resolve()
    docker_is_up()
    run("docker", "pull", "-q", IMAGE)
    gateway = run("docker", "network", "inspect", "nat", "--format", "{{(index .IPAM.Config 0).Gateway}}")
    seconds = 40
    (folder / "caller.ps1").write_text(CALLER % {"caller": CALLER_PORT, "seconds": seconds, "to": gateway,
                                                 "ports": "%d,%d,%d" % (LET_IN, SHUT, CALLS_FIRST)}, encoding="utf-8")
    forget()
    rule(me, "Allow", "-Protocol UDP", "-LocalPort %d" % LET_IN)
    rule(me, "Block", "-Protocol UDP", "-LocalPort %d,%d" % (SHUT, CALLS_FIRST))
    ears = {port: listen(port) for port in (LET_IN, SHUT, CALLS_FIRST)}
    name = "la-otra-casa"
    run("docker", "rm", "-f", name, check=False)
    run("docker", "run", "-d", "--name", name, "-v", "%s:C:\\wall" % folder, IMAGE, "powershell", "-NoProfile", "-File", "C:\\wall\\caller.ps1")
    try:
        there = run("docker", "inspect", "-f", "{{range .NetworkSettings.Networks}}{{.IPAddress}}{{end}}", name)
        until = time.time() + 60
        before = {LET_IN: 0, SHUT: 0, CALLS_FIRST: 0}
        # Until the container has called for three whole seconds.
        while before[LET_IN] < 15 and time.time() < until:
            time.sleep(0.2)
            for port, ear in ears.items():
                before[port] += heard(ear)
        after = 0
        for _ in range(25):
            ears[CALLS_FIRST].sendto(b"\xff\xffTOC", (there, CALLER_PORT))
            time.sleep(0.2)
            after += heard(ears[CALLS_FIRST])
        still = heard(ears[SHUT])
        time.sleep(1)
        answers = run("docker", "logs", name).split("heard %d" % CALLS_FIRST)
    finally:
        run("docker", "rm", "-f", name, check=False)
        forget()
    print("  with a rule in favour, calls heard:               %d" % before[LET_IN])
    print("  with a rule against, only listening:              %d" % (before[SHUT] + before[CALLS_FIRST] + still))
    print("  with a rule against, having called first:         %d in 5 s" % after)
    print("  this end's calls heard in the other house:        %d" % (len(answers) - 1), flush=True)
    if before[LET_IN] == 0:
        slips.append("the container was never heard, so nothing was learnt")
    if before[SHUT] + before[CALLS_FIRST] + still > 0:
        slips.append("the firewall does not stand between the container and this computer, so nothing was learnt")
    if after == 0:
        slips.append("the answer to a call does not get past a rule against the program")
    return slips


def main():
    ask = argparse.ArgumentParser(description=__doc__.splitlines()[0])
    ask.add_argument("--godot", required=True, type=pathlib.Path)
    asked = ask.parse_args()
    if os.name != "nt":
        raise SystemExit("windows_wall.py asks Windows, so it runs on Windows")
    # As a home computer has it. A machine of the forge may have it off, and then no rule stands between anybody.
    shell("Set-NetFirewallProfile -Profile Domain,Private,Public -Enabled True -DefaultInboundAction Block")
    print("The firewall: " + shell("Get-NetFirewallProfile | Select-Object Name, Enabled, DefaultInboundAction | ConvertTo-Json -Compress"), flush=True)
    print("What the game reads of the firewall's rules:", flush=True)
    slips = the_game_reads_it(asked.godot.resolve())
    print("What the firewall lets in:", flush=True)
    slips += the_answer_gets_in()
    for slip in slips:
        print("NOT SO: " + slip)
    sys.exit(1 if slips else 0)


if __name__ == "__main__":
    main()
