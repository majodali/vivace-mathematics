"""Marks everything that was handed in. Needs Z3, and the tool built.

    python mark-all.py ../../_build/default/bin/main.exe
"""
import glob, os, re, shutil, subprocess, sys, tempfile
from mark import QUESTIONS, mark

here = os.path.dirname(os.path.abspath(__file__))
for f in sorted(glob.glob(here + "/free/*.txt")):
    parts = re.split(r"(?m)^(\d): ", open(f).read())[1:]
    print("free", os.path.basename(f)[:-4], [mark(int(n), t)[0] for n, t in zip(parts[::2], parts[1::2])])
for d in sorted(glob.glob(here + "/operations/*")):
    row = []
    for n in QUESTIONS:
        with tempfile.TemporaryDirectory() as tmp:
            work = shutil.copy(f"{d}/{n}.math", tmp)
            asked = re.search(r"^find: every real x where (.*)$", open(work).read(), re.M)[1]
            out = subprocess.run([os.path.abspath(sys.argv[1]), "show", work], capture_output=True, text=True).stdout
        m = re.search(r"^answer:\n(.*?)^right.*: proved$", out, re.S | re.M)
        row.append("no" if asked != QUESTIONS[n] or not m else mark(n, m[1])[0] + ", proved")
    print("operations", os.path.basename(d), row)
