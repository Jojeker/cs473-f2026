#!/usr/bin/env python3
"""Count instructions in items_find() for every swept datapoint."""
import re, sys, pathlib, collections

D = pathlib.Path(sys.argv[1])
pat = re.compile(r'datapoint_(\d+)_(\d+)_(True|False)\.s$')

def count(path, fn='items_find'):
    """Instructions between 'fn:' and its .size directive."""
    n, inside = 0, False
    for line in path.read_text().splitlines():
        if line.startswith(fn + ':'):
            inside = True
        elif inside and line.lstrip().startswith('.size'):
            break
        elif inside and re.match(r'\s+l\.', line):
            n += 1
    return n

rows = {}
for f in sorted(D.glob('datapoint_*.s')):
    m = pat.search(f.name)
    if m:
        rows[(int(m[1]), int(m[2]), m[3] == 'True')] = count(f)

counts = sorted({k[0] for k in rows})
dlens  = sorted({k[1] for k in rows})

# code size must not depend on PARAM_COUNT -- verify
assert all(len({rows[(c, d, p)] for c in counts}) == 1
           for d in dlens for p in (False, True)), "code size varies with PARAM_COUNT"

c0 = counts[0]
print(f"{'datalen':>8}{'unpacked':>10}{'packed':>8}{'delta':>7}{'increase':>10}")
incs = []
for d in dlens:
    u, p = rows[(c0, d, False)], rows[(c0, d, True)]
    inc = 100 * (p - u) / u
    incs.append(inc)
    print(f"{d:8d}{u:10d}{p:8d}{p-u:+7d}{inc:9.1f}%")
print(f"\nmean increase: {sum(incs)/len(incs):.1f}%   "
      f"min {min(incs):.1f}%   max {max(incs):.1f}%")
print(f"(identical for PARAM_COUNT in {counts}, so code size depends only on d and packing)")
