#!/usr/bin/env python3
"""spec-neighbors.py — nearest existing specs for a request, and a read-only overlap report (spec v128, Phase 4).

Works in any project that uses the /sdd-* skills: it acts on the current project's specs/ and specs/completed/
(or --specs-dir), reads them through the specs-parse.sh that sits next to this script, and never reads a path
inside the toolkit repo. Each spec becomes one document (title + user stories + acceptance criteria), scored with
TF-IDF (sublinear tf, light stemming, stopwords dropped) and compared by cosine similarity. Lexical, deterministic,
standard library only. It narrows what Claude reads; it does not replace Claude's judgment.

Usage:
  spec-neighbors.py --query TEXT|- [--neighbors 5] [--criteria] [--specs-dir DIR]
      Nearest specs to TEXT (- reads the text from stdin, the safe form for text that came from a user), one per line: score<TAB>band<TAB>vN<TAB>open|completed<TAB>category<TAB>title
      band is extend (>= 0.25), related (>= 0.15) or weak. --criteria adds each spec's user stories and criteria.
  spec-neighbors.py --report [--threshold 0.30] [--top 25] [--out FILE] [--specs-dir DIR]
      Pair counts by score, top pairs with shared terms, clusters, overlap per category. Writes only --out.
Exit codes: 0 ok (including no specs), 2 the index could not be read.
"""
import argparse, collections, math, os, re, subprocess, sys

EXTEND = 0.25     # nearest neighbor at or above this: offer to extend that spec (calibrated 2026-11-30, see spec v128)
RELATED = 0.15    # between RELATED and EXTEND: list as related
CRITERIA_LINES = 8
SCRIPT_DIR = os.path.dirname(os.path.abspath(__file__))
PARSE = os.path.join(SCRIPT_DIR, 'specs-parse.sh')
STOP = set('''a an the and or of to in on for with is are be as at by it its this that these those from into so than then when
where which who will can should must may not no if else any all each per via also only own given has have had do does done
make makes made using use used able want wants one two three new existing user users spec specs'''.split())


def log(step, outcome, **kw):
    extra = ' '.join('%s=%s' % kv for kv in kw.items())
    print(('spec-neighbors step=%s outcome=%s %s' % (step, outcome, extra)).rstrip(), file=sys.stderr)


def stem(w):
    for suf in ('ations', 'ation', 'ings', 'ing', 'ies', 'ied', 'ed', 'es', 's'):
        if w.endswith(suf) and len(w) - len(suf) >= 4:
            return w[:-len(suf)] + ('y' if suf in ('ies', 'ied') else '')
    return w


def tokens(text):
    return [stem(w) for w in re.findall(r'[a-z][a-z0-9\-]{2,}', text.lower()) if w not in STOP]


def load_specs(root):
    """Run the project's index through the sibling specs-parse.sh. Raises RuntimeError when it cannot be read."""
    if not os.path.isfile(PARSE):
        raise RuntimeError('specs-parse.sh not found next to the script: %s' % PARSE)
    try:
        r = subprocess.run(['bash', PARSE, 'requirements'], capture_output=True, text=True, cwd=root, timeout=60)
    except (OSError, subprocess.TimeoutExpired) as e:
        raise RuntimeError('cannot run specs-parse.sh: %s' % e)
    if r.returncode != 0:
        raise RuntimeError('specs-parse.sh requirements failed: %s' % r.stderr.strip()[:200])
    specs, cur = collections.OrderedDict(), None
    for ln in r.stdout.splitlines():
        p = ln.split('\t')
        if p[0] == 'SPEC' and len(p) >= 6:
            cur = p[1]
            specs[cur] = {'title': p[2], 'status': p[3], 'where': p[4], 'text': [p[2].replace('-', ' ')], 'lines': []}
        elif p[0] in ('US', 'AC') and len(p) >= 3 and p[1] in specs:
            specs[p[1]]['text'].append(p[2])
            specs[p[1]]['lines'].append(p[2].strip())
    return specs


