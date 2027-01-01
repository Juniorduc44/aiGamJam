#!/usr/bin/env python3
"""Optional restricted Docker test runner; no auto-pull/install or host mounts."""
import argparse, json, re, shutil, subprocess, threading, uuid
from pathlib import Path

def command(image,name,argv):
    if not re.fullmatch(r"sha256:[0-9a-f]{64}",image):raise ValueError("Use a reviewed local immutable image ID")
    if not argv:raise ValueError("Explicit command required")
    return ["docker","run","--rm","--name",name,"--pull=never","--network=none","--read-only",
            "--user","65534:65534","--cap-drop=ALL","--security-opt=no-new-privileges",
            "--log-driver=none","--memory=512m","--cpus=1","--pids-limit=128","--tmpfs","/tmp:rw,noexec,nosuid,nodev,size=64m",
            "--entrypoint",argv[0],image,*argv[1:]]

def main():
    p=argparse.ArgumentParser(description=__doc__);p.add_argument("--image",required=True)
    p.add_argument("--timeout",type=int,default=60);p.add_argument("--authorized",action="store_true")
    p.add_argument("argv",nargs=argparse.REMAINDER);a=p.parse_args()
    argv=a.argv[1:] if a.argv[:1]==["--"] else a.argv
    if not a.authorized or not 1<=a.timeout<=300:p.error("Explicit authorization and timeout 1–300 seconds required")
    name="workspace-test-"+uuid.uuid4().hex
    try:cmd=command(a.image,name,argv)
    except ValueError as e:p.error(str(e))
    if not shutil.which("docker"):p.exit(2,"NOT_TESTED: Docker unavailable\n")
    folder=Path(__file__).resolve().parents[2]/".verification";folder.mkdir(exist_ok=True)
    if folder.is_symlink():p.exit(2,"Unsafe evidence directory\n")
    status="NOT_TESTED";code=None;cleanup=None;prefix=bytearray();proc=None;reader=None
    def drain(pipe):
        while chunk:=pipe.read(8192):
            prefix.extend(chunk[:max(0,65536-len(prefix))])
    try:
        proc=subprocess.Popen(cmd,stdout=subprocess.PIPE,stderr=subprocess.STDOUT)
        reader=threading.Thread(target=drain,args=(proc.stdout,),daemon=True);reader.start()
        code=proc.wait(timeout=a.timeout);status="EXITED" if code==0 else "FAILED"
    except subprocess.TimeoutExpired:
        status="TIMEOUT"
        if proc:proc.kill();proc.wait(timeout=5)
    except OSError:status="NOT_TESTED"
    finally:
        try:
            r=subprocess.run(["docker","rm","-f",name],capture_output=True,text=True,timeout=15)
            cleanup="removed_or_absent" if r.returncode==0 or "No such container" in r.stderr else "inspect_required"
        except (OSError,subprocess.TimeoutExpired):cleanup="inspect_required"
        if reader:reader.join(timeout=2)
    out=bytes(prefix).decode("utf-8",errors="replace")
    report=folder/(name+".json")
    report.write_text(json.dumps({"image":a.image,"container":name,"status":status,"exit_code":code,"cleanup":cleanup,
                                  "output_prefix":out,"note":"Private untrusted output. Exit zero is not semantic PASS; review acceptance criteria."},indent=2))
    print("Evidence:",report,"status:",status,"cleanup:",cleanup)
    return 0 if code==0 and cleanup=="removed_or_absent" else 1
if __name__=="__main__":raise SystemExit(main())
