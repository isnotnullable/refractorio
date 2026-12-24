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
| P9 | Pull requests are merged by making the merge commit here and pushing it, not with GitHub's button | GitHub's merge button | The button would write its own author name without the model. Pull request 2, from the setup thread, was merged with GitHub's function, so its merge commit has the plain author `isnotnullable` |
| P10 | The design got two reviewers, both on Opus 5.6: one for gameplay, one for the engine with permission to run experiments | Fable and Opus, as for 0.1 | M named those two models for the 0.1 reviews only. Two different jobs find more than two equal ones |
| P11 | Review findings are settled here without M | Wait for M | M asked not to be prompted |
| P12 | `tools/commit.py --merge` stamps merge commits | Stamp them by hand | Fewer mistakes |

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
| C24 | The history before the repository is in `CHANGELOG.md` itself, below the commits | A separate file | One place to look |
| C25 | That history is grouped by topic, newest first, with real UTC times to the second and no invented milliseconds | One entry per message | Easier to read, and honest about precision |
| C26 | It has a table of 26 ideas with first version, replacement, reason and state, and one line for each of 65 subagent findings | Full reports | M asked for iterations of ideas and subagent work, and full reports would bury them |
| C27 | Conversations are summarised and not quoted, and the project's private documents are not linked | Quote and link | The repository is public |
| C28 | Two old findings that nobody answered are marked so: script cost on large bases, and little-used content such as promethium-147 | Leave them out | They are still open. For 0.2 see T1 and E12 |
| C29 | Later design ideas are included as planned or open, and subagents are named by role and model | Only finished work | It shows where 0.2 came from |

## S. Scope

| No. | Picked | Alternatives | Why |
| --- | --- | --- | --- |
| S1 | 0.2 has all 97 usable elements, equipment tiers, the table screen and accelerator, voltage tiers 4 to 6 and niobium, relay, beams, cells, the landable shattered planet, the gate and four dimensions | Leave the gate and dimensions for 0.3, as the version table in the power design suggested | M wanted every usable element in the first 0.2 build, and four of them are at home only in dimensions. Without the gate those would be out of reach. **Open to M** |
| S2 | The Dyson sphere is left out | Build it after the third or fourth dimension | M placed it "very late with all the dimensions". The question of when it starts was never answered |
| S3 | No dimensions beyond the fourth | Endless ones | Their price needs the Dyson sphere |
| S4 | The corruption gamble with the three heaviest elements is left out | Build a first version | M asked to keep it for refinement, and its odds are unsettled |
| S5 | Overclocking is left out | Twice the speed for four times the power, always or as a map setting | It was suggested twice and M never answered. It changes the balance of every machine. **Open to M** |
| S6 | Outposts placed by spidertrons, the Milky Way map, and freezing belts and pipes in space are left out | Any of them | None was agreed for 0.2 |
| S7 | No dimension science pack. Technologies past the gate use the existing packs and the relict pack | A pack per dimension | The goal M gave for that stage is automating the supply line, not more science |
| S8 | No visible beams or sphere, and no new building models | Commission art | Buildings are tinted copies of vanilla ones, as in 0.1 |

## R. How the findings of the two reviews were settled

G is the gameplay review, F the engine review. "Taken" means the proposed fix was used.

| No. | Finding | Settled as |
| --- | --- | --- |
| R1 | G1, F: a productivity modifier creates matter from recipes that return their input | Taken. Refining, charging, catalysts and splits are exempt, and the modifier is +15% |
| R2 | G2: 150 of a very scarce byproduct is impossible | Taken. The 100, 150 and 200 apply to full-chain elements. Byproducts cost 10, 5 or 2 for large equipment. Yields of every source are now stated |
| R3 | G3: relict science could need a round trip per step | Taken. No agricultural pack in those technologies, shield and first smelting come with the discovery, and debris waits an hour after the first landing |
| R4 | G4: three dimension elements have one use | Taken. Zirconium lines the bank, thorium's reactor makes four times the heat, plutonium makes an igniter |
| R5 | G5: beams to the shattered planet are too weak | Taken, and the nearer links were raised with it: K is 16, 12 and 8 GW. Caesium and niobium do not stack |
| R6 | G6: cells are worse than shipping rocket fuel | Taken. 1, 5 and 25 GJ |
| R7 | G7: stored cells bypass the leak | Taken. Generators give 2, 5 and 20 MW |
| R8 | G8: the third dimension does not strictly need niobium | Taken. The claim is dropped, any number of feeders is allowed, and the gate window recommends niobium and shows how many feeders are needed |
| R9 | G9, F5: a device rated at the line's limit burns the line | Taken. Transmitters and feeders draw 90% of the limit, and the overload check allows 1% |
| R10 | G10: voltage stops mattering at 5 GW | Taken in part. Superconducting and niobium lines have towers only, which supply just what touches them. A zero supply area would leave nothing connected |
| R11 | G11: titanium is locked behind Gleba | Taken. Calcium reduces it at half the yield, on Vulcanus science |
| R12 | G12, F: the shattered planet cannot run a base | Taken, with sulfur and a little copper from nickel-iron added, so that rocket parts can be made there in the end |
| R13 | G13: cargo can strip the bank | Taken. 20 MJ per kilogram, never below one return charge |
| R14 | G14: modifiers cancel out | Taken. No opposed pairs, one table for the 21 elements, 10% for doubling and 20% for tripling |
| R15 | G15: "large" equipment includes things built by the dozen | Taken. Three classes: 100, 20 and 5 to 10 |
| R16 | G16: the relay has no reason to exist | Taken. 200 MW, 5% per hop, and a receiver that needs no line from home |
| R17 | G17: eight gaps | Taken. Ores for the four dimension elements, uses for every full chain, deep uranium, antimony as a cheaper variant, no promethium trace, less residue from splits, calmer orbit, respawn at the return gate |
| R18 | F: old saves never get new ores | Taken. The new version adds them to planets that already exist, for land not yet explored. No patch is placed on explored land |
| R19 | F: scrap recycling stops with 14 results | Taken. The recycler gets 14 slots |
| R20 | F: a platform parked at the shattered planet is destroyed in 75 seconds | Taken. The orbit has far fewer asteroids. The route is unchanged |
| R21 | F: rockets can leave a dimension | Taken. A new surface property keeps silos and landing pads out |
| R22 | F: quality and efficiency make cells create energy | Taken. Chargers take no modules, effects or quality bonus |
| R23 | F: furnaces take one ingredient | Taken. Chromium is made in a foundry, phosphorus in a chemical plant |
| R24 | F: the flight is too long for a colony that imports parts | Declined for the distance, which M calls a vanilla mechanic. The planet can make its own parts instead, see R12 |
| R25 | F: the fourth gate needs 135 GW | Kept, because M set four times per dimension. Zirconium lining brings the hold from 128 to 90 GW |
| R26 | F: the relay at the edge of the solar system is under heavy asteroids | Taken. That orbit gets fewer, and the routes are unchanged |
| R27 | F: machines remember only one reason for being stopped | Taken. They keep a set of reasons |
| R28 | F: dimensions have no deep deposits | Accepted as it is, and said in the game |
| R29 | F: multiplayer and save safety | Taken as building rules. No multiplayer test is possible here |
| R30 | F: tests at the edge of the solar system end the game | Taken in the tests |

## T. Technical limits

| No. | Limit | What was done |
| --- | --- | --- |
| T1 | Scripts cost time on large bases | Work is spread over ticks, as in 0.1. No large base was measured |
| T2 | No test with a real player, screen or multiplayer client is possible here | Windows and crossings are tested through scripts only |