def load_categories(path):
    """version -> category from the project's specs/spec-categories.md (v139 table); {} when absent or unreadable."""
    if not path or not os.path.isfile(path):
        return {}
    cat = {}
    try:
        for ln in open(path, encoding='utf-8'):
            cells = [c.strip() for c in ln.strip().strip('|').split('|')]
            if len(cells) >= 5 and cells[0] and not set(cells[0]) <= set('-: ') and cells[0] != 'Category':
                for v in re.findall(r'\bv\d+(?:\.\d+)?', cells[2]):
                    cat[v] = cells[0]
    except OSError as e:
        log('categories', 'unreadable', error=e)
        return {}
    return cat


def build(specs):
    docs = {v: tokens(' '.join(s['text'])) for v, s in specs.items()}
    df = collections.Counter(t for d in docs.values() for t in set(d))
    n = len(docs)
    idf = {t: math.log((n + 1) / (c + 1)) + 1 for t, c in df.items()}
    cutoff = max(2, n * 0.5)          # terms in most specs carry no signal; tiny projects keep terms shared by two
    vecs = {}
    for v, d in docs.items():
        w = {t: (1 + math.log(c)) * idf[t] for t, c in collections.Counter(d).items() if df[t] <= cutoff}
        norm = math.sqrt(sum(x * x for x in w.values())) or 1.0
        vecs[v] = {t: x / norm for t, x in w.items()}
    return vecs, idf, cutoff, df


def cos(a, b):
    if len(a) > len(b):
        a, b = b, a
    return sum(x * b.get(t, 0.0) for t, x in a.items())


def shared(a, b, k=6):
    return [t for t, _ in sorted(((t, a[t] * b[t]) for t in a if t in b), key=lambda kv: (-kv[1], kv[0]))[:k]]


def vkey(v):
    m = re.fullmatch(r'v(\d+)(?:\.(\d+))?', v)
    return (int(m.group(1)), int(m.group(2) or 0)) if m else (0, 0)


def band(score):
    return 'extend' if score >= EXTEND else 'related' if score >= RELATED else 'weak'


def query(specs, vecs, idf, cutoff, df, text, n, criteria, cats):
    q = collections.Counter(tokens(text))
    qv = {t: (1 + math.log(c)) * idf[t] for t, c in q.items() if t in idf and df[t] <= cutoff}
    norm = math.sqrt(sum(x * x for x in qv.values()))
    if not qv or not norm:
        log('query', 'empty', terms=0)
        return
    qv = {t: x / norm for t, x in qv.items()}
    rows = sorted(((cos(qv, v), k) for k, v in vecs.items()), key=lambda r: (-r[0], vkey(r[1])))[:n]
    for s, k in rows:
        print('%.3f\t%s\t%s\t%s\t%s\t%s' % (s, band(s), k, specs[k]['where'], cats.get(k, '?'), specs[k]['title']))
        if criteria:
            for ln in specs[k]['lines'][:CRITERIA_LINES]:
                print('  ' + ln[:300])
    log('query', 'ok', specs=len(specs), shown=len(rows), top=('%.3f' % rows[0][0]) if rows else '-')


