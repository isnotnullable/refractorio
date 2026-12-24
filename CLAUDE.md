# Working on Refractorio

## Changelog

- Every commit gets its own entry in `CHANGELOG.md`, written in that same commit. Merge commits do not.
- Put the newest entry first. The heading is `## YYYY-MM-DD: ` followed by the commit's exact title.
- Under the heading, give the commit's time stamp: `Committed: 2026-12-24T01:48:42.123Z`, in UTC with milliseconds, taken from the clock when the commit is made. The commit message carries the same line. `tools/commit.py` writes both.
- Give the mod version, then list every change in detail: what a player sees, the numbers before and after, changed recipes and technologies, save compatibility, tests and files.
- Changes to the mod also go into `refractorio/changelog.txt`, in the format Factorio requires, in shorter words for players.

## Commits

- The author and committer are `isnotnullable (model version)`, with the model that did the work, such as `isnotnullable (Claude Opus 5.6)`. The email is `368814922+isnotnullable@users.noreply.github.com`.
- The owner is only ever called M, or `isnotnullable` where GitHub needs a login. No other name and no private email goes into files, commits or pull requests.
- The message ends with the time stamp. No `Co-Authored-By` line, no session link and no other lines after it.
- Merge commits follow the same rules for author and time stamp.

## Decisions

- `docs/decisions-0.2.md` lists every choice made for M while building 0.2: what was picked, the alternatives and why. Write a choice down when it is made, including numbers, names, recipes, art, limits and anything left out.
- Before a version is called ready, compare the finished build with the log. Anything missing is added.

## Changes and releases

- Work on a branch and open a pull request. Merge with a merge commit, not a squash or rebase, so that each commit stays as the changelog lists it.
- Add tests for each new or changed feature, and run the full set in the game engine before a build goes out. Save the results in `tests/last-run-*.txt`.
- Keep the version in `refractorio/info.json`, `README.md` and both changelogs the same.
- Prototype names keep the `ds-` prefix so that old saves load.
