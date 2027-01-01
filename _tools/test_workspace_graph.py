import json, subprocess, tempfile, unittest
from pathlib import Path
from workspace_graph import build,check

class GraphTests(unittest.TestCase):
    def setUp(self):
        self.temp=tempfile.TemporaryDirectory();self.root=Path(self.temp.name)
        subprocess.run(["git","init","-q",str(self.root)],check=True)
    def tearDown(self):self.temp.cleanup()
    def write(self,name,content):
        p=self.root/name;p.parent.mkdir(parents=True,exist_ok=True);p.write_text(content)
    def stage(self):subprocess.run(["git","-C",str(self.root),"add","."],check=True);subprocess.run(["git","-C",str(self.root),"-c","user.name=T","-c","user.email=t@example.invalid","commit","-qm","fixture"],check=True)
    def test_inventory_and_navigation(self):
        self.write("START_HERE.md","[inventory](INVENTORY.md)\n[task](task/CONTEXT.md)\n")
        self.write("INVENTORY.md","# inventory")
        self.write("task/CONTEXT.md","[entry](../START_HERE.md)")
        self.write(".gitignore","secret\n");self.write("secret","private")
        self.write("orphan.txt","x");self.stage()
        g=build(self.root);self.assertTrue(check(g));self.assertIn(".gitignore",g["inventory_covered"]);self.assertIn("orphan.txt",g["inventory_only"]);self.assertNotIn("secret",g["inventory_covered"])
        self.assertIn("task/CONTEXT.md",g["parents"]);self.assertFalse(any(e["kind"]=="contains" and e["from"]=="START_HERE.md" for e in g["edges"]))
        self.write("task/CONTEXT.md","changed");self.assertNotEqual(g["fingerprint"],build(self.root)["fingerprint"])
    def test_missing_required_route_and_inventory(self):
        self.write("START_HERE.md","[task](task/CONTEXT.md)");self.write("task/CONTEXT.md","# task");self.write("INVENTORY.md","# isolated");self.write("other/CONTEXT.md","# isolated");self.stage()
        g=build(self.root);self.assertFalse(check(g));self.assertIn("other/CONTEXT.md",g["required_unreachable"]);self.assertEqual([],g["inventory_covered"])
    def test_missing_tracked_file(self):
        self.write("START_HERE.md","[inventory](INVENTORY.md)");self.write("INVENTORY.md","# inventory");self.write("file.txt","x");self.stage();(self.root/"file.txt").unlink()
        self.assertFalse(check(build(self.root)))
if __name__=="__main__":unittest.main()
