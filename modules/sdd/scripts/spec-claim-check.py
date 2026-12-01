#!/usr/bin/env python3
"""Find present-tense code-state claims in a drafted spec's Why/Context and check
what the named files and symbols actually contain (spec v117).

Read-only. Run from the project root. The draft comes on stdin (or --file).

Output, one line per claim, tab separated:
    status  file  symbol  line  claim

status:
    found               file and symbol exist; read the lines around `line` and
                        confirm or contradict the claim (AC-1, AC-2)
    symbol-not-in-file  the named file exists but does not contain the named
                        symbol; the claim is contradicted, rewrite it from the
                        file (AC-2)
    file-missing        a named file does not exist, or is outside the project;
                        flag as unverified (AC-3)
    symbol-missing      no file was named and the symbol appears nowhere in the
                        project; flag as unverified (AC-3)
    broad               the claim spans the whole system or an absence ("never
                        retries", "the whole pipeline"); not checkable with a
                        bounded read; flag as unverified (AC-4)

No claims means no output and exit 0 (AC-6). A progress line goes to stderr.
Paths outside the project root are never read (spec v117 Authorization).
"""
import argparse
import os
import re
import sys

PATTERNS = [
    r"\bcurrently\b",
    r"\bis hard-?coded\b",
    r"\bare hard-?coded\b",
    r"\bhard-?coded in\b",
    r"\b(doesn't|does not|don't|do not) support\b",
    r"\balways returns?\b",
    r"\bnever (retries|retry|returns?|logs?|validates?|checks?)\b",
    r"\bsources? from\b",
    r"\bworks by\b",
]
BROAD = re.compile(
    r"\b(whole|entire|every|everywhere|anywhere|throughout|all of|across the|never retries|never retry)\b",
    re.I,
)
CLAIM = re.compile("|".join(PATTERNS), re.I)
TICKED = re.compile(r"`([^`\n]+)`")
FILE_EXT = re.compile(r"\.(py|sh|md|js|ts|tsx|jsx|json|ya?ml|toml|go|rs|rb|java|c|h|cpp|sql|txt|cfg|ini)(:\d+)?$")
SKIP_DIRS = {".git", "node_modules", ".venv", "__pycache__", "tmp", "dist", "build"}
MAX_FILE = 2_000_000
MAX_FILES = 5000


def why_section(text):
    m = re.search(r"^##\s+Why\b.*?$", text, re.M)
    if not m:
        return text
    rest = text[m.end():]
    end = re.search(r"^##\s+(?!#)", rest, re.M)
    return rest[: end.start()] if end else rest


def split_claims(section):
    for line in section.splitlines():
        line = line.strip()
        if not line or line.startswith(">") or line.startswith("#"):
            continue
        for sentence in re.split(r"(?<=[.!?])\s+", line.lstrip("-*0123456789. ")):
            if CLAIM.search(sentence):
                yield sentence.strip()


def classify_refs(sentence):
    files, symbols = [], []
    for tok in TICKED.findall(sentence):
        tok = tok.strip()
        bare = re.sub(r"\(\)$", "", tok)
        if "/" in bare or FILE_EXT.search(bare):
            files.append(re.sub(r":\d+$", "", bare))
        elif re.fullmatch(r"[A-Za-z_][A-Za-z0-9_.]*", bare) and len(bare) > 2:
            symbols.append(bare)
    return files, symbols


def inside(root, path):
    real = os.path.realpath(os.path.join(root, path))
    return real if real == root or real.startswith(root + os.sep) else None


def first_line_with(path, symbol):
    try:
        if os.path.getsize(path) > MAX_FILE:
            return None
        with open(path, encoding="utf-8", errors="replace") as fh:
            for n, line in enumerate(fh, 1):
                if symbol in line:
                    return n
    except OSError:
        return None
    return None


def symbol_in_project(root, symbol):
    seen = 0
    for dirpath, dirs, names in os.walk(root):
        dirs[:] = [d for d in dirs if d not in SKIP_DIRS]
        for name in names:
            seen += 1
            if seen > MAX_FILES:
                return None
            n = first_line_with(os.path.join(dirpath, name), symbol)
            if n:
                return os.path.relpath(os.path.join(dirpath, name), root), n
    return None


def check(root, sentence):
    files, symbols = classify_refs(sentence)
    if not files and not symbols:
        return None  # names nothing checkable: not a code-state claim
    if BROAD.search(sentence):
        return ("broad", files[0] if files else "-", symbols[0] if symbols else "-", "-")
    if files:
        f = files[0]
        real = inside(root, f)
        if real is None or not os.path.isfile(real):
            return ("file-missing", f, symbols[0] if symbols else "-", "-")
        if not symbols:
            return ("found", f, "-", "1")
        for s in symbols:
            n = first_line_with(real, s)
            if n:
                return ("found", f, s, str(n))
        return ("symbol-not-in-file", f, symbols[0], "-")
    for s in symbols:
        hit = symbol_in_project(root, s)
        if hit:
            return ("found", hit[0], s, str(hit[1]))
    return ("symbol-missing", "-", symbols[0], "-")


def main():
    ap = argparse.ArgumentParser(description=__doc__, formatter_class=argparse.RawDescriptionHelpFormatter)
    ap.add_argument("--file", help="read the draft from this file instead of stdin")
    ap.add_argument("--root", default=os.getcwd(), help="project root (default: cwd)")
    args = ap.parse_args()

    root = os.path.realpath(args.root)
    text = open(args.file, encoding="utf-8").read() if args.file else sys.stdin.read()
    run = os.environ.get("SPEC_LOOP_RUN_ID", "-")

    count = 0
    for sentence in split_claims(why_section(text)):
        res = check(root, sentence)
        if res is None:
            continue
        count += 1
        print("\t".join(res + (sentence,)))
    print(f"spec-claim-check run={run} step=scan outcome=ok claims={count}", file=sys.stderr)
    return 0


if __name__ == "__main__":
    sys.exit(main())
