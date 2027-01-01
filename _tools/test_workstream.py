import json,tempfile,unittest
from pathlib import Path
from workstream import route,save
from verification.run_test import command
class WorkstreamTests(unittest.TestCase):
    def test_decisions(self):
        self.assertEqual(route(True,False,False,False,False)["level"],0)
        self.assertEqual(route(False,True,False,False,False)["level"],1)
        self.assertEqual(route(False,True,True,False,False)["level"],2)
        self.assertEqual(route(False,False,False,True,True)["action"],"CONTINUE_INDEPENDENT")
        self.assertEqual(route(False,False,False,True,True)["level"],3)
        self.assertTrue(route(False,False,False,False,True)["block_dependent"])
        self.assertEqual(route(True,True,True,True,False,True)["action"],"PERSIST_AND_WAIT")
    def test_persistence(self):
        with tempfile.TemporaryDirectory() as d:
            r={k:"fixture" for k in ("task","base","owner","scope","inputs","outputs","last_check","next_action")};r["decisions"]=[{"decision":"owner review","alternatives":[],"consequence":"blocked","dependency":"task A","status":"deferred"}]
            p=save(Path(d),"test",r);self.assertEqual(r,json.loads(p.read_text()))
            with self.assertRaises(ValueError):save(Path(d),"../bad",r)
    def test_container_command(self):
        c=command("sha256:"+"a"*64,"fixture",["python","-V"])
        for flag in ("--network=none","--read-only","--pull=never","--cap-drop=ALL","--rm"):self.assertIn(flag,c)
        self.assertNotIn("--privileged",c);self.assertNotIn("-v",c)
        with self.assertRaises(ValueError):command("latest","fixture",["python"])
if __name__=="__main__":unittest.main()
