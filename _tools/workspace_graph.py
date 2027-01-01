#!/usr/bin/env python3
"""Generate a scoped, local Git relationship graph; no network or third-party dependencies."""
import argparse, collections, hashlib, json, os, posixpath, re, subprocess
from pathlib import Path
from urllib.parse import unquote, urlsplit
ROOT = Path(__file__).resolve().parent.parent
ENTRY = "START_HERE.md"
INVENTORY = "INVENTORY.md"

def git(root, *args):
    return subprocess.check_output(["git", "-C", str(root), *args])

def build(root):
    root = root.resolve()
    files = sorted(set(os.fsdecode(p) for p in git(root, "ls-files", "-z").split(b"\0") if p))
    dirs = {"."}
    for f in files:
        dirs.update(str(p) for p in Path(f).parents)
    nodes = set(files) | dirs
    edges = []
    missing = []
    fingerprint = hashlib.sha256()
    def add(a,b,k,line=None):
        row = {"from":a,"to":b,"kind":k}
        if line is not None: row["line"] = line
        if row not in edges: edges.append(row)
    def resolve(a,target,relative_only=False):
        s=unquote(target.strip("<>").split("#")[0]).rstrip("/")
        if not s or urlsplit(s).scheme or s.startswith("/") or any(x in s for x in "{}*?<>|"): return None
        candidates=[posixpath.normpath(posixpath.join(posixpath.dirname(a),s))]
        if not relative_only: candidates.append(posixpath.normpath(s))
        return next((v for v in candidates if v in nodes),None)
    for n in sorted(nodes-{"."}):
        add(posixpath.dirname(n) or ".",n,"contains")
    if INVENTORY in nodes: add(INVENTORY,".","inventory")
    for f in files:
        p=root/f
        if p.is_symlink() or not p.is_file():
            missing.append(f);continue
        raw=p.read_bytes()
        fingerprint.update(len(os.fsencode(f)).to_bytes(8,"big")+os.fsencode(f)+hashlib.sha256(raw).digest())
        if not f.endswith((".md",".json")): continue
        fence=None
        for i,line in enumerate(raw.decode("utf-8",errors="replace").splitlines(),1):
            if f.endswith(".md"):
                s=line.lstrip()
                if s.startswith(("~~~","```")):
                    mark=s[:3];fence=None if fence==mark else fence or mark;continue
                if fence:continue
                for m in re.finditer(r"\[[^\]]*\]\((<[^>]+>|[^)\s]+)\)",line):
                    b=resolve(f,m[1],True)
                    if b:add(f,b,"link",i)
                for m in re.finditer(r"`([^`]+)`",line):
                    for t in m[1].split():
                        if ("/" in t or "." in t) and (b:=resolve(f,t)):add(f,b,"path mention",i)
                if (m:=re.fullmatch(r"@(\S+\.md)",line.strip())) and (b:=resolve(f,m[1])):add(f,b,"startup import",i)
            else:
                for m in re.finditer(r'"([^"]+)"',line):
                    if ("/" in m[1] or "." in m[1]) and (b:=resolve(f,m[1])):add(f,b,"JSON path",i)
    def reachable(kinds):
        adj=collections.defaultdict(set)
        for e in edges:
            if e["kind"] in kinds:adj[e["from"]].add(e["to"])
        parents={ENTRY:None} if ENTRY in nodes else {}
        queue=collections.deque(parents)
        while queue:
            a=queue.popleft()
            for b in sorted(adj[a]):
                if b not in parents:parents[b]=a;queue.append(b)
        return parents
    reference_kinds={"link","path mention","startup import","JSON path"}
    direct=reachable(reference_kinds)
    # An inventory edge is allowed only when INVENTORY is navigationally reachable.
    # Do not let containment from a reference to a folder artificially satisfy the inventory gate.
    covered=[]
    if INVENTORY in direct and not missing:
        physical=collections.defaultdict(list)
        for e in edges:
            if e["kind"]=="contains":physical[e["from"]].append(e["to"])
        seen={"."}; pending=collections.deque(["."])
        while pending:
            for child in physical[pending.popleft()]:
                if child not in seen:seen.add(child);pending.append(child)
        covered=sorted(seen)
    required=[p for p in files if not p.startswith(("vendor/","_templates/")) and (p.endswith("/CONTEXT.md") or p in (ENTRY,INVENTORY,"AGENTS.md","CONTEXT.md"))]
    # Startup adapter points toward entry, not the reverse; it is discoverable through inventory.
    required.remove("AGENTS.md") if "AGENTS.md" in required else None
    return {"head":git(root,"rev-parse","HEAD").decode().strip(),"fingerprint":fingerprint.hexdigest(),
            "nodes":[{"path":p,"type":"folder" if p in dirs else "file"} for p in sorted(nodes)],
            "edges":edges,"parents":direct,"inventory_covered":covered,
            "inventory_only":sorted(nodes-set(direct)),"required_unreachable":sorted(set(required)-set(direct)),
            "missing_or_symlink":missing}

def check(data):
    return set(data["inventory_covered"])=={n["path"] for n in data["nodes"]} and bool(data["inventory_covered"]) and not data["required_unreachable"] and not data["missing_or_symlink"]

