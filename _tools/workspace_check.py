#!/usr/bin/env python3
"""Structure gate only: deterministic validation, never evidence of gameplay or full QA."""
from pathlib import Path
import json,re,subprocess,sys
root=Path(__file__).resolve().parent.parent
errors=[]
ids=[]
for f in sorted((root/"quality/register").glob("u*.md")):
    ids += re.findall(r"^\| ([RO]\d+-U\d+-\d+) \|",f.read_text(),re.M)
if not ids: errors.append("No QA questions")
if len(ids)!=len(set(ids)): errors.append("Duplicate QA IDs")
required=["AGENTS.md","START_HERE.md","CONTEXT.md","project/profile.md","project/current-state.md","setup/CONTEXT.md","turnover/current.md"]
for f in required:
    if not (root/f).is_file(): errors.append("Missing "+f)
for a in ["CLAUDE.md","GEMINI.md"]:
    if (root/a).read_text().strip().replace("./","")!="@AGENTS.md": errors.append("Bad startup adapter "+a)
p=root/"quality/assessment.json"
statuses={}
if p.exists():
    try:
        records=json.loads(p.read_text())["assessments"]
        for item in records:
            key=item["id"]; status=item["status"]
            if key not in ids or key in statuses: errors.append("Unknown or repeated ID "+key)
            statuses[key]=status
            if status not in {"PASS","FAIL","NOT_TESTED","N/A"}: errors.append("Invalid status "+key)
            if status in {"PASS","FAIL"} and not all(item.get(k) for k in ("evidence","date","reviewer")): errors.append("Missing evidence metadata "+key)
            if status=="N/A" and not item.get("rationale"): errors.append("Missing applicability rationale "+key)
            if status=="FAIL" and not item.get("remediation"): errors.append("Missing remediation "+key)
    except (ValueError,KeyError,TypeError) as exc: errors.append("Invalid assessment: "+str(exc))
cmd=[sys.executable,"-I",str(root/"vendor/icm-architect/scripts/links.py"),str(root),"--skip","vendor"]
if subprocess.run(cmd).returncode: errors.append("Workspace links failed")
if subprocess.run([sys.executable, str(root/"_tools/research_intake.py"), "validate"]).returncode: errors.append("Research source index failed")
if subprocess.run([sys.executable, str(root/"_tools/workspace_graph.py"), "--check"]).returncode: errors.append("Workspace graph failed")
try:
    registry=json.loads((root/"_tools/registry.json").read_text())
    tools=registry["tools"]
    if registry["schema_version"]!=1 or len({t["id"] for t in tools})!=len(tools): raise ValueError("invalid registry")
    for t in tools:
        path=(root/t["path"]).resolve()
        if not path.is_relative_to(root/"_tools") or not path.is_file(): raise ValueError("invalid tool path")
        if not all(t.get(k) for k in ("id","capability","source","license","requirements","cost","execution","level","evidence","limitations")): raise ValueError("incomplete tool entry")
except (OSError,ValueError,KeyError,TypeError) as e: errors.append("Tool registry: "+str(e))
if "--checkpoint" in sys.argv[1:] and subprocess.run([sys.executable, str(root/"_tools/checkpoint.py"), "check"]).returncode: errors.append("Checkpoint freshness failed")
print(f"{len(ids)} QA checks; {len(statuses)} dispositions; {len(set(ids)-set(statuses))} unrecorded (NOT_TESTED)")
for e in errors: print("ERROR:",e)
print("FAIL: structure gate" if errors else "PASS: structure gate only; semantic QA is separate")
sys.exit(bool(errors))
