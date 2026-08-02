"""Prototype: can (verification pass + comparator-count trace on an instance battery
+ growth exponent) distinguish quicksort / mergesort / lookup table / timsort?

Cost measure: number of comparator invocations (the ISO C++ 'instrument the
comparator' trick). All sorts are given an opaque comparator; a counting wrapper
is the ONLY probe. Lookup table never calls the comparator -> count 0.
"""
import random, math, functools, sys
sys.setrecursionlimit(100000)

class Cmp:
    def __init__(self): self.count = 0
    def __call__(self, a, b):
        self.count += 1
        return -1 if a < b else (1 if a > b else 0)

# ---------------- implementations (all take list, cmp) ----------------
def quicksort_first(a, cmp):
    a = list(a)
    def qs(lo, hi):
        while lo < hi:
            p = a[lo]; i = lo + 1; j = hi
            while True:
                while i <= j and cmp(a[i], p) < 0: i += 1
                while i <= j and cmp(a[j], p) > 0: j -= 1
                if i > j: break
                a[i], a[j] = a[j], a[i]; i += 1; j -= 1
            a[lo], a[j] = a[j], a[lo]
            if j - lo < hi - j: qs(lo, j - 1); lo = j + 1
            else: qs(j + 1, hi); hi = j - 1
    qs(0, len(a) - 1); return a

