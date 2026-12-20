#!/usr/bin/env python3
"""Keeps the test counts in README.md in step with the tests.

Counts every folder with a tests/*.tftest.hcl file and every run block in them.

  scripts/readme-counts.py          # fails if README.md is out of date
  scripts/readme-counts.py --write  # updates README.md
"""
import re
import sys
from pathlib import Path

ROOT = Path(__file__).resolve().parent.parent
README = ROOT / "README.md"
TREES = ("modules", "blueprints", "platform", "tenants")


def counts():
    files = [f for t in TREES for f in (ROOT / t).rglob("tests/*.tftest.hcl") if ".terraform" not in f.parts]
    folders = {f.parent.parent for f in files}
    runs = sum(len(re.findall(r'^run "', f.read_text(), re.M)) for f in files)
    return len(folders), runs


def render(text, folders, runs):
    text = re.sub(r"offline%20tests-\d+%20folders%2C%20\d+%20runs", f"offline%20tests-{folders}%20folders%2C%20{runs}%20runs", text)
    return re.sub(r"\b\d+ folders, \d+ runs\b", f"{folders} folders, {runs} runs", text)


def main():
    folders, runs = counts()
    old = README.read_text()
    new = render(old, folders, runs)
    if "--write" in sys.argv:
        README.write_text(new)
        print(f"README.md: {folders} folders, {runs} runs")
        return
    if new != old:
        print(f"README.md test counts are out of date ({folders} folders, {runs} runs); run scripts/readme-counts.py --write")
        sys.exit(1)
    print(f"README.md test counts match ({folders} folders, {runs} runs)")


if __name__ == "__main__":
    main()
