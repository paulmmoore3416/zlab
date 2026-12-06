#!/usr/bin/env python3
"""Tiny z/OSMF REST client (stdlib only).

Talks to mvsMF on the zlab MVS 3.8J system, and speaks the same z/OSMF
REST API (restjobs, restfiles, restconsoles) that real z/OS exposes, so the
habits you build here carry over to z/OSMF on IBM Z Xplore or at work.

  zosmf.py job FILE.jcl [--dd DDNAME|--all] [--quiet]   submit, wait, show result
  zosmf.py jobs [PREFIX] [--owner OWNER]                list jobs on the spool
  zosmf.py spool JOBNAME JOBID [--dd DDNAME]            print a job's output
  zosmf.py purge JOBNAME JOBID                          delete a job's output
  zosmf.py cmd "D A,L"                                  issue an operator command
  zosmf.py ds PATTERN                                   list data sets
  zosmf.py members DSN                                  list PDS members
  zosmf.py cat DSN[(MEMBER)]                            print a data set / member
  zosmf.py sub 'DSN(MEMBER)' [--all|--dd DD]             submit JCL stored on the host system
  zosmf.py put FILE DSN[(MEMBER)]                       upload a text file (like zowe files upload)
  zosmf.py info                                         server info

Environment: ZOSMF_URL (default http://localhost:8080), ZOSMF_USER (HERC01),
ZOSMF_PASS (CUL8TR), ZOSMF_INSECURE=1 to skip TLS verification (self-signed).
"""
import base64, json, os, re, signal, ssl, sys, time, urllib.error, urllib.parse, urllib.request

signal.signal(signal.SIGPIPE, signal.SIG_DFL)  # quiet when piped to head
URL = os.environ.get("ZOSMF_URL", "http://localhost:8080").rstrip("/")
USER = os.environ.get("ZOSMF_USER", "HERC01")
PASS = os.environ.get("ZOSMF_PASS", "CUL8TR")
CTX = ssl._create_unverified_context() if os.environ.get("ZOSMF_INSECURE") else None
TTY = sys.stdout.isatty()


def c(code, s):
    return f"\033[{code}m{s}\033[0m" if TTY else s


def req(method, path, body=None, ctype="application/json", raw=False):
    data = body.encode() if isinstance(body, str) else body
    r = urllib.request.Request(URL + "/zosmf" + path, data=data, method=method)
    r.add_header("Authorization", "Basic " + base64.b64encode(f"{USER}:{PASS}".encode()).decode())
    r.add_header("X-CSRF-ZOSMF-HEADER", "true")  # required by real z/OSMF, ignored by mvsMF
    if data is not None:
        r.add_header("Content-Type", ctype)
    try:
        with urllib.request.urlopen(r, timeout=60, context=CTX) as resp:
            out = resp.read().decode("utf-8", "replace")
    except urllib.error.HTTPError as e:
        msg = e.read().decode("utf-8", "replace")
        sys.exit(c(31, f"HTTP {e.code} {method} {path}: {msg[:500]}"))
    except urllib.error.URLError as e:
        sys.exit(c(31, f"Cannot reach z/OSMF at {URL}: {e.reason}\n"
                       "Is the VM up (zlab status) and MVS IPLed (zlab ipl)?"))
    if raw:
        return out
    return json.loads(out) if out.strip() else None


def rc_color(rc):
    if rc is None:
        return c(33, "(none)")
    m = re.search(r"CC (\d+)", rc)
    if m:
        n = int(m.group(1))
        return c(32 if n == 0 else 33 if n <= 4 else 31, rc)
    return c(31, rc)  # ABEND Sxxx / JCL ERROR


def spool(job, jid, dd=None):
    for f in req("GET", f"/restjobs/jobs/{job}/{jid}/files"):
        if dd and f["ddname"] != dd.upper():
            continue
        print(c(36, f"--- {f['stepname']}.{f['ddname']} ({f.get('procstep') or ''}) ---"))
        print(req("GET", f"/restjobs/jobs/{job}/{jid}/files/{f['id']}/records", raw=True), end="")


def step_summary(job, jid):
    """Pull IEF142I / IEF472I / IEF453I style lines out of JESYSMSG."""
    for f in req("GET", f"/restjobs/jobs/{job}/{jid}/files"):
        if f["ddname"] in ("JESYSMSG", "JESMSGLG"):
            text = req("GET", f"/restjobs/jobs/{job}/{jid}/files/{f['id']}/records", raw=True)
            for line in text.splitlines():
                if re.search(r"IEF142I|IEF272I|IEF450I|IEF472I|IEF453I|IEF212I|IEF452I|IEC\d+I|IEA995I|IEF\d+I .*JCL ERROR|COMPLETION CODE|ABEND", line):
                    print("  " + line.strip())


