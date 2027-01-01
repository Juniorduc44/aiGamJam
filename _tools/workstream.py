#!/usr/bin/env python3
"""Record one workstream and classify declared decision facts; never grants authority."""
import argparse, json, os, tempfile
from pathlib import Path

def route(predefined,authorized,reversible,deferrable,independent,mandatory_gate=False):
    if mandatory_gate: level=4
    elif predefined: level=0
    elif authorized and not reversible: level=1
    elif authorized and reversible: level=2
    elif deferrable: level=3
    else: level=4
    return {"level":level,"action":("CONTINUE" if level<=2 else "CONTINUE_INDEPENDENT" if independent else "PERSIST_AND_WAIT"),
            "queue_review":level>=3,"block_dependent":level==4}

def save(root,stream,record):
    if not stream or not all(c.isalnum() or c in "-_" for c in stream):raise ValueError("Invalid stream ID")
    required=("task","base","owner","scope","inputs","outputs","last_check","next_action","decisions")
    if any(k not in record for k in required):raise ValueError("Missing record fields")
    if not isinstance(record["decisions"],list):raise ValueError("decisions must be list")
    for d in record["decisions"]:
        if not all(k in d for k in ("decision","alternatives","consequence","dependency","status")):raise ValueError("Incomplete decision")
    folder=root/".workstreams";folder.mkdir(exist_ok=True)
    if folder.is_symlink():raise ValueError("State path is symlink")
    dest=folder/(stream+".json")
    with tempfile.NamedTemporaryFile(mode="w",dir=folder,delete=False,encoding="utf-8") as f:
        json.dump(record,f,indent=2);f.write("\n");temp=Path(f.name)
    os.replace(temp,dest)
    return dest

def main():
    p=argparse.ArgumentParser(description=__doc__);sub=p.add_subparsers(dest="cmd",required=True)
    r=sub.add_parser("route")
    for name in ("predefined","authorized","reversible","deferrable","independent","mandatory-gate"):r.add_argument("--"+name,action="store_true")
    s=sub.add_parser("save");s.add_argument("stream");s.add_argument("record",type=Path)
    a=p.parse_args()
    if a.cmd=="route":print(json.dumps(route(a.predefined,a.authorized,a.reversible,a.deferrable,a.independent,a.mandatory_gate)))
    else:print(save(Path(__file__).resolve().parent.parent,a.stream,json.loads(a.record.read_text())))
if __name__=="__main__":main()