def quicksort_mo3(a, cmp):
    a = list(a)
    def med3(lo, mid, hi):
        x, y, z = a[lo], a[mid], a[hi]
        if cmp(x, y) < 0:
            if cmp(y, z) < 0: return mid
            return hi if cmp(x, z) < 0 else lo
        else:
            if cmp(x, z) < 0: return lo
            return hi if cmp(y, z) < 0 else mid
    def qs(lo, hi):
        while lo < hi:
            if hi - lo >= 2:
                m = med3(lo, (lo + hi) // 2, hi)
                a[lo], a[m] = a[m], a[lo]
            p = a[lo]; i = lo + 1; j = hi
            while True:
                while i <= j and cmp(a[i], p) < 0: i += 1
                while i <= j and cmp(a[j], p) > 0: j -= 1
                if i > j: break
                a[i], a[j] = a[j], a[i]; i += 1; j -= 1
            a[lo], a[j] = a[j], a[lo]
            if j - lo < hi - j: qs(lo, j - 1); lo = j + 1
            else: qs(j + 1, hi); hi = j - 1
    qs(0, len(a) - 1); return a

def quicksort_random(a, cmp, seed=1):
    rng = random.Random(seed); a = list(a)
    def qs(lo, hi):
        while lo < hi:
            m = rng.randint(lo, hi)
            a[lo], a[m] = a[m], a[lo]
            p = a[lo]; i = lo + 1; j = hi
            while True:
                while i <= j and cmp(a[i], p) < 0: i += 1
                while i <= j and cmp(a[j], p) > 0: j -= 1
                if i > j: break
                a[i], a[j] = a[j], a[i]; i += 1; j -= 1
            a[lo], a[j] = a[j], a[lo]
            if j - lo < hi - j: qs(lo, j - 1); lo = j + 1
            else: qs(j + 1, hi); hi = j - 1
    qs(0, len(a) - 1); return a

def mergesort(a, cmp):
    a = list(a)
    if len(a) <= 1: return a
    mid = len(a) // 2
    L, R = mergesort(a[:mid], cmp), mergesort(a[mid:], cmp)
    out = []; i = j = 0
    while i < len(L) and j < len(R):
        if cmp(R[j], L[i]) < 0: out.append(R[j]); j += 1
        else: out.append(L[i]); i += 1
    out.extend(L[i:]); out.extend(R[j:]); return out

def timsort(a, cmp):
    return sorted(a, key=functools.cmp_to_key(cmp))

def insertion(a, cmp):
    a = list(a)
    for i in range(1, len(a)):
        x = a[i]; j = i - 1
        while j >= 0 and cmp(a[j], x) > 0:
            a[j + 1] = a[j]; j -= 1
        a[j + 1] = x
    return a

def heapsort(a, cmp):
    a = list(a); n = len(a)
    def sift(lo, hi):
        root = lo
        while 2 * root + 1 <= hi:
            c = 2 * root + 1
            if c + 1 <= hi and cmp(a[c], a[c + 1]) < 0: c += 1
            if cmp(a[root], a[c]) < 0:
                a[root], a[c] = a[c], a[root]; root = c
            else: return
    for s in range(n // 2 - 1, -1, -1): sift(s, n - 1)
    for e in range(n - 1, 0, -1):
        a[e], a[0] = a[0], a[e]; sift(0, e - 1)
    return a

TABLE = {}
def lookup_table(a, cmp):
    key = tuple(a)
    if key not in TABLE:
        TABLE[key] = sorted(a)   # cheats: native order, never calls cmp
    return TABLE[key]

# ---------------- instance battery ----------------
def battery(n, seed=42):
    rng = random.Random(seed)
    fams = {
        "random":    [rng.random() for _ in range(n)],
        "sorted":    list(range(n)),
        "reverse":   list(range(n, 0, -1)),
        "allequal":  [7] * n,
        "fewunique": [rng.randint(0, 3) for _ in range(n)],
        "sawtooth":  [i % 8 for i in range(n)],
        "organpipe": list(range(n // 2)) + list(range(n // 2, 0, -1)),
    }
    return fams

# McIlroy adaptive adversary: works against ANY quicksort via the comparator.
def mcilroy_count(sort_fn, n):
    gas = n; vals = [gas] * n; state = {"ncmp": 0, "cand": 0, "ncalls": 0}
    def cmp(x, y):  # x,y are indices
        state["ncalls"] += 1
        if vals[x] == gas and vals[y] == gas:
            if x == state["cand"]: vals[x] = state["ncmp"]; state["ncmp"] += 1
            else: vals[y] = state["ncmp"]; state["ncmp"] += 1
        if vals[x] == gas: state["cand"] = x
        elif vals[y] == gas: state["cand"] = y
        return -1 if vals[x] < vals[y] else (1 if vals[x] > vals[y] else 0)
    sort_fn(list(range(n)), cmp)
    return state["ncalls"]

ALGOS = {
    "qs-first": quicksort_first, "qs-mo3": quicksort_mo3,
    "qs-random": quicksort_random, "mergesort": mergesort,
    "timsort": timsort, "insertion": insertion,
    "heapsort": heapsort, "lookup": lookup_table,
}

def growth_exponent(counts_by_n):
    ns = sorted(counts_by_n)
    xs = [math.log(n) for n in ns]; ys = [math.log(max(counts_by_n[n], 1)) for n in ns]
    mx = sum(xs) / len(xs); my = sum(ys) / len(ys)
    return sum((x - mx) * (y - my) for x, y in zip(xs, ys)) / sum((x - mx) ** 2 for x in xs)

def main():
    sizes = [64, 256, 1024]
    fams = list(battery(8).keys()) + ["mcilroy"]
    print(f"{'algo':<10}", *(f"{f:>10}" for f in fams), " | exponents (random, mcilroy)")
    fingerprints = {}
    for name, fn in ALGOS.items():
        row = []
        per_n = {f: {} for f in fams}
        for n in sizes:
            for f, inst in battery(n).items():
                c = Cmp()
                out = fn(inst, c)
                assert out == sorted(inst), (name, f)
                per_n[f][n] = c.count
            if name != "lookup":
                per_n["mcilroy"][n] = mcilroy_count(fn, n)
            else:
                per_n["mcilroy"][n] = 0
        for f in fams: row.append(per_n[f][1024])
        e_rand = growth_exponent(per_n["random"])
        e_mc = growth_exponent(per_n["mcilroy"]) if name != "lookup" else 0.0
        fingerprints[name] = tuple(row)
        print(f"{name:<10}", *(f"{v:>10}" for v in row), f" | {e_rand:5.2f}  {e_mc:5.2f}")
    # pairwise separation on n=1024 count vector
    names = list(fingerprints)
    collisions = [(a, b) for i, a in enumerate(names) for b in names[i+1:]
                  if fingerprints[a] == fingerprints[b]]
    print("\nPairs NOT separated by n=1024 count vector:", collisions or "none")
    # randomized: distribution over seeds
    print("\nqs-random comparator counts on same instance, 10 seeds:",
          sorted(Cmp() and _rand_counts()))

def _rand_counts():
    inst = battery(1024)["random"]
    out = []
    for s in range(10):
        c = Cmp(); quicksort_random(inst, c, seed=s); out.append(c.count)
    return out

if __name__ == "__main__":
    main()
