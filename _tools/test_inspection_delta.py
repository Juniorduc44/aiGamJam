from contextlib import redirect_stdout
import io
from pathlib import Path
from tempfile import TemporaryDirectory
import unittest
import inspection_delta as d


class DeltaTest(unittest.TestCase):
    def setUp(self):
        self.slide = {'alternate_00.png', 'part_00.png'}
        self.enterContext(redirect_stdout(io.StringIO()))

    def test_only_target(self):
        d.check(self.slide | d.SCENES, d.MOTION, {0})

    def test_unchanged_candidate(self):
        with self.assertRaisesRegex(ValueError, 'missing intended'):
            d.check(set(), set(), {0})

    def test_unrelated_part(self):
        with self.assertRaisesRegex(ValueError, 'protected'):
            d.check(self.slide | {'part_01.png'}, d.MOTION, {0})

    def test_default_is_protected(self):
        with self.assertRaisesRegex(ValueError, 'protected'):
            d.check(self.slide, d.MOTION | {'control.png'}, {0})

    def test_corrupt_manifest(self):
        with TemporaryDirectory() as root:
            path = Path(root) / 'manifest.txt'
            path.write_text(('a'*64+'  a.png\n')*2)
            with self.assertRaises(ValueError):
                d.manifest(path, {'a.png'})

    def test_declared_frame(self):
        d.check({'part_04.png', 'alternate_04.png'}, {'high.png'}, {4})
        with self.assertRaises(ValueError):
            d.check(set(), set(), {42})

    def test_crown_requires_all_upper_views_and_protects_heel(self):
        views = {'top.png','top-alt.png','high.png','high-alt.png'}
        d.check(self.slide, d.MOTION, {0}, views)
        for wrong in (views | {'low.png'}, views - {'top.png'}):
            with self.assertRaisesRegex(ValueError,'Upper-surface'):
                d.check(self.slide, d.MOTION, {0}, wrong)
