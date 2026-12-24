# Choices made for M in Refractorio 0.2

M asked for 0.2 to be built without questions, and for every choice to be listed here so that the two of us can go over them one by one. Each entry says what was picked, what else was possible, and why. "Open to M" marks the ones most likely to be a matter of taste.

Entries keep their number for good. If M changes one, the entry stays and says what replaced it.

## P. How the work is done

| No. | Picked | Alternatives | Why |
| --- | --- | --- | --- |
| P1 | The commit author is `isnotnullable (Claude Opus 5.6)` with M's GitHub no-reply address | The model in the message only; another email | M asked for the name format. The no-reply address keeps private details out of a public repository |
| P2 | Time stamps are UTC, written like `2026-12-24T01:48:42.123Z`, on their own `Committed:` line in the commit message and in the changelog entry | Local time; the stamp in the title | Git itself stores whole seconds only. UTC matches the changelog dates, and a separate line keeps titles readable |
| P3 | Commits Claude made before the rule keep their original time to the second, plus a `Rewritten:` line with milliseconds | Invent milliseconds; use only the new time | The original milliseconds were never recorded |
| P4 | The merge commit of the first pull request was rewritten too, under the same author | Leave it as it was | Claude made that merge, and its parents changed |
| P5 | M's own first commit was not touched. Its changelog entry shows its time to the second | Rewrite it as well | M asked for Claude's commits only |
| P6 | The merged branch of the first pull request was moved to the rewritten commit, and a backup of the old history is in the project files, not in the repository | Delete the branch; keep no backup | Nothing is lost, and the old author name is off every branch. GitHub still shows the old commits on the closed pull request, which only its support team can remove |
| P7 | Commits keep the `Co-Authored-By` and session lines at the end | Leave them out | M did not ask to drop them. **Open to M** |
| P8 | `tools/commit.py` writes the stamp, so message and changelog always match | Write both by hand | Fewer mistakes |
| P9 | Pull requests are merged by making the merge commit here and pushing it, not with GitHub's button | GitHub's merge button | The button would write its own author name without the model |

## C. Choices from the GitHub setup and 0.1.1 that M has not confirmed

| No. | Picked | Alternatives | Why |
| --- | --- | --- | --- |
| C1 | The mod is in a `refractorio` folder and the tests are in `tests`, with the README and changelog at the top | Mod files at the top level | The folder can be copied straight into the game's mods folder |
| C2 | Each commit's changelog entry is written in that same commit, newest first, under the commit's title. Merge commits get no entry | One entry per version | M asked for details per commit. A merge changes nothing itself |
| C3 | Changelog dates use UTC, so M's first commit from the evening of December 23 is listed as December 24 | M's local date | Every date then follows one clock |
| C4 | The 0.1.1 entry describes the whole mod, and links to the in-game changelog for what changed since 0.1.0 | Rebuild the history of 0.1.0 | 0.1.0 was never in the repository |
| C5 | The short in-game changelog stays | Only the detailed one | Factorio shows that one to players |
| C6 | Pull requests are merged without combining their commits | Squash | Every commit stays as the changelog lists it |
| C7 | The rules for changelog, tests and releases are in `CLAUDE.md` | A contributing guide | Later Claude sessions read that file by themselves |
| C8 | The test scripts were uploaded as they were, with some folder paths that fit one machine. The README lists those | Clean them up first | It kept the upload identical to the 0.1.1 build |
| C9 | Deep Systems 0.1.0, the design documents, the icon script and the zip are not in the repository | Include them | They are not needed to build the mod |
| C10 | Commits showed Claude as the author | M as the author | Replaced by P1 |
| C11 | Advanced circuits take 1 lead, and the four basic modules take 1 silver | Other steady uses for lead and silver | M agreed to one steady use each, but not to which |
| C12 | Medium and big poles are medium voltage. High voltage has a new aluminium tower, plus the substation | Big poles stay high voltage | Early outposts can still be reached with copper and steel |
| C13 | Rocket silo, foundry, electrolyser, electromagnetic plant and cryogenic plant run on medium voltage | High voltage, as first planned | High voltage needs aluminium, so a landing on another planet could have been stuck |
| C14 | Leaching 100 stone with 50 acid gives 2 alumina, 1 lead concentrate, 0.1 silver and 0.05 gallium, on any planet | Small deposits on other planets; asteroids | M agreed to "small amounts elsewhere". Stone exists or can be made on every core planet but Aquilo |
| C15 | Copper refining gives 8 of 10 plates back and 0.1 gold, and opens with the science pack of any first other planet | Other amounts; a fixed planet | M agreed to the step and to unlocking it after the first other planet |
| C16 | Only the deep drill reaches deep deposits. The big drill of Vulcanus does not | Allow both | The big drill halves the ore used, which would make deep deposits last twice as long |
| C17 | A deep deposit holds about 8 million ore on average, and none lies within 400 tiles of the start | Smaller or closer | M set 2 to 3 per radar, but not the size |
| C18 | A second radiator recipe without aluminium, and recipes without lead, gold or aluminium for the parts a rocket needs | No such recipes | M agreed for the radiator. The others prevent being stranded |
| C19 | Freezing or overheating machines run one period in four | A speed penalty | Speed modules could cancel a penalty |
| C20 | An overloaded network does not burn again until its load has dropped, or after ten minutes | Burn again at once | M agreed to the 15% cap. The ten minutes were a detail |
| C21 | Iron and copper ore stay in the game as "iron concentrate" and "copper concentrate", and uranium, tungsten and holmium ore are called uraninite, scheelite and xenotime | New items | Vanilla recipes and other mods keep working |
| C22 | Added to a running Space Age save, voltage tiers and platform temperature start switched off | On, with a warning | The factory was not laid out for them |
| C23 | Hematite and bauxite appear in dry regions, and galena on high ground | Everywhere | It follows real geology in broad strokes |
