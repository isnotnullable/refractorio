#!/usr/bin/env python3
"""Commit everything staged, with one time stamp in the message and in CHANGELOG.md.

usage: commit.py "Exact title" entry.md [model]
       commit.py --merge "Exact title" [model]   finishes a merge that is staged; merges get no changelog entry

entry.md holds the changelog entry without its heading. The commit message carries only the title, the stamp and
the trailers, which come from the TRAILERS environment variable.
"""
import datetime, os, re, subprocess, sys

merge = sys.argv[1] == "--merge"
title = sys.argv[2] if merge else sys.argv[1]
model = sys.argv[3] if len(sys.argv) > 3 else "Claude Opus 5.6"
top = subprocess.run(["git", "rev-parse", "--show-toplevel"], capture_output=True, text=True, check=True).stdout.strip()
now = datetime.datetime.now(datetime.timezone.utc)
stamp = now.strftime("%Y-%m-%dT%H:%M:%S.") + f"{now.microsecond // 1000:03d}Z"
if not merge:
    entry = open(sys.argv[2]).read().strip()
    path = os.path.join(top, "CHANGELOG.md")
    text = open(path).read()
    first = re.search(r"^## ", text, re.M).start()
    open(path, "w").write(text[:first] + f"## {stamp[:10]}: {title}\n\nCommitted: {stamp}\n\n{entry}\n\n" + text[first:])
    subprocess.run(["git", "add", path], check=True)
name, mail = f"isnotnullable ({model})", "368814922+isnotnullable@users.noreply.github.com"
env = dict(os.environ, GIT_AUTHOR_NAME=name, GIT_AUTHOR_EMAIL=mail, GIT_COMMITTER_NAME=name, GIT_COMMITTER_EMAIL=mail)
message = f"{title}\n\nCommitted: {stamp}\n" + ("\n" + os.environ["TRAILERS"] + "\n" if os.environ.get("TRAILERS") else "")
subprocess.run(["git", "commit", "-q", "-F", "-"], input=message, text=True, env=env, check=True)
print(stamp)