def report(specs, vecs, cats, threshold, top):
    keys = sorted(specs, key=vkey)
    pairs = sorted(((cos(vecs[x], vecs[y]), x, y) for i, x in enumerate(keys) for y in keys[i + 1:]), key=lambda p: (-p[0], vkey(p[1]), vkey(p[2])))
    hot = [p for p in pairs if p[0] >= threshold]
    parent = {k: k for k in keys}

    def find(k):
        while parent[k] != k:
            parent[k] = parent[parent[k]]
            k = parent[k]
        return k
    for _, x, y in hot:
        parent[find(x)] = find(y)
    groups = collections.defaultdict(list)
    for k in keys:
        groups[find(k)].append(k)
    clusters = sorted((g for g in groups.values() if len(g) > 1), key=lambda g: (-len(g), vkey(g[0])))
    out = ['# Spec overlap report\n',
           'Specs analysed: %d (%d completed). Document = title + user stories + acceptance criteria. TF-IDF cosine, threshold %.2f.\n' % (
               len(specs), sum(1 for s in specs.values() if s['where'] == 'completed'), threshold)]
    for lo in (0.50, 0.40, 0.30, 0.20, 0.15):
        out.append('- pairs at or above %.2f: %d' % (lo, sum(1 for p in pairs if p[0] >= lo)))
    out.append('- specs in at least one pair at or above %.2f: %d of %d' % (threshold, len({k for _, x, y in hot for k in (x, y)}), len(specs)))
    out.append('- clusters (connected specs): %d\n' % len(clusters))
    out.append('## Top %d pairs\n' % top)
    out.append('| Score | Pair | Titles | Shared terms | Same category |')
    out.append('| ----- | ---- | ------ | ------------ | ------------- |')
    for s, x, y in pairs[:top]:
        same = 'yes' if cats.get(x) and cats.get(x) == cats.get(y) else ('no' if cats else '?')
        out.append('| %.2f | %s / %s | %s / %s | %s | %s |' % (s, x, y, specs[x]['title'][:38], specs[y]['title'][:38], ', '.join(shared(vecs[x], vecs[y])), same))
    out.append('\n## Clusters at or above %.2f\n' % threshold)
    for g in clusters:
        g = sorted(g, key=vkey)
        out.append('- **%d specs**: %s' % (len(g), ', '.join('%s %s' % (k, specs[k]['title'][:40]) for k in g)))
    if not clusters:
        out.append('- none')
    if cats:
        out.append('\n## Overlap by category (pairs at or above %.2f)\n' % threshold)
        by = collections.Counter(cats.get(x) for _, x, y in hot if cats.get(x) and cats.get(x) == cats.get(y))
        for c, n in sorted(by.items(), key=lambda kv: (-kv[1], kv[0])):
            out.append('- %s: %d' % (c, n))
        out.append('- across categories: %d' % sum(1 for _, x, y in hot if cats.get(x) != cats.get(y)))
    return '\n'.join(out) + '\n'


def main(argv):
    ap = argparse.ArgumentParser(description=__doc__.split('\n')[0])
    ap.add_argument('--query')
    ap.add_argument('--report', action='store_true')
    ap.add_argument('--neighbors', type=int, default=5)
    ap.add_argument('--criteria', action='store_true', help='with --query: also print each neighbor\'s user stories and criteria')
    ap.add_argument('--threshold', type=float, default=0.30, help='pair score for the report (spec against spec)')
    ap.add_argument('--top', type=int, default=25)
    ap.add_argument('--specs-dir', default='specs', help='the project specs directory (default ./specs); the project root is its parent')
    ap.add_argument('--categories-file', help='default: <specs-dir>/spec-categories.md when present')
    ap.add_argument('--out')
    a = ap.parse_args(argv)
    if a.query is None and not a.report:
        ap.error('give --query TEXT or --report')
    if a.query == '-':                      # request text on stdin: never put user text in a shell argument
        a.query = sys.stdin.read()
    specs_dir = os.path.abspath(a.specs_dir)
    if os.path.basename(specs_dir) != 'specs':
        log('specs-dir', 'unusual-name', dir=specs_dir, note='specs-parse.sh reads <root>/specs; use a directory named specs')
    root = os.path.dirname(specs_dir)
    try:
        specs = load_specs(root)
    except RuntimeError as e:
        log('index', 'fail', error=e)
        print('ERROR: %s' % e, file=sys.stderr)
        return 2
    cats = load_categories(a.categories_file or os.path.join(specs_dir, 'spec-categories.md'))
    log('load', 'ok', specs=len(specs), categories=len(cats))
    if not specs:
        if a.report:
            print('# Spec overlap report\n\nNo specs found under %s.' % specs_dir)
        return 0
    vecs, idf, cutoff, df = build(specs)
    if a.query is not None:
        query(specs, vecs, idf, cutoff, df, a.query, a.neighbors, a.criteria, cats)
        return 0
    text = report(specs, vecs, cats, a.threshold, a.top)
    if a.out:
        try:
            os.makedirs(os.path.dirname(os.path.abspath(a.out)), exist_ok=True)
            with open(a.out, 'w', encoding='utf-8') as f:
                f.write(text)
        except OSError as e:
            log('write', 'fail', error=e, out=a.out)
            print('ERROR: cannot write %s: %s' % (a.out, e), file=sys.stderr)
            return 2
        log('write', 'ok', out=a.out)
    print(text)
    return 0


if __name__ == '__main__':
    sys.exit(main(sys.argv[1:]))