def cmd_job(args, from_ds=False):
    path = args[0]
    dd = None
    if "--dd" in args:
        dd = args[args.index("--dd") + 1]
    if from_ds:  # JCL already lives in a data set: submit by name like ISPF SUB
        j = req("PUT", "/restjobs/jobs", json.dumps({"file": "//'" + path.strip("'") + "'"}))
        return wait_and_report(j, args, dd)
    jcl = open(path, encoding="utf-8").read()
    for n, line in enumerate(jcl.splitlines(), 1):
        if line.startswith("//") and len(line.rstrip()) > 71 and "--force" not in args:
            sys.exit(c(31, f"{path}:{n}: JCL runs past column 71 ({len(line.rstrip())} chars). "
                           "Column 72 is the continuation column; split the statement."))
    j = req("PUT", "/restjobs/jobs", jcl, ctype="text/plain")
    return wait_and_report(j, args, dd)


def wait_and_report(j, args, dd):
    job, jid = j["jobname"], j["jobid"]
    print(f"Submitted {c(1, job)} {jid}", flush=True)
    t0 = time.time()
    while j["status"] != "OUTPUT":
        if time.time() - t0 > int(os.environ.get("ZOSMF_TIMEOUT", "300")):
            sys.exit(c(31, f"{job} {jid} still {j['status']} after timeout (zlab oper '$DA')"))
        time.sleep(1.5)
        j = req("GET", f"/restjobs/jobs/{job}/{jid}")
    print(f"{job} {jid} ended: {rc_color(j['retcode'])}")
    if "--quiet" not in args:
        step_summary(job, jid)
    if "--all" in args or dd:
        spool(job, jid, dd)
    # machine-readable last line for scripts / tests
    print(f"RESULT {job} {jid} {j['retcode']}", file=sys.stderr)
    return 0


def cmd_jobs(args):
    prefix = args[0] if args and not args[0].startswith("--") else "*"
    owner = args[args.index("--owner") + 1] if "--owner" in args else "*"
    jobs = req("GET", "/restjobs/jobs?" + urllib.parse.urlencode({"owner": owner, "prefix": prefix}))
    print(f"{'JOBNAME':9} {'JOBID':9} {'OWNER':8} {'CLASS':5} {'STATUS':7} RETCODE")
    for j in jobs:
        print(f"{j['jobname']:9} {j['jobid']:9} {j.get('owner') or '':8} {j.get('class') or '':5} "
              f"{j['status']:7} {rc_color(j.get('retcode')) if j['status'] == 'OUTPUT' else ''}")


def cmd_cmd(args):
    r = req("PUT", "/restconsoles/consoles/defcn", json.dumps({"cmd": " ".join(args)}))
    out = r.get("cmd-response", "") if r else ""
    # mvsMF returns the multi-line response with \r separators
    print(out.replace("\r\n", "\n").replace("\r", "\n").rstrip())


def cmd_ds(args):
    r = req("GET", "/restfiles/ds?" + urllib.parse.urlencode({"dslevel": args[0]}))
    for d in r.get("items", []):
        print(f"{d.get('dsname',''):44} {d.get('vol','') or '':7} {d.get('dsorg','') or '':5} "
              f"{d.get('recfm','') or '':4} {d.get('lrecl','') or ''}")


def cmd_members(args):
    r = req("GET", f"/restfiles/ds/{urllib.parse.quote(args[0])}/member")
    for m in r.get("items", []):
        print(m.get("member"))


def cmd_cat(args):
    print(req("GET", f"/restfiles/ds/{urllib.parse.quote(args[0])}", raw=True), end="")


def cmd_put(args):
    text = open(args[0], encoding="utf-8").read()
    for n, line in enumerate(text.splitlines(), 1):
        if len(line) > 80:
            sys.exit(c(31, f"{args[0]}:{n}: line is {len(line)} chars; records are 80 bytes"))
    req("PUT", f"/restfiles/ds/{urllib.parse.quote(args[1])}", text, ctype="text/plain", raw=True)
    print(f"uploaded {args[0]} -> {args[1]}")


def main():
    if len(sys.argv) < 2 or sys.argv[1] in ("-h", "--help", "help"):
        print(__doc__)
        return 0
    op, args = sys.argv[1], sys.argv[2:]
    if op == "job":
        return cmd_job(args)
    if op == "jobs":
        return cmd_jobs(args)
    if op == "spool":
        spool(args[0], args[1], args[args.index("--dd") + 1] if "--dd" in args else None)
        return 0
    if op == "purge":
        req("DELETE", f"/restjobs/jobs/{args[0]}/{args[1]}")
        print(f"purged {args[0]} {args[1]}")
        return 0
    if op == "cmd":
        return cmd_cmd(args)
    if op == "ds":
        return cmd_ds(args)
    if op == "members":
        return cmd_members(args)
    if op == "cat":
        return cmd_cat(args)
    if op == "sub":
        return cmd_job(args, from_ds=True)
    if op == "put":
        return cmd_put(args)
    if op == "info":
        print(json.dumps(req("GET", "/info"), indent=2))
        return 0
    sys.exit(f"unknown command {op}; see --help")


if __name__ == "__main__":
    sys.exit(main())
