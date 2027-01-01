#!/usr/bin/env python3
"""Synthetic source identity regression tests; never uses a real transcript."""
import hashlib
import json
import tempfile
import unittest
from pathlib import Path
from research_intake import identify, load_index, youtube_id

class IntakeTests(unittest.TestCase):
    def setUp(self):
        self.tmp = tempfile.TemporaryDirectory()
        self.addCleanup(self.tmp.cleanup)
        self.root = Path(self.tmp.name)
        (self.root / "research").mkdir()
        (self.root / "research/R001.md").write_text("synthetic metadata")
        self.path = self.root / "input.txt"
        self.path.write_bytes(b"synthetic input")
        self.source = {"id":"R001","title":"Synthetic","url":"https://www.youtube.com/watch?v=abcdefghijk",
                       "sha256":hashlib.sha256(self.path.read_bytes()).hexdigest(),"access":"test",
                       "redistribution":"test","status":"test","record":"research/R001.md"}
    def index(self, entries):
        (self.root / "research/source-index.json").write_text(json.dumps({"schema_version":1,"sources":entries}))
    def test_new(self):
        self.assertEqual(identify(self.path, None, [])["candidate_next_id"], "R001")
    def test_duplicate(self):
        item = identify(self.path, None, [self.source])
        self.assertEqual(item["status"], "EXACT_DUPLICATE")
        self.assertIsNone(item["candidate_next_id"])
    def test_revision(self):
        self.path.write_bytes(b"changed synthetic input")
        item = identify(self.path, "https://youtu.be/abcdefghijk?t=10", [self.source])
        self.assertEqual(item["status"], "POSSIBLE_REVISION")
        self.assertEqual(item["same_video_review"], ["R001"])
    def test_next(self):
        self.path.write_bytes(b"different source")
        self.assertEqual(identify(self.path, None, [self.source])["candidate_next_id"], "R002")
    def test_url_forms(self):
        self.assertEqual(youtube_id("https://youtube.com/shorts/abcdefghijk"), "abcdefghijk")
        self.assertEqual(youtube_id("https://youtu.be/abcdefghijk"), "abcdefghijk")
        self.assertIsNone(youtube_id("https://youtube.com.example.org/watch?v=abcdefghijk"))
    def test_valid_index(self):
        self.index([self.source])
        self.assertEqual(len(load_index(self.root)), 1)
    def test_duplicate_id(self):
        self.index([self.source,self.source])
        with self.assertRaises(ValueError):
            load_index(self.root)
    def test_duplicate_hash(self):
        self.index([self.source,dict(self.source,id="R002")])
        with self.assertRaises(ValueError):
            load_index(self.root)
    def test_missing_record(self):
        self.index([dict(self.source,record="research/missing.md")])
        with self.assertRaises(ValueError):
            load_index(self.root)
    def test_unknown_hash_requires_reason(self):
        self.index([dict(self.source,sha256=None)])
        with self.assertRaises(ValueError):
            load_index(self.root)
        self.index([dict(self.source,sha256=None,fingerprint_unavailable_reason="No exact bytes")])
        self.assertEqual(len(load_index(self.root)),1)

if __name__ == "__main__":
    unittest.main()
