"""Compare two E8 exterior-character packages using Python 3.9+ standard library."""
import argparse
from array import array
from contextlib import ExitStack
import csv
import mmap
from pathlib import Path
import sys

DEGREES = 120
X7 = bytes([0, 0, 0, 0, 0, 0, 1, 0])
X6 = bytes([0, 0, 0, 0, 0, 1, 0, 0])
X5 = bytes([0, 0, 0, 0, 1, 0, 0, 0])
X7_SQUARED = bytes([0, 0, 0, 0, 0, 0, 2, 0])


def read_package(folder, stack):
    dictionary = (folder / "DictFile.bin").read_bytes()
    n, extra = divmod(len(dictionary), 8)
    coeff = folder / "SolFileE8.bin"
    if extra or n == 0 or coeff.stat().st_size != 8 * n * DEGREES:
        raise ValueError(f"{folder}: expected 8 bytes per key and 120 signed 64-bit coefficients per key")
    handle = stack.enter_context(coeff.open("rb"))
    data = stack.enter_context(mmap.mmap(handle.fileno(), 0, access=mmap.ACCESS_READ))
    # Locate the unit exponent of the adjoint. Accommodate both array orientations.
    candidates = []
    for transposed in (False, True):
        def key(i):
            if transposed:
                return dictionary[i::n]
            return dictionary[8*i:8*i+8]
        locations = {}
        for i in range(n):
            a = key(i)
            if a in (X7, X6, X5, X7_SQUARED):
                locations[a] = i
        if len(locations) != 4:
            continue
        for by_degree in (True, False):
            def entry(k, a):
                idx = (k-1)*n + locations[a] if by_degree else DEGREES*locations[a]+k-1
                return data[8*idx:8*idx+8]
            for endian in ("little", "big"):
                if all(int.from_bytes(entry(k, a), endian, signed=True) == value
                       for k, a, value in [(1, X7, 1), (1, X6, 0), (2, X6, 1),
                                           (2, X7, 1), (3, X5, 1), (3, X7, -1),
                                           (3, X7_SQUARED, 1)]):
                    candidates.append((transposed, by_degree, endian))
    if len(candidates) != 1:
        raise ValueError(f"{folder}: ambiguous or unrecognized layout. Check E8Char.nb and the first three degrees.")
    transposed, by_degree, endian = candidates[0]
    keys = {}
    for i in range(n):
        a = dictionary[i::n] if transposed else dictionary[8*i:8*i+8]
        if a in keys:
            raise ValueError(f"{folder}: duplicate exponent {tuple(a)}")
        keys[a] = i
    print(f"{folder}: {n:,} keys, dictionary {'8 x N' if transposed else 'N x 8'}, "
          f"coefficients {'120 x N' if by_degree else 'N x 120'}, {endian}-endian", flush=True)

    def row(k):
        if by_degree:
            values = array('q', data[8*n*(k-1):8*n*k])
        else:
            values = array('q', memoryview(data).cast('q')[k-1::DEGREES])
        if endian != sys.byteorder:
            values.byteswap()
        # -1 always indexes the implicit zero assigned to an absent exponent.
        values.append(0)
        return values
    return keys, row


def compare(args):
    with ExitStack() as stack:
        old, old_row = read_package(args.old, stack)
        new, new_row = read_package(args.new, stack)
        keys = list(old) + [a for a in new if a not in old]
        print(f"Union {len(keys):,}, old only {len(keys)-len(new):,}, new only {len(keys)-len(old):,}")
        left = [old.get(a, -1) for a in keys]
        right = [new.get(a, -1) for a in keys]
        del old, new
        report = stack.enter_context(args.report.open("x", newline="", encoding="utf-8"))
        writer = csv.writer(report)
        writer.writerow(["k", "union_size", "old_nonzero", "new_nonzero", "mismatches",
                         "max_abs_difference", "first_exponent", "old_value", "new_value"])
        total = 0
        for k in range(1, DEGREES+1):
            a, b = old_row(k), new_row(k)
            count = peak = 0
            first = ["", "", ""]
            for pos, (i, j) in enumerate(zip(left, right)):
                x, y = a[i], b[j]
                if x != y:
                    if count == 0:
                        first = [str(tuple(keys[pos])), x, y]
                    count += 1
                    peak = max(peak, abs(x-y))
            writer.writerow([k, len(keys), len(a)-a.count(0), len(b)-b.count(0),
                             count, peak, *first])
            report.flush()
            total += count
            if count or k % 10 == 0:
                print(f"k={k}: {count:,} mismatches" + (f", first {first}" if count else ""), flush=True)
        print(f"{'FAIL' if total else 'PASS'}: {total:,} coefficient differences across all 120 degrees.")
        return int(total != 0)


if __name__ == "__main__":
    parser = argparse.ArgumentParser(description=__doc__)
    parser.add_argument("old", type=Path)
    parser.add_argument("new", type=Path)
    parser.add_argument("report", type=Path, help="new CSV path, created exclusively")
    args = parser.parse_args()
    try:
        if args.old.samefile(args.new):
            raise ValueError("choose two distinct directories")
        sys.exit(compare(args))
    except (OSError, ValueError, OverflowError) as exc:
        print(f"Comparison stopped: {exc}", file=sys.stderr)
        sys.exit(2)
