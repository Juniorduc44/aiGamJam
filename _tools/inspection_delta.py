"""Compare Godot inspection captures against the pinned pre-review-03 studio."""
import argparse
import hashlib
from pathlib import Path
import re

VIEWS = Path(__file__).resolve().parents[1] / 'experiments/inspection/views'
STUDIO = {f'{angle}_{i:02}.png' for i in range(42) for angle in ('part', 'alternate')}
SCENES = {'grid.png', 'assembly.png', 'kick.png', 'swap.png'}
FRAME = {f'{view}{light}.png' for view in ('side', 'top', 'lower', 'high', 'low')
         for light in ('', '-alt')}
MOTION = {'motion.png', 'motion-alt.png'}
DEFAULT = {'assembly.png', 'assembly-alt.png', 'control.png'}


def manifest(path, expected):
    rows = {}
    for line in path.read_text().splitlines():
        digest, name = line.split()
        if name in rows or not re.fullmatch('[a-f0-9]{64}', digest):
            raise ValueError(f'{path}: duplicate or invalid record {name}')
        rows[name] = digest
    if set(rows) != expected:
        raise ValueError(f'{path}: wrong views {sorted(set(rows) ^ expected)}')
    return rows


def changes(folder, pinned, expected):
    baseline = manifest(pinned, expected)
    if {p.name for p in folder.glob('*.png')} != expected:
        raise ValueError(f'{folder}: incomplete or unexpected PNG set')
    changed = set()
    for name, digest in baseline.items():
        data = (folder / name).read_bytes()
        if data[:8] != b'\x89PNG\r\n\x1a\n' or data[12:24] != b'IHDR\0\0\x05\0\0\0\x02\xd0':
            raise ValueError(f'{folder / name}: expected 1280x720 PNG')
        if hashlib.sha256(data).hexdigest() != digest:
            changed.add(name)
    return changed


def check(studio, finish, pieces, crown=None):
    if not pieces <= set(range(42)):
        raise ValueError('Piece numbers are zero based, 0 through 41')
    targets = {f'{angle}_{i:02}.png' for i in pieces for angle in ('part', 'alternate')}
    errors = []
    if crown is not None:
        upper = {v for v in FRAME if v.startswith(('top', 'high'))}
        if crown != upper:
            errors.append(f'Upper-surface comparison mismatch {sorted(upper ^ crown)}')
        # The studio may expose a small portion of the new top from one angle.
        if 4 not in pieces:
            print("Frame studio differences:", *sorted(studio & {"part_04.png","alternate_04.png"}))
            studio = studio - {'part_04.png', 'alternate_04.png'}
    for label, found, required, allowed in (
        ('Studio', studio, targets, targets | SCENES),
        ('Fixed cameras', finish, MOTION if 0 in pieces else set(),
         MOTION | (FRAME if 4 in pieces else set()))):
        print(f'{label} changed ({len(found)}):', *sorted(found))
        if required - found:
            errors.append(f'{label} missing intended differences {sorted(required - found)}')
        if found - allowed:
            errors.append(f'{label} protected views changed {sorted(found - allowed)}')
    if errors:
        raise ValueError('\n'.join(errors))


def main():
    parser = argparse.ArgumentParser(description=__doc__)
    parser.add_argument('shots', type=Path)
    parser.add_argument('finish', type=Path)
    parser.add_argument('--crown', type=Path)
    parser.add_argument('--pieces', nargs='+', type=int, required=True)
    args = parser.parse_args()
    studio = changes(args.shots, VIEWS / 'finish/studio/manifest.txt', STUDIO | SCENES)
    finish = changes(args.finish, VIEWS / 'finish/after/manifest.txt', FRAME | DEFAULT | MOTION)
    crown = None
    if args.crown:
        previous = manifest(VIEWS / 'finish/after/manifest.txt', FRAME | DEFAULT | MOTION)
        if {p.name for p in args.crown.glob('*.png')} != FRAME:
            raise ValueError('Incomplete crown images')
        crown = {f for f in FRAME if hashlib.sha256((args.crown/f).read_bytes()).hexdigest() != previous[f]}
        print('Optional frame changed:', *sorted(crown))
    check(studio, finish, set(args.pieces), crown)
    print(f'{103-len(studio)-len(finish)} identical PNGs. Inspect changed artwork separately.')


if __name__ == '__main__':
    main()
