# Working on Refractorio

## Changelog

- Every commit gets its own entry in `CHANGELOG.md`, written in that same commit. Merge commits do not.
- Put the newest entry first. The heading is `## YYYY-MM-DD: ` followed by the commit's exact title.
- Give the mod version, then list every change in detail: what a player sees, the numbers before and after, changed recipes and technologies, save compatibility, tests and files.
- Changes to the mod also go into `refractorio/changelog.txt`, in the format Factorio requires, in shorter words for players.

## Changes and releases

- Work on a branch and open a pull request. Merge with a merge commit, not a squash or rebase, so that each commit stays as the changelog lists it.
- Add tests for each new or changed feature, and run the full set in the game engine before a build goes out. Save the results in `tests/last-run-*.txt`.
- Keep the version in `refractorio/info.json`, `README.md` and both changelogs the same.
- Prototype names keep the `ds-` prefix so that old saves load.