HTML = """<!doctype html><html lang="en"><meta charset="utf-8"><meta name="viewport" content="width=device-width, initial-scale=1"><title>Workspace relationship graph</title>
<style>body{font:15px system-ui;margin:2rem auto;padding:0 1rem;max-width:1000px;color:#e2e8f0;background:#101722}button,select{font:inherit;padding:.55rem;color:inherit;background:#25354a;border:1px solid #63809c;border-radius:.5rem;max-width:100%}button{cursor:pointer;overflow-wrap:anywhere}button:hover{background:#334e68}h1{font-size:1.5rem}#route{text-align:center;display:grid;gap:.3rem;justify-items:center;margin:1rem}#route button:last-child{background:#175c47}#next{display:grid;grid-template-columns:repeat(auto-fit,minmax(180px,1fr));gap:.6rem}#next div{text-align:center;display:grid;gap:.3rem}small{color:#afc1d6;overflow-wrap:anywhere}section{margin:1rem 0;padding:1rem;border:1px solid #35475d;border-radius:.5rem}select{width:100%}a{color:#9edcfb}code{overflow-wrap:anywhere}</style>
<h1>Workspace relationship graph</h1><p id="summary"></p><label>View <select id="mode"><option value="nav">Directed navigation</option><option value="tree">Complete inventory / containment</option></select></label><label>File or folder <select id="pick"></select></label><section><div id="route"></div><h2 id="heading">Outgoing connections</h2><div id="next"></div></section><section><h2>Selected node</h2><div id="detail"></div><h3>Incoming references</h3><div id="incoming"></div></section>
<script type="application/json" id="data">__DATA__</script><script>
const d=JSON.parse(document.getElementById('data').textContent), nodes=d.nodes.map(n=>n.path), $=id=>document.getElementById(id), root='START_HERE.md', inv='INVENTORY.md';let selected=root;
const text=(tag,t)=>{const x=document.createElement(tag);x.textContent=t;return x}, btn=p=>{const x=text('button',p);x.onclick=()=>{selected=p;draw()};return x}, refs=d.edges.filter(e=>!['contains','inventory'].includes(e.kind));
const types=(a,b)=>[...new Set(refs.filter(e=>e.from===a&&e.to===b).map(e=>e.kind))].join(', ');
function draw(){const tree=$('mode').value==='tree';$('pick').value=selected;$('summary').textContent=d.nodes.length+' nodes · '+Object.keys(d.parents).length+' reference-reachable · '+d.inventory_only.length+' inventory-only · snapshot '+d.head.slice(0,12);$('route').replaceChildren();$('next').replaceChildren();$('incoming').replaceChildren();$('detail').replaceChildren();
let chain=[];if(tree){let p=selected;while(p!=='.'){chain.unshift(p);p=p.includes('/')?p.slice(0,p.lastIndexOf('/')):'.'}chain.unshift(root,inv,'.');if(selected===root||selected===inv)chain=[root,...(selected===inv?[inv]:[])];}
else if(Object.hasOwn(d.parents,selected)){let p=selected;while(p!==null){chain.unshift(p);p=d.parents[p]}}
else{$('route').append(btn(root),text('p','No extracted directed reference path'),btn(selected))}
chain.forEach((p,i)=>{if(i)$('route').append(text('small','↓ '+(tree?(i===1?'link':i===2?'inventory':'contains'):types(chain[i-1],p))));$('route').append(btn(p))});
let es=tree?d.edges.filter(e=>e.from===selected&&['contains','inventory'].includes(e.kind)):refs.filter(e=>e.from===selected);if(tree&&selected===root)es=[{to:inv,kind:'link'}];
for(const p of [...new Set(es.map(e=>e.to))]){const box=text('div','');box.append(btn(p),text('small',tree?es.find(e=>e.to===p).kind:types(selected,p)));$('next').append(box)}if(!es.length)$('next').append(text('small','No further connections detected.'));
$('detail').append(text('code',selected),text('p',d.nodes.find(n=>n.path===selected).type+' · '+(Object.hasOwn(d.parents,selected)?'Reference-reachable':'Inventory-only')));for(const e of refs.filter(e=>e.to===selected)){const row=text('p','');row.append(btn(e.from),text('small',' '+e.kind+' · line '+e.line));$('incoming').append(row)}}
for(const p of nodes){const o=text('option',p+(Object.hasOwn(d.parents,p)?'':' [inventory-only]'));o.value=p;$('pick').append(o)}$('pick').onchange=()=>{selected=$('pick').value;draw()};$('mode').onchange=()=>{selected=root;draw()};draw();
</script></html>"""

def main():
    p=argparse.ArgumentParser(description=__doc__)
    p.add_argument("--check",action="store_true");p.add_argument("--json",type=Path);p.add_argument("--html",type=Path)
    a=p.parse_args(); d=build(ROOT)
    if a.json:a.json.write_text(json.dumps(d,indent=2),encoding="utf-8")
    if a.html:a.html.write_text(HTML.replace("__DATA__",json.dumps(d).replace("<","\\u003c")),encoding="utf-8")
    print(f"{len(d['nodes'])} nodes, {len(d['edges'])} typed edges, {len(d['parents'])} reference-reachable, {len(d['inventory_covered'])} inventory covered")
    print("Inventory-only:", ", ".join(d["inventory_only"]))
    print("Missing required routes:", d["required_unreachable"], "Missing/unsupported tracked files:", d["missing_or_symlink"])
    print("PASS: structural graph" if check(d) else "FAIL: structural graph")
    return int(not check(d)) if a.check else 0
if __name__=="__main__":raise SystemExit(main())
