"""Portable fixture, not native Blood output. Generate CSV and all-row VM test."""
from pathlib import Path
import sys
here = Path(__file__).resolve().parent
def wave(t):
    p=t%120
    return p*100 if p<30 else (60-p)*100 if p<90 else (p-120)*100
rows=[f"{t},{wave(t)},{wave(t+20)*3},{wave(t+9)*2},{wave(t+44)*2},{wave(t+16)}" for t in range(120)]
csv="frame,chest_roll,head_yaw,left_arm,right_arm,elbow\n"+"\n".join(rows)+"\n"
test='namespace zombie_pose\n\ntest "matches every reference fixture row" {\n' + ''.join(f'    assert row({t}) == "{row}\\n"\n' for t,row in enumerate(rows))+'}\n'
for path,content in [(here.parent/"game"/"idle.csv",csv),(here/"fixture_test.blood",test)]:
    if "--check" in sys.argv:
        if path.read_text()!=content: raise SystemExit(f"Mismatch: {path}")
    else: path.write_text(content)
