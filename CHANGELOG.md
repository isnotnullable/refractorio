# Changelog

This file reaches back to the first day of the project, December 22, 2026. It has two parts:

- **Commits:** every commit in this repository, newest first, with the details of what it changed. Each heading is the commit's exact title. Merge commits are left out, because they only join commits that are already listed.
- **[Before the repository](#before-the-repository-2026-12-22-to-2026-12-24):** how the ideas changed, the reviews by subagents, and the builds from Deep Systems 0.1.0 on.

The shorter list of changes for players, which the game shows, is in [refractorio/changelog.txt](refractorio/changelog.txt).

## 2026-12-26: Play 0.2.11 on more maps and planets

Committed: 2026-12-26T02:09:57.590Z

Mod version: 0.2.11, unchanged. Nothing in the mod changes.

Passes 2 and 3 of the automated playthroughs, both on 0.2.11. Nothing new had to be fixed, so pass 3 ran on the same build with other maps and factory sizes.

New in `tests/playthrough/`:

- `bases.py` plans a base for the science pack of Vulcanus, Fulgora, Gleba and Aquilo and runs it in the game engine.
- `play.py biters=true` counts the biters that reach the factory. The maps that are looked at are larger (832 tiles instead of 512).
- `economy.py ... stranded` lists what can be made on each planet without supplies. It now also knows recycling and decay.
- `tree.py` reads the voltage of all machines. Before, it missed those of the chemistry, such as the air separator.
- The scripted player changes to another ore when the first runs out. It kept to the empty one before.

Results, all in `tests/last-run-playthrough.txt`:

- All five ores that were missing on some of 16 maps are now there within 700 tiles, the farthest first patch at 548.
- Rocket silo technology after 3 h 29 min to 4 h 21 min in six runs, against 2 h 25 min and 2 h 28 min in plain Space Age.
- About three times as many biters attack as in plain Space Age at the same time, and about ten times as many until the rocket silo technology: 4,254 and 8,335 against 403 and 744. Nearly all are small. Pollution until then is a little more than double.
- The bases on all four planets make 33 packs a minute for 40 minutes, with 30 planned.
- Without supplies a player can make the same 21 basic things on each planet as in plain Space Age.
- Ships to Vulcanus, Fulgora and Gleba work. One with gun turrets only is lost on the way to Aquilo, with and without the mod.

Not covered: belts and inserters, how things look and feel, multiplayer, and in the game engine everything after Aquilo.

Subagent work: none.

Save compatibility: not affected.

Files: `tests/playthrough/`, `tests/last-run-playthrough.txt`.

## 2026-12-26: Fix ore placement and three technologies

Committed: 2026-12-26T01:43:39.091Z

Mod version: 0.2.11, up from 0.2.10.

Fixes for what the first automated playthrough of 0.2.10 found. The choices are J21 to J26 in `docs/decisions-0.2.md`.

What a player sees:

- **No map is without an ore any more.** Patches of hematite, bauxite and brine (dry ground) and galena and cassiterite (high ground) now look for their ground first. Before, everything on other ground was cut away. On 16 maps:

| Ore | Maps without it within 700 tiles | Middle distance of the first patch | Farthest | Ore within 700 tiles, average |
| --- | --- | --- | --- | --- |
| Hematite | 0, before 0 | 370, before 370 | 471, before 469 | 3.1 million, before 3.0 |
| Galena | 0, before 2 | 254, before 388 | 488, before none | 2.2 million, before 1.8 |
| Bauxite | 0, before 0 | 410, before 409 | 555, before 610 | 4.9 million, before 4.9 |
| Cassiterite | 0, before 4 | 348, before 397 | 484, before none | 2.6 million, before 1.5 |
| Brine | 0, before 2 | 291, before 338 | 436, before 799 | 7.3 million, before 5.7 |

- Ore per area, to make up for the whole patches: hematite 4 to 3.2, galena 3 to 1.8, bauxite 5 to 4.2, cassiterite 3 to 1.5, brine 8.2 to 6.5 with 2.5 instead of 1.8 fields per square km. Magnetite, chalcopyrite and the vanilla ores stay where they were.

Changed technologies, all at the same price:

- Concrete also needs ore washing. Its recipe needs iron ore, which comes from the washer, so it could not be made before.
- Prospecting also needs the electric mining drill, for the deep drill.
- Isotopes also need processing units, for the irradiation chamber.

Ideas dropped: ignoring the ground beyond 450 tiles, which left one map without bauxite and one without galena, and moving piercing rounds from brass to tin and zinc.

Subagent work: none. The findings came from the thread that runs the automated playthroughs.

Tests, all saved in `tests/last-run-*.txt`:

- `ores`: ten new checks that each of the five ores keeps to its ground and lies within 700 tiles. `calc.py`: three new checks for the changed technologies.
- The full set in the game engine passed. 712 checks in 24 suites, 4 in the two-hour copper test, 23 with everything beyond the gate turned on, 18 on recipes, technologies, names and pictures, and 64 on old saves, 821 in all and no failures.

Save compatibility: ore on explored land stays. New land follows the new rule, so a patch at the border can end there. What is researched stays.

Files: `refractorio/prototypes/util.lua`, `minerals.lua`, `substances.lua`, `vanilla-changes.lua`, `technology.lua` and `chemistry-technology.lua`, `refractorio/info.json`, `changelog.txt`, `docs/decisions-0.2.md`, `docs/numbers-0.2.md`, `README.md`, suite `ores`, `tests/calc.py`, `tests/refractorio-test/info.json`, `tests/last-run-*.txt`.

## 2026-12-26: Count the maps without an ore

Committed: 2026-12-26T01:34:29.203Z

Mod version: 0.2.10, unchanged. Nothing in the mod changes.

- `tests/playthrough/ores.py` also counts the maps on which an ore is missing within 700 tiles.
- Results on 16 maps: hematite and galena are missing on three, bauxite, brine and cassiterite on two, uranium on one.

Subagent work: none.

Save compatibility: not affected.

Files: `tests/playthrough/ores.py`, `tests/last-run-playthrough.txt`.

## 2026-12-26: Add automated playthroughs

Committed: 2026-12-26T01:31:55.115Z

Mod version: 0.2.10, unchanged. Nothing in the mod changes.

M asked for a few passes of automated playthroughs, so that the small problems are gone before testing in person. This commit holds the scripts and the results of pass 1.

New in `tests/playthrough/`:

- `play.py`: a scripted player that builds a factory from nothing to the rocket silo technology, with the game's own map, drills, machines, power, voltage and research. Items go to a shared stock instead of belts, and there are no biters.
- `fly.py`: a ship that lives off asteroids and flies between Nauvis and another planet.
- `tree.py`: walks the technology tree and looks for what can't be made with what a player has by then.
- `economy.py`: raw material, machines, power and rockets for 60 of each science pack a minute, and what piles up.
- `ores.py`: distance and size of the nearest ores on many maps.

Results of pass 1, all in `tests/last-run-playthrough.txt`:

- Rocket silo technology after 3 h 34 min to 4 h 6 min on four maps, against 2 h 25 min and 2 h 28 min in plain Space Age. The first machine comes after 18 to 19 minutes instead of 11.
- Ships to Vulcanus, Fulgora and Gleba reach their goal. Top speed is 128 km/s instead of 157. Without radiators a platform at Vulcanus reaches 88 °C, with ten it stays at 37 °C.
- No technology asks for a science pack that can't be made yet. The concrete technology opens before iron ore can be made.
- All science packs can be made in a steady line on every planet.
- On 16 maps, bauxite, hematite, brine, galena or cassiterite is missing within 700 tiles on one to three maps each.

Not covered yet: bases on the other planets, biters, belts, and everything after the rocket silo in the game engine.

Subagent work: none.

Save compatibility: not affected.

Files: `tests/playthrough/`, `tests/last-run-playthrough.txt`, `README.md`.

## 2026-12-26: Settle the open choices of 0.2

Committed: 2026-12-26T00:02:25.049Z

Mod version: 0.2.10, up from 0.2.9.

M asked for Claude's best judgement on everything still open, and said that extensive playtesting will be needed (S9 to S11 in `docs/decisions-0.2.md`). All choices for 0.2 are settled with this commit. Those about 0.3 stay open until 0.3.

What a player sees:

- **New building: plutonium-238 generator.** 3 MW, 3 by 5 tiles, from 1 radioisotope generator, 5 tellurium, 100 copper plates and 5 processing units in 10 s. It takes plutonium-238 only, and one lasts 7 minutes. The radioisotope generator stays at 1 MW and takes both plutonium-238 (20 minutes) and americium (60 minutes). (B28, B45 to B49)
- **Palladium cracking and the iridium crucible work in larger batches,** so that their catalysts are worth it although they wear out (E113):
  - Palladium: 150 water and 150 light oil give 150 petroleum gas in 10 s. Before, 30 and 30 gave 30 in 2 s.
  - Iridium: 100 stone, 20 coal and 100 chlorine give 30 silicon in 40 s. Before, 20, 4 and 20 gave 6 in 8 s.
  - Rate and yield are the same. The chance of 1% a run stays as M chose it, so a palladium lasts 17 minutes instead of 3 and an iridium 67 instead of 13.

Changed technologies: radioisotope heat also opens the new generator. Its price stays.

Settled as they were built: quality towers (W4), landing without the technology (H1), ships that turn around (H2), a gate without heat (G11) and its price (G13), the look of the table (A16), no reward for a full table (A22), and recycling by the cheapest recipe (J16).

Confirmed by M: landing on the shattered planet before promethium science (Q2), and a higher voltage for each tier of plants, drills and radars (V15).

New document: `docs/playtest-0.2.md` lists what to try in a real game and what to report.

Ideas dropped: a generator of 2 or 5 MW, replacing one generator by the other in place, better yields instead of larger batches, a lower chance of wear.

Subagent work: none.

Tests, all saved in `tests/last-run-*.txt`:

- `byproducts`: the new generator gives 3 MW from one plutonium-238 and refuses americium and uranium fuel. `catalysts` runs the larger batches.
- The full set in the game engine passed. 702 checks in 24 suites, 4 in the two-hour copper test, 23 with everything beyond the gate turned on, 15 on recipes, names and pictures, and 64 on old saves, 808 in all and no failures.

Save compatibility: generators and catalysts that are in use stay. A run under way ends by the old recipe.

Files: `refractorio/prototypes/byproducts.lua` and `chemistry.lua`, `refractorio/locale/en/byproducts.cfg`, `refractorio/info.json`, `changelog.txt`, `docs/decisions-0.2.md`, `docs/numbers-0.2.md`, `docs/playtest-0.2.md`, `README.md`, suites `byproducts` and `catalysts`, `tests/refractorio-test/info.json`, `tests/last-run-*.txt`.

## 2026-12-25: Let catalysts wear out

Committed: 2026-12-25T23:54:04.769Z

Mod version: 0.2.9, up from 0.2.8.

M decided entry E40 of the choices: catalysts wear out slowly. The choices made to carry that out are E105 to E112 in `docs/decisions-0.2.md`.

What a player sees:

- **Each run has a 1% chance of using up its catalyst.** Before, it always came back. One lasts for about 100 runs.
- Changed recipes: petroleum gas with palladium (2 s a run, so about 3 minutes for one palladium), ammonia with ruthenium (5 s, about 8 minutes) and silicon in an iridium crucible (8 s, about 13 minutes). The recipe shows 99% beside the catalyst it gives back. All other amounts and times are the same.
- The texts of the three elements and of the platinum catalysts technology say so.

A consequence: one palladium brings about 1,000 more petroleum gas and takes about 50 metallic asteroid chunks, so palladium cracking pays only with platinum ore from the shattered planet or with metal that is left over.

Ideas dropped: a different chance for each catalyst, an item with 100 uses, and better yields to make up for the wear.

Subagent work: none.

Tests, all saved in `tests/last-run-*.txt`:

- New suite `catalysts`, 5 checks: 9,000 runs of each recipe in the engine, half of the machines with productivity modules, and the number of catalysts used up fits the chance.
- The full set in the game engine passed. 700 checks in 24 suites, 4 in the two-hour copper test, 23 with everything beyond the gate turned on, 15 on recipes, names and pictures, and 64 on old saves, 806 in all and no failures.

Save compatibility: catalysts in machines stay, and wear from the next run on.

Files: `refractorio/shared/chemistry.lua`, `refractorio/prototypes/util.lua` and `chemistry.lua`, `refractorio/locale/en/chemistry.cfg` and `elements.cfg`, `refractorio/info.json`, `changelog.txt`, `tools/elements.py`, `docs/decisions-0.2.md`, `docs/design-0.2.md`, `docs/numbers-0.2.md`, `README.md`, suite `catalysts`, `tests/refractorio-test/info.json`, `tests/last-run-*.txt`.

## 2026-12-25: Add radiation near radioactive elements

Committed: 2026-12-25T23:44:06.762Z

Mod version: 0.2.8, up from 0.2.7.

M confirmed the decay times (E35) and asked for radiation near radioactive elements, by distance. The choices made to carry that out are N1 to N32 in `docs/decisions-0.2.md`.

What a player sees:

- **Radioactive items harm whoever is within 8 tiles,** in chests, belts, machines, inserters, vehicles, robots, on the ground, or with another player. Carrying them is worst. Beside a chest it is 73% of that, at 4 tiles 23%.
- **What decays faster harms more.** One item counts 1 (radon, radium, polonium, protactinium, einsteinium, radon tracer), 0.6 (actinium, californium, berkelium, promethium-147), 0.3 (curium, americium, plutonium-238) or 0.1 (technetium, neptunium, plutonium, uranium-233, tailings, fission products, minor actinides, irradiated curium, spent fuel cells). Uranium, thorium and fresh fuel harm nobody.
- **The harm** is that number times the root of the amount, in health a second, at most 20. Armour takes away 10% (light), 20% (heavy), 35% (modular), 50% (power), 70% (power MK2) or 80% (mech). Then 1 is taken off, which a body mends. 100 radium in the pocket kill in 28 seconds without armour. Health does not heal meanwhile, and energy shields do not help.
- **New building: lead-lined chest,** 48 slots, from 1 steel chest and 20 lead plates in 1 s. No radiation gets out.
- Irradiation chambers, reactors, generators and platform hubs are sealed. Tanks and spidertrons keep out everything but their own trunk.
- A line at the top of the screen shows the harm. Tooltips show how strong an item is. The first time, a message explains it.
- **New map setting:** Radiation harms players, on by default.

Changed technologies: uranium processing also opens the lead-lined chest. No other recipe, price or time changed.

Ideas dropped: harm only when carried (the fallback M named), a radiation suit or lining for armour, lead walls, a Geiger counter sound, coloured areas on the ground, harm to biters, a hard threshold of 0.5.

Subagent work: one read the finished feature and tried to break it. It found ten things. A platform hub full of spent fuel harmed passengers who cannot leave. A few spent cells could kill someone who was away. The trunk of a tank made carrying free. Robots and cargo pods did not count. All players were checked in the same tick. The texts did not name every protection. The update gave no notice. Tests were missing. All these are changed. A flash and a sound were left out, and this entry and the list were not written yet.

Tests, all saved in `tests/last-run-*.txt`:

- New suite `radiation`, 22 checks: every item and its level, distance, amount, limit, all places it comes from, all protections, death, and the line on the screen with a stand-in for a player. It also measures the time: about 2 ms once a second for a player among 288 full belts.
- New old-save test `radiation-fixture`, 5 checks on a game of 0.2.7. The test that adds the mod to a running game also checks that radiation starts switched off.
- The full set in the game engine passed. 695 checks in 23 suites, 4 in the two-hour copper test, 23 with everything beyond the gate turned on, 15 on recipes, names and pictures, and 64 on old saves, 801 in all and no failures.
- Not tested: a real player and screen.

Save compatibility: in a game with an older version, radiation starts two minutes after the update, with a message. When the mod is added to a game without it, radiation starts switched off.

Files: new `refractorio/shared/radiation.lua`, `refractorio/prototypes/radiation.lua`, `refractorio/scripts/radiation.lua`, `refractorio/locale/en/radiation.cfg`, suite `radiation` and `tests/saves/radiation-fixture`. Changed: `refractorio/shared.lua`, `data.lua`, `settings.lua`, `control.lua`, `scripts/hub.lua`, `info.json`, `changelog.txt`, `locale/en/refractorio.cfg` and `chemistry.cfg`, `README.md`, `docs/decisions-0.2.md`, `docs/design-0.2.md`, `docs/numbers-0.2.md`, `tests/saves/save-fixture`, `tests/update-save.py`, `tests/refractorio-test/info.json`, `tests/last-run-*.txt`.

## 2026-12-25: Let rare elements turn up at random

Committed: 2026-12-25T23:21:40.432Z

Mod version: 0.2.7, up from 0.2.6.

M decided entry E32 of the choices: rare elements come at random, because they are a logistical problem to solve. The choices made to carry that out are E87 to E104 in `docs/decisions-0.2.md`.

What a player sees:

- **Centrifuging ore now and then gives a random rare element.** One run of 10 crushed ore in 1,000 gives one of 15: magnesium, phosphorus, calcium, titanium, chromium, cobalt, nickel, neodymium, platinum, lithium, a holmium plate, a tungsten plate, or a barrel of helium, nitrogen or fluorine. One in 10,000 gives niobium, zirconium, thorium or plutonium. Together that is one in 909 runs, about one an hour for a centrifuge without modules.
- **It lands on the belt with the rest.** One at the end of a belt does no harm yet, a few stop the line. The recipe's description says so.
- This holds for the six ores of Nauvis, platinum ore and the zinc recipe with strontium. Washing gives none.
- **Centrifuged ore leaves no residue any more.** Before, each run had a 10% chance of one. Splitting a mix still leaves residue 10% of the time.
- **Every solid trace can be dumped** as soon as ore can be centrifuged. Lithium, holmium plates and tungsten plates get a dump recipe (10 in 2 s), and so do not have to be stored. Before, the dumps of the others opened with other technologies.
- Gases come as a full barrel of 50. Fluorine gets a barrel that can be emptied but not filled, and fluorine can be vented (100 in 1 s).
- The periodic table lights up for the barrels too.

Changed recipes and technologies:

- Gone: the 19 recipes that made a chosen element, from 100 residue (20 units of a gas) or from 1,000 for the four dimension metals.
- New: "Random rare element from residue", 100 residue in 10 s in the ore centrifuge, always exactly one of the 19 with the same shares. It comes with the trace recovery technology, which keeps its price of 200 packs.
- New: dumps for lithium, holmium plates and tungsten plates, a vent for fluorine, and emptying a fluorine barrel.

Ideas dropped: 13 traces an hour (one in 1,000 runs for each element), a list of likely elements for each ore, a message for every trace, a pipe on the centrifuge for the gases, and removing residue altogether.

Subagent work: none.

Tests, all saved in `tests/last-run-*.txt`:

- New suite `traces`, 21 checks: the chances of all eight recipes; about 400,000 runs in the engine, whose number of traces fits the chance; exactly one element from 100 residue; the outlets; a line that a few unsorted traces stop, and the same line with a filter, which runs on.
- New old-save test `trace-fixture`, 7 checks on a game of 0.2.6. It found that a piece of old residue inside a centrifuge blocked the machine for good after the update. The update removes it now.
- `closed` looks for the four dimension metals in centrifuged ore. `copper` has no outlet for residue any more, because none comes.
- `calc.py` accepts a barrel as having an outlet when what is in it has one.
- The full set in the game engine passed. 673 checks in 22 suites, 4 in the two-hour copper test, 23 with everything beyond the gate turned on, 15 on recipes, names and pictures, and 59 on old saves, 774 in all and no failures.

Save compatibility: a centrifuge set to a chosen element switches to the random recipe and keeps its residue. A chemical plant set to helium, nitrogen or fluorine loses its recipe. Residue inside a centrifuge working on ore is removed, a few pieces at most. All other residue stays.

Also in this commit: M confirmed that superconducting lines and transformers stay in 0.2 (K18), and that a mix is split one element at a time (E1). The numbers list shows small chances with more digits.

Files: `refractorio/shared/chemistry.lua`, `refractorio/prototypes/util.lua`, `recipes.lua`, `chemistry.lua`, `chemistry-technology.lua`, `shattered.lua` and `outlets.lua`, `refractorio/data-final-fixes.lua`, `refractorio/control.lua`, `refractorio/scripts/migration.lua` and `table.lua`, `refractorio/migrations/0.2.7.json`, `refractorio/locale/en/chemistry.cfg`, `elements.cfg` and `refractorio.cfg`, `refractorio/info.json`, `changelog.txt`, `tools/elements.py`, `tools/materials.py`, `tools/list_numbers.py`, `docs/decisions-0.2.md`, `docs/design-0.2.md`, `docs/numbers-0.2.md`, `README.md`, suites `traces`, `closed` and `copper`, `tests/saves/trace-fixture`, `tests/update-save.py`, `tests/calc.py`, `tests/refractorio-test/info.json`, `tests/last-run-*.txt`.

## 2026-12-25: Open mixed plutonium fuel in 0.2

Committed: 2026-12-25T22:47:06.655Z

Mod version: 0.2.6, up from 0.2.5.

M decided entry K6 of the choices: plutonium gets its mixed fuel in 0.2. The choices made to carry that out are K28 to K31 in `docs/decisions-0.2.md`.

What a player sees:

- **Mixed uranium and plutonium fuel cells can be made in 0.2:** 1 plutonium, 19 uranium-238 and 10 iron plates give 10 uranium fuel cells in 10 s. The ordinary recipe needs 1 uranium-235 instead of the plutonium.
- **The recipe comes with the isotopes technology** (1,000 packs, 30 s), which also opens the separation of spent fuel. Before, it belonged to plutonium refining, which waits for 0.3.
- 100 spent cells give 1 plutonium directly and about 4 more as their curium decays, enough for about 50 new cells.
- The text of plutonium says so. Its other uses, the gate igniter and the accelerator, still wait for 0.3.

Also decided: berkelium, californium and einsteinium stay in 0.2 to collect, without a use until 0.3 (K22).

No amounts, prices or times changed.

Ideas dropped: hiding the four elements until 0.3, which would have left 90 in the table.

Subagent work: none.

Tests, all saved in `tests/last-run-*.txt`:

- `closed`: the mixed fuel recipe is open and comes with the isotopes. 21 passed.
- The full set in the game engine passed. 652 checks in 21 suites, 4 in the two-hour copper test, 23 with everything beyond the gate turned on, 15 on recipes, names and pictures, and 52 on old saves, 746 in all and no failures.

Save compatibility: a game that has researched the isotopes has the recipe after the update.

Files: `refractorio/prototypes/progression.lua`, `refractorio/info.json`, `changelog.txt`, `refractorio/locale/en/elements.cfg`, `tools/elements.py`, `docs/decisions-0.2.md`, `docs/numbers-0.2.md`, `README.md`, suite `closed`, `tests/refractorio-test/info.json`, `tests/last-run-*.txt`.

## 2026-12-24: Leave the particle accelerator for 0.3

Committed: 2026-12-24T22:17:44.536Z

Mod version: 0.2.5, up from 0.2.4.

M decided entry K8 of the choices: the particle accelerator moves to 0.3, because in 0.2 all it did was light tiles of the table. The choices made to carry that out are K21 to K27 in `docs/decisions-0.2.md`.

What a player sees:

- **The accelerator, its technology and its 21 discovery recipes are hidden** and cannot be researched. 13 technologies now wait for 0.3, before 12.
- **The periodic table can reach 94 of 118** in 0.2, before 115. The 21 tiles stay and say that they come in 0.3.
- Berkelium, californium, einsteinium and plutonium can still be made and light their tiles, but have no use until 0.3. Their texts say so.

No recipe, price or time changed.

Ideas dropped: keeping the accelerator in 0.2 as the last goal for the table.

Subagent work: none.

Tests, all saved in `tests/last-run-*.txt`:

- `closed`: the accelerator and its recipes are hidden, and 94 elements are left. 20 passed.
- `table` turns the hidden switch on by itself, so the accelerator is still tested.
- New save test: a 0.2.4 game with one discovery made and another run under way, 6 passed.
- The full set in the game engine passed. 651 checks in 21 suites, 4 in the two-hour copper test, 23 with everything beyond the gate turned on, 15 on recipes, names and pictures, and 52 on old saves, 745 in all and no failures.

Save compatibility: a game that has researched the accelerator keeps it, and its discoveries stay. A run under way still counts. New runs cannot be chosen until 0.3.

Files: `refractorio/shared.lua`, `info.json`, `changelog.txt`, `refractorio/prototypes/beyond.lua`, `refractorio/locale/en/table.cfg`, `elements.cfg`, `tools/elements.py`, `docs/*`, `README.md`, suites `closed` and `table`, `tests/update-save.py`, `tests/saves/accelerator-fixture` (new), `tests/refractorio-test/info.json`, `tests/last-run-*.txt`.

## 2026-12-24: Leave charging the gate for 0.3

Committed: 2026-12-24T21:31:09.808Z

Mod version: 0.2.4, up from 0.2.3.

M decided entry K1 of the choices: in 0.2 the gate is only built. Charging it waits for 0.3, together with opening it. The choices made to carry that out are K12 to K20 in `docs/decisions-0.2.md`.

What a player sees:

- **The gate can be researched and built, but no longer charged.** Its window has one line saying that charging and opening come with 0.3. Before, it showed the charge, the feed, the leak and the 1.2 TJ of the first opening.
- **The gate feeder is hidden and cannot be made.** The capacitor bank technology still costs 3,000 and opens the bank capacitor, because a gate takes 100 of them. It opened the feeder as well before.
- Prices do not change: the gate takes 5,000 packs, 100 bank capacitors, 1,000 superconductors, 1,000 titanium, 300 platinum and 300 superalloy.
- Texts of the gate, its technology and the capacitor bank say so.

Also decided: M confirmed O39. Speed modules of higher quality overclock more cheaply, as they do now.

Under the hood: the hidden setting `ds-beyond-gate` now covers feeders and charging too. All of it stays in the mod and stays tested.

Ideas dropped: a gate that can be charged but not opened, as in 0.2.1 to 0.2.3, and a reward for a full bank.

Subagent work: none.

Tests, all saved in `tests/last-run-*.txt`:

- `closed`: the feeder cannot be made, one from before does not charge the gate, says why and takes no more power, and the window shows only the one line. 18 passed.
- The save test with a 0.2.0 game now has two gates with feeders. The one with an open dimension goes on charging, the other one does not. 10 passed.
- The full set in the game engine passed. 649 checks in 21 suites, 4 in the two-hour copper test, 40 with everything beyond the gate turned on, 15 on recipes, names and pictures, and 46 on old saves, 754 in all and no failures.

Save compatibility: feeders that already stand stay and do nothing until 0.3. A bank charged before leaks empty at the usual tenth a minute. Games that opened a dimension in 0.2.0 still charge with the feeders they have, because crossings are paid from the bank.

Files: `refractorio/prototypes/beyond.lua`, `refractorio/scripts/gate-core.lua`, `gate-gui.lua`, `refractorio/shared.lua`, `info.json`, `changelog.txt`, `refractorio/locale/en/gate.cfg`, `progression.cfg`, `refractorio.cfg`, `docs/*`, `README.md`, suite `closed`, `tests/saves/gate-fixture`, `tests/refractorio-test/info.json`, `tests/last-run-*.txt`.

## 2026-12-24: Make speed modules the way to overclock

Committed: 2026-12-24T19:38:53.604Z

Mod version: 0.2.3, up from 0.2.2.

M decided that speed modules are the overclocking, at three times their speed in power, instead of a switch on every machine. The choices made to carry that out are O34 to O50 in `docs/decisions-0.2.md`.

What a player sees:

| Module | Speed | Power before | Power now |
| --- | --- | --- | --- |
| Speed module | +20% | +50% | +60% |
| Speed module 2 | +30% | +60% | +90% |
| Speed module 3 | +50% | +70% | +150% |

- **Two speed modules of level 3 run a machine at twice the speed for four times the power.** Four of them give three times the speed for seven times the power. Before, that was 2.4 and 3.8 times the power.
- Beacons pass on both shares, so they cost the same. Efficiency modules can lower the price, but take slots. The loss of quality stays as it was. Speed modules of other mods get the same price unless they cost more already.
- **The switch of 0.2.2 is gone:** Ctrl + Shift + O, the box beside the window, the button and tool in the shortcut bar, and the arrows. Machines without module slots can no longer be overclocked.
- The cell charger, the particle accelerator and the burner mining drill refuse all effects again, as before 0.2.2.
- The speed module's description states the price and warns of the limit of the power line.

No recipes or technologies changed.

Ideas dropped: the switch, built in 0.2.2; keeping both; the game's own module prices, at which twice the speed cost 2.4 times the power.

Subagent work: none.

Tests, all saved in `tests/last-run-*.txt`:

- The suite `overclock` is new again, 20 passed: the price of each module, measured speed and power with modules, beacons, efficiency modules and a legendary machine, and that the switch is gone.
- New save test: a 0.2.2 game with six overclocked machines, 9 passed.
- The full set in the game engine passed. 646 checks in 21 suites, 4 in the two-hour copper test, 40 with everything beyond the gate turned on, 15 on recipes, names and pictures, and 44 on old saves, 749 in all and no failures.

Save compatibility: machines switched on in 0.2.2 go back to normal when the save is opened, and a message says how many. Marks of the switch in old blueprints do nothing. The remote functions `can_overclock`, `overclocked` and `set_overclock` are gone.

Files removed: `refractorio/scripts/overclock.lua`, `refractorio/prototypes/overclock.lua`, `refractorio/shared/overclock.lua`, `refractorio/locale/en/overclock.cfg`, `refractorio/graphics/icons/overclock.png`.

Files changed: `refractorio/control.lua`, `data.lua`, `data-final-fixes.lua`, `shared.lua`, `info.json`, `changelog.txt`, `refractorio/scripts/hub.lua`, `migration.lua`, `refractorio/prototypes/power.lua`, `refractorio/locale/en/refractorio.cfg`, `tools/generate.py`, `docs/*`, `README.md`, `tests/refractorio-test/suites/overclock.lua`, `tests/refractorio-test/info.json`, `tests/update-save.py`, `tests/saves/overclock-fixture` (new), `tests/last-run-*.txt`.

## 2026-12-24: Add overclocking for every machine

Committed: 2026-12-24T17:06:16.059Z

Mod version: 0.2.2, up from 0.2.1.

M decided entry S5 of the choices: every machine can run at twice the speed for four times the power, in every game. Before, overclocking was left out. The 33 choices made to carry that out are O1 to O33 in `docs/decisions-0.2.md`.

What a player sees:

- **Any machine can be overclocked:** 39 of them, which are all crafting machines, furnaces, crushers, recyclers, labs, mining drills, pumpjacks and the rocket silo. It is free, needs no technology and no setting, and every machine starts at normal speed.
- **Twice the speed for four times the power, whatever modules and beacons the machine has.** An assembling machine 2 goes from 150 to 600 kW, a cell charger from 50 to 200 MW and the particle accelerator from 900 MW to 3.6 GW, which takes a superconducting line. Machines that burn something use four times the fuel. Pollution is four times as high.
- **Three ways to switch:** Ctrl + Shift + O on the machine under the cursor, a box beside the machine's window, and a new button in the shortcut bar with a tool to drag over many. Shift or the right mouse button switches back. A message says how many machines changed and by how much power.
- Overclocked machines show two small arrows while Alt is on.
- It stays through upgrades in place, blueprints, ghosts, copy and paste, and rebuilding after a machine is destroyed.
- The gas vent and the captive biter spawner cannot be overclocked. Neither can anything without a crafting or mining speed, such as inserters, pumps and beacons.

Changed on existing machines: the cell charger, the particle accelerator and the burner mining drill now accept this one effect. They still refuse modules, beacons and the bonuses of a dimension, as before.

No recipes or technologies changed.

Under the hood:

- The game's own effect on a single machine does the work (`local_effect`). `scripts/overclock.lua` works it out from the machine's modules and beacons, and looks again within two seconds in case they changed. With 3,000 overclocked machines that takes about 0.025 ms per tick.
- Parts of the mod now also get the event when something is built, which carries the tags of a blueprint.
- New remote functions `can_overclock`, `overclocked` and `set_overclock`.

Ideas dropped:

- A hidden beacon under each machine. The game can now give one machine an effect directly.
- Simply adding 100% speed and 300% power beside the modules. Strong efficiency modules cancelled the whole 300%, so double speed was free.

Subagent work: one agent on Opus 5.6 tried to break the plan and the code. It found seven things: the efficiency hole above, a tag lost when a blueprint was placed over ghosts, a possible crash while making a blueprint, an effect that stayed after taking the mod out and could not be removed, icons shown to every force after two forces merge, a machine moved by a script losing its setting, and undo. All but undo are fixed. Undo gives back a machine at normal speed, which is listed as O25.

Tests, all saved in `tests/last-run-*.txt`:

- New suite `overclock`, 59 passed: every machine, measured speed and power with and without modules, modules that change, and everything players do to machines. A stand-in for the player was used for the key, the tool, the box and blueprints, because the test machine has no screen.
- The full set in the game engine passed. 685 checks in 21 suites, 4 in the two-hour copper test, 40 with everything beyond the gate turned on, 15 on recipes, names and pictures, and 35 on old saves, 779 in all and no failures.

Save compatibility: old saves load, and all machines in them start at normal speed.

Files: `refractorio/scripts/overclock.lua`, `refractorio/prototypes/overclock.lua`, `refractorio/shared/overclock.lua`, `refractorio/locale/en/overclock.cfg`, `refractorio/graphics/icons/overclock.png` and `tests/refractorio-test/suites/overclock.lua` (new), `refractorio/control.lua`, `data.lua`, `shared.lua`, `info.json`, `changelog.txt`, `refractorio/scripts/hub.lua`, `refractorio/prototypes/power.lua`, `tools/generate.py`, `docs/*`, `README.md`, `tests/refractorio-test/info.json`, `tests/last-run-*.txt`.

## 2026-12-24: Move everything beyond the gate to 0.3

Committed: 2026-12-24T16:18:59.300Z

Mod version: 0.2.1, up from 0.2.0.

M decided entry S1 of the choices: building the gate belongs to 0.2, and what lies beyond it to 0.3. The choices made to carry that out are K1 to K11 in `docs/decisions-0.2.md`.

What a player sees:

- **The gate can be researched, built and charged, but does not open.** Its window shows the charge, the feed, the leak, the 1.2 TJ of the first opening, the time to get there and the feeders needed, and says that the gate opens in 0.3. Before, it had the choice of element, the odds, the igniter, the lining and the button to open.
- **Twelve technologies are hidden and cannot be researched:** refining of niobium, zirconium and plutonium, thorium breeding, niobium lines, niobium power beam, niobium gate feeder, cargo through the gate, zirconium bank lining, plutonium igniter, thruster 4 and the thorium reactor.
- **Their 23 recipes and 23 items are hidden with them**, and so are the four ores of the dimensions. The strongest line is now the superconducting one (5 GW, before 20 GW), the strongest thruster is 3 and the strongest reactor the helium-cooled one (90 MW, before 160 MW).
- Niobium, zirconium, thorium and plutonium still come as traces, 1,000 residue for one.
- Hafnium, tantalum and protactinium cannot be made in 0.2. Their tiles in the periodic table say so. 115 of 118 elements can be lit.
- Texts of the gate, the accelerator and 28 elements name version 0.3 where something waits for it.

Under the hood:

- All parts stay in the mod behind the hidden startup setting `ds-beyond-gate`, which is off. `prototypes/beyond.lua` hides what only the twelve technologies open. Recipes that something else opens as well stay visible.
- Saves keep which technologies are open to research, so the mod sets that anew after every update.

Idea dropped: deleting the parts and bringing them back for 0.3. Games of 0.2.0 would have lost items, and the tests would no longer cover them.

Tests, all saved in `tests/last-run-*.txt`:

- New suite `closed`, 15 passed: the version as players get it.
- `gate` and `dimensions` turn the switch on by themselves, so they still test what waits. `BEYOND=1` does that for any suite, and `recipes` and `table` ran both ways.
- New save test: a 0.2.0 game with an open niobium dimension, 8 passed. `tests/shattered-save.py` is now `tests/update-save.py` and takes the old game to test.
- The full set in the game engine passed. 626 checks in 20 suites, 4 in the two-hour copper test, 40 with the switch on, 15 on recipes, names and pictures, and 35 on old saves, no failures.

Save compatibility: a dimension opened in 0.2.0 stays, with the way there and back. What was researched stays.

Files: `refractorio/prototypes/beyond.lua` (new), `refractorio/data-final-fixes.lua`, `settings.lua`, `shared.lua`, `info.json`, `changelog.txt`, `refractorio/scripts/gate-core.lua`, `gate-gui.lua`, `table.lua`, locale files, `tools/elements.py`, `tools/materials.py`, `tools/list_numbers.py`, `docs/*`, `README.md`, `tests/run.py`, `tests/update-save.py`, `tests/saves/gate-fixture`, suites `closed`, `gate` and `dimensions`.

## 2026-12-24: End commit messages with the time stamp

Committed: 2026-12-24T16:08:35.355Z

Mod version: 0.2.0, unchanged.

- M decided entry P7 of the choices: commits no longer end with a `Co-Authored-By` and a session line.
- Those lines were taken out of all 17 older commits that had them. Every commit after M's first one has a new id because of that. Files, titles, authors, dates and `Committed:` stamps are the same as before, compared commit by commit.
- `tools/commit.py` no longer adds lines after the time stamp, and `CLAUDE.md` has the rule.

Tests: none run, because nothing in the mod changed.

Files: `CLAUDE.md`, `docs/decisions-0.2.md`, `tools/commit.py`.

## 2026-12-24: Release Refractorio 0.2.0

Committed: 2026-12-24T03:29:02.419Z

Mod version: 0.2.0, up from 0.1.1.

- Version 0.2.0 in `refractorio/info.json`, `README.md`, both changelogs and the test mod.
- The changelog shown in the game has a section for 0.2.0.
- The description in the mod list, `README.md` and `docs/design-0.2.md` describe 0.2. The README also explains the new test scripts, `docs` and `tools`.
- Second comparison of the choices with the build, by a fresh subagent on Opus 5.6: 23 more choices were missing, and 29 texts or entries were wrong or unclear. All corrected. `docs/decisions-0.2.md` now has 547 entries.
- Texts corrected in the game:
  - The gate's advice no longer says that the next opening needs niobium lines. It needs far fewer feeders with them.
  - The accelerator's text says that discoveries sway what a dimension is like, not which one opens.
  - Tiles of the 21 discovered elements say "Discovered" and no longer invite a click that does nothing.
  - Sources of iron, copper, sulfur, carbon, gallium, plutonium, curium, berkelium, californium and the platinum group metals name every place they come from. Residue gives a main metal, not any metal.
  - The message for saves from Deep Systems no longer names a version.

Full test run on this build, saved in `tests/last-run-*.txt`:

- In the game engine: 611 checks in 19 suites and 4 in the two-hour copper test, no failures. After the last text changes `table`, `gate` and `features` ran again (158 passed).
- Recipes, names and pictures: 15 passed.
- Old saves: 15 passed for 0.1.0 and plain Space Age, 12 passed for 0.1.1.
- Not tested, because there is no screen or second player here: the look of anything, sounds, clicks in windows, a real player crossing the gate, multiplayer, large bases.

Save compatibility: saves from 0.1.0, 0.1.1 and plain Space Age open. Thrusters in them are weaker until upgraded, and ores in unexplored land lie in other places than before.

Files: `refractorio/info.json`, `refractorio/changelog.txt`, `refractorio/scripts/table.lua`, locale files, `README.md`, `docs/*`, `tools/elements.py`, `tools/materials.py`, `tests/last-run-*.txt`, `tests/refractorio-test/info.json`.

## 2026-12-24: Join the parts of 0.2 and fix what the last reviews found

Committed: 2026-12-24T03:18:29.055Z

Mod version: 0.1.1 plus parts of 0.2. The version number changes when 0.2 is complete.

Joins the parts of 0.2, fixes what the last two reviews found, and completes the list of choices.

Reviews of the finished build, both by subagents on Opus 5.6:

- **Code review: 8 findings, all fixed.** The six that belong to one part are in the entries of that part below. The other two:
  - Recycling could return more than a recipe took when productivity was at its highest (+300%). Advanced circuits, electric engine units, processing units and low density structures now recycle into a quarter of the cheapest recipe. A processing unit gives 2.5 green circuits instead of 5 and no gold. A low density structure gives 2.5 copper instead of 5 and no aluminium. An advanced circuit gives 0.25 plastic, 0.5 green circuits and 0.75 cable. An electric engine unit gives a sixth of an engine and a third of a circuit. Supercapacitors with tantalum and quantum processors with europium take no productivity modules. A new check in `calc.py` found two of these four beyond the review.
  - The text of "Trace recovery" promised any metal. It now says main metals.
- **List against build: 69 choices were missing** from `docs/decisions-0.2.md`, 31 entries or element texts were wrong, and the design no longer matched in 14 places. All corrected.

Other changes:

- Medium poles can be placed over small poles again. The galvanised pole had taken them out of the game's own group.
- Technology descriptions, voltage in the tooltips of beams and relays, and the texts of 14 elements fit what was built.
- The recipe test gives every accelerator a line of its own and skips the middle of runs longer than 90 s. All 450 recipes are made in the engine.
- `tools/numbers.py` is now `tools/list_numbers.py`, because the old name hid a part of Python that the icon tool needs.
- `docs/numbers-0.2.md` is written anew from the finished build: recipes, technologies, buildings and items.
- `docs/decisions-0.2.md` has 524 entries. New parts: V equipment, B byproducts, W power, H shattered planet, G gate and dimensions, A table and accelerator, J joining.

How the parts were built: five subagents worked at the same time in one folder, each in its own files, and tested on copies. Separate copies of the repository were tried first and were not possible. The parts are committed one by one, but only the state after this commit is meant to run.

Save compatibility: nothing removed.

Files: `refractorio/data-final-fixes.lua`, `refractorio/shared.lua`, `refractorio/prototypes/chemistry.lua`, `progression.lua`, locale files, `docs/*`, `tools/elements.py`, `tools/list_numbers.py`, `tests/calc.py`, suites `recipes` and `copper`.

## 2026-12-24: Add the periodic table and the particle accelerator

Committed: 2026-12-24T03:18:28.871Z

Mod version: 0.1.1 plus parts of 0.2. The version number changes when 0.2 is complete.

The periodic table in the game, and a particle accelerator for the 21 elements that exist in name only. Every choice is in part A of `docs/decisions-0.2.md`.

What a player sees:

- **Periodic table.** A button in the shortcut bar, or Ctrl + Shift + T, opens all 118 elements. A tile turns green once your team has made the element. Its tooltip names the source, what it does at home and its job, and a click opens the Factoriopedia.
- **Particle accelerator.** 900 MW on an ultra-high voltage line. 200 superconductors, 50 supercapacitors, 100 processing units, 100 titanium, 200 lead and 500 concrete. Technology: 2,000 x 60 s.
- **21 discoveries**, from astatine (5 bismuth and 200 helium, 120 s) to oganesson (5 californium and 20 calcium, 600 s). Each works once, gives no item, and can sway what a dimension is like.

Ideas tried and dropped:

- A hidden item as proof of a discovery. It would have stayed in the machine. A hidden technology keeps the fact instead.
- A button of its own at the top left. The shortcut bar does the same and can be arranged by the player.

Tests: `table`, 17 passed: tiles before and after making something, the window on a stand-in screen, all 21 discoveries, one discovery only once, voltage. A real screen was not possible.

Save compatibility: elements made before the update count, because the game's production statistics are read.

Files: `refractorio/prototypes/table.lua`, `refractorio/shared/table.lua`, `refractorio/scripts/table.lua`, `refractorio/locale/en/table.cfg`, 21 icons `discovery-*.png`, `tools/generate.py`, suite `table`.

## 2026-12-24: Add the gate and the dimensions

Committed: 2026-12-24T03:18:28.692Z

Mod version: 0.1.1 plus parts of 0.2. The version number changes when 0.2 is complete.

The gate on the shattered planet, and four dimensions behind it.

Built by a subagent on Opus 5.6 from a written brief, then joined and checked in the main session. Every choice is in part G of `docs/decisions-0.2.md`, and every recipe, technology and building with its numbers is in `docs/numbers-0.2.md`.

What a player sees:

- Technology "Capacitor bank", then "The gate". The gate stands only on the shattered planet, one per force.
- Feeders within 60 tiles charge its bank: 4.5 GW from a superconducting line, 18 GW from a niobium line, any number.
- The bank leaks 10% a minute, 7% with a zirconium lining. Openings take 1.2, 4.8, 19.2 and 76.8 TJ. An igniter takes 15% off one.
- The window shows bank, feed, leak, where the bank settles, time to full, feeders needed, the element, the odds of all 16 modifiers and what discovered elements would change.
- Each dimension has Nauvis's minerals, one tuned ore patch beside the arrival, three good and two bad modifiers and a return gate that cannot be destroyed.
- Crossing by foot, car, tank or spidertron. Going home always works, but may break the gate if the bank is short.
- Cargo ports move 100 kg a second each way for 20 MJ per kilogram.
- No rockets, landing pads, relays, beams or deep deposits there. The opening message and the return gate's window say so.

Ideas tried and dropped:

- Limiting a feeder's draw with `input_flow_limit`: the engine ignores it on these entities, and quality multiplies the draw by up to 2.5. The buffer size limits it now.
- Letting +15% productivity skip recipes without module support by exempting all of them: this would also remove the vanilla +50% of foundries on them.
- Refusing a second gate at once: other parts still have to hear about the building, so it is removed half a second later.

Tests, as the subagent ran them:

- `gate`: 98 passed. Charging, leak, prices, odds over 40,000 draws, opening, crossing with body, car and spidertron, 400 short returns, repair, cargo, window contents and buttons on a stand-in screen, merged forces, deleted surface.
- `dimensions`: 39 passed. Each modifier measured against a plain dimension with the same seed.
- `recipes`: 23 passed, `calc.py`: 13 passed, `saves.py`: 15 passed, all with the files of every part as they were at that moment.
- One feeder reached 1.2 TJ in 5.9 minutes. Nests within 350 tiles: 8 plain, 1 fewer, 49 more (one seed).

Changed after the reviews of the finished code:

- A wrong picture name would have stopped the game at startup on a normal client. It was not seen before because the test engine does not load pictures. A new check in `calc.py` compares every picture and sound.
- Two full cargo ports took 18 ms each second. A full receiver is now skipped at once.
- Igniters, linings and repair parts of any quality are accepted, tested with a rare igniter.
- Cargo leaves the bank enough for players who are away even when they are offline.
- When two forces merge that both opened the same dimension, nobody is stranded in the second one. New test, so `gate` has 104.
- Landing pads and rocket silos of mods that load later are blocked in dimensions as well.
- The zirconium lining weighs 1 t instead of 5.3 t.

Known weak points:

- A car or spidertron full of heavy goods crosses for the flat price, which can be cheaper than the cargo port.
- No real player was tested: teleporting a `LuaPlayer`, leaving remote view, respawning, and the look of the panel. The place of a respawn is tested, the event is not.
- The cargo reserve for players who are away in a dearer dimension is not tested for the same reason.
- No picture was seen. The gate's sprites are vanilla ones at twice their size and may look coarse.
- Two feeders whose towers stand within wire reach join by themselves and overload the line. Players have to cut the wire.
- After an opening, a surface of about 200 by 200 tiles is made in the background, which can stutter on slow machines.

Save compatibility: nothing changes in old saves.

Files: `refractorio/prototypes/gate.lua`, `gate-late.lua`, `refractorio/shared/gate.lua`, `refractorio/scripts/gate.lua`, `gate-core.lua`, `gate-cargo.lua`, `gate-gui.lua`, `gate-modifiers.lua`, `dimensions.lua`, `refractorio/locale/en/gate.cfg`, `tests/calc.py`, suites `gate` and `dimensions`.

## 2026-12-24: Make the shattered planet a place to land

Committed: 2026-12-24T03:18:28.521Z

Mod version: 0.1.1 plus parts of 0.2. The version number changes when 0.2 is complete.

The shattered planet becomes a place to land, with its own ground, resources, technologies, falling debris and science pack.

Built by a subagent on Opus 5.6 from a written brief, then joined and checked in the main session. Every choice is in part H of `docs/decisions-0.2.md`, and every recipe, technology and building with its numbers is in `docs/numbers-0.2.md`.

What a player sees:

- After "Landing on the shattered planet" (or promethium science, as before) you can drop to the shattered planet, at its old place and distance.
- Solid crust around the landing place, fragments and gaps further out. Permanent night, machines freeze without heat.
- Five resources in a ring 50 tiles out: nickel-iron, olivine, platinum ore, icy crust, core vents.
- An hour after the first landing a rock falls every 1 to 3 minutes. The debris shield (10 MW) stops them within 40 tiles.
- Core heat (tap and heater), superalloy (and a turbine with three times the power), deep-core mining (core drill), relict science pack.
- Rocket parts can be made from local ores alone. New recipes: carbon liquefaction, processing unit with platinum contacts.
- Orbits at the planet and at the edge of the solar system are calm. The routes are as full as before.

Ideas tried and dropped:

- Only lowering the orbit's asteroid share: about 40% less promethium on the route, because a location's own asteroids reach along the whole route. The earlier statement that the route stays unchanged was wrong. Their share is now written into the routes.
- Clearing `fly_condition`: ships can then no longer turn around on the way.
- "At specified station" as a waiting condition: the ship arrived but never left, so it is not recommended to players.
- Aquilo's full asteroid share at the edge: as many asteroids as before.
- Vanilla's `aquilo_spot_noise` for five resources: it handles only three, the vents were missing further out. Own function instead.

Tests, as the subagent ran them:

- `shattered` 68 (three seeds in each run; also run with seeds 99 and 31337), `shattered-orbit` 15 (12 minutes, 40 s), `shattered-hours` 3 (90 real game minutes, about a minute), `recipes` 23 (428 of 428 recipes), `space` 10, `calc.py` 13.
- `python3 tests/shattered-save.py <folder of the 0.1.1 mod>` 12: a 0.1.1 save with a ship at the planet and one on the way. While the version number is still 0.1.1 it tests a copy numbered 0.2.0.

Changed after the reviews of the finished code:

- The quiet hour before debris starts only when someone lands. Before, looking at the planet from orbit counted too.

Known weak points:

- With Aquilo's route the comparison is only statistical (74 asteroids in the plain game, 75 with the mod, at three places together), because there are so few.
- The relict test in the engine shows the recipe's condition and that only this planet meets it. A script can bypass the condition, a player cannot.
- Debris can break the gate if it stands outside a shield.

Save compatibility: the planet keeps its place and distance. Ships of 0.1.1 that wait there or are on the way there carry on, tested with a save made in 0.1.1.

Files: `refractorio/prototypes/shattered.lua`, `refractorio/shared/shattered.lua`, `refractorio/scripts/shattered.lua`, `refractorio/settings.lua`, `refractorio/locale/en/shattered.cfg`, `elements.cfg`, `refractorio/materials.lua`, `tools/materials.py`, six icons, suites `shattered`, `shattered-orbit` and `shattered-hours`, `tests/shattered-save.py`, `tests/saves/shattered-fixture`.

## 2026-12-24: Give every byproduct a job

Committed: 2026-12-24T03:18:28.337Z

Mod version: 0.1.1 plus parts of 0.2. The version number changes when 0.2 is complete.

A use for each element that turns up beside another one, and deep uraninite.

Built by a subagent on Opus 5.6 from a written brief, then joined and checked in the main session. Every choice is in part B of `docs/decisions-0.2.md`, and every recipe, technology and building with its numbers is in `docs/numbers-0.2.md`.

What a player sees:

Fifteen optional things, one for each element: boron carbide wall, bromine capsule, medical kit, infrared gun turret, drilling mud, terbium stack inserter, lutetium lab, thulium sampling kit, osmium rounds, insulated heat pipe, ion thruster, radioisotope generator, polonium heater, technetium heat exchanger, radon tracer. Deep uraninite exists on Nauvis, and only the tracer finds it. Nine new technologies.

Ideas tried and dropped:

- No waste slot in the generator and heater: decayed fuel stayed in the fuel slot, inserters did not take it out, and the machine would have jammed. A waste slot fixes it.
- Xenon without a fuel value: the thruster ran and used fluid but gave no thrust, and the ship drifted backwards.
- 0.6 xenon a second: too many barrels for a flight.
- Tracer reach by radar range (768 tiles or less): most uses would find nothing.
- Different power for the two generator fuels: the engine has no such field, and swapping hidden generators by script was not worth it.

Tests, as the subagent ran them:

- `byproducts`: 34 passed. `byproducts-flight`: 4 passed.
- Measured: wall 16 blows to 6; kit 5 to 250 health; poison 144 to 72; turret hits at 24 and not at 28 tiles; bullets 1.50 times uranium; steam 206 to 103 a second; terbium 1,872 to 1,232 plates in 31 s; lab 16 to 8 packs; drill 2.19 times; heat 9.6 to 19.2 degrees; generator 1.00 MW on a planet, on a platform at Aquilo and on Aquilo's surface without heat; heater 240 MJ in two minutes; ion ship 132 km/s to 241.
- `recipes`, `features`, `deposits`, `space` and `cold` passed with these files staged. The parts of other agents were only partly in that staged copy, so all suites need another run after the merge.
- Old save: made with the last commit, 19 deposits found, loaded with this version: all 19 kept, open cells hold uraninite.
- `calc.py`: all of this part's elements left the "no use" list.

Changed after the reviews of the finished code:

- Nothing in this part.

Known weak points:

- Plutonium-238 is only a shorter-lived fuel than americium, not a stronger one.
- The insulated pipe does nothing on Aquilo's surface or any other planet.
- Another mod that adds a module kind after this mod has loaded must add it to the machines itself.
- The thrust comparison is with the vanilla thruster. Tier 1 becomes two thirds of that in the equipment part, so the ion thruster will look a little less weak.

Save compatibility: deposits already found stay. Deposits that were rolled but not found are rolled again, with uraninite among them.

Files: `refractorio/prototypes/byproducts.lua`, `module-limits.lua`, `minerals.lua`, `refractorio/shared/jobs.lua`, `refractorio/scripts/byproducts.lua`, `deposits.lua`, `refractorio/locale/en/byproducts.cfg`, suites `byproducts` and `byproducts-flight`.

## 2026-12-24: Add equipment tiers

Committed: 2026-12-24T03:18:28.170Z

Mod version: 0.1.1 plus parts of 0.2. The version number changes when 0.2 is complete.

Better versions of thrusters, radiators, solar panels, chemical plants, robots, mining drills, reactors, laser turrets, cold storage and prospector radars, on top of quality.

Built by a subagent on Opus 5.6 from a written brief, then joined and checked in the main session. Every choice is in part V of `docs/decisions-0.2.md`, and every recipe, technology and building with its numbers is in `docs/numbers-0.2.md`.

What a player sees:

- Thruster 1 has two thirds of its old thrust for the same fuel. Thruster 2 is the old one, 3 and 4 have 1.5 and 2.25 times its thrust, all from the same fuel.
- Radiators 2 and 3 cover 225 and 340 tiles and weigh less. Quality now counts for radiators.
- Solar panels 2 and 3: 90 and 135 kW, and 15 and 30% of that at night.
- Chemical plants 2 and 3: 1.5 and 2.25 times as fast, a half and a quarter of the pollution per batch.
- Construction and logistic robots 2 and 3: 1.5 and 2.25 times as fast and as far on a charge.
- Electric mining drills 2 and 3: 0.75 and 1.125 a second over 7x7 and 9x9 tiles.
- Helium-cooled reactor (90 MW, 1.5 times the heat per uranium cell) and thorium reactor (160 MW) with its own fuel cell (32 GJ), whose spent cells give the uranium-233 back.
- Laser turrets 2 and 3: 1.5 and 2.25 times the damage, reach 27 and 30, 600 and 450 kJ a shot instead of 800.
- Refrigerated chests 2 and 3 (16.7 and 11.1% spoil speed) and cryogenic vaults 2 and 3 (6.7 and 4.4%).
- Prospector radars 2 and 3: range 36 and 54 chunks.
- 23 technologies. Everything but robots upgrades in place with an upgrade planner.
- Saves: nothing removed. Ships in old saves fly slower until their thrusters are upgraded.

Ideas tried and dropped:

- Counting radiators by the piece: impossible with three sizes.
- 250 kJ for the near scan of radar 3: ten redraws of 81 chunks a second.
- Rounding the cooling of each second down: vault 3 came out at 5% instead of 4.4%.
- Letting the game work out weights: most tier 3 items came out at 250 to 840 kg.

Tests, as the subagent ran them:

- `equipment`: 98 passed. Measured: drill speed and area, plant speed, power and pollution, panels by day and night, robot delivery and building times, reactor heat and fuel, neighbour bonus, thorium chain, building both reactors with their helium, turret damage, reach, power and kills, spoil speeds, radar scan rate and survey, voltage, replacement in place, rocket weight.
- `equipment-flight`: 15 passed. Six thrusters of a tier fly exactly as fast as four of the next, at 2.00 fuel a tick each. A small platform with two thrusters 1 flies to Vulcanus at 167 km/s against 229 with the old ones: 1.4 minutes against 1.2. Its tanks were refilled and asteroids removed by the test. Radiators cool in proportion to the tiles they cover, a rare one 1.6 times as much.
- `recipes`, `features`, `space`, `deposits` and `saves.py` (15 passed) have no failures. `cold` passes. `copper` fails two of its four checks ("40 then 0" plates, no sulfur dumped), and fails the same way on the last commit without this part. The likely cause, not checked: the centrifuge now also gives anode slime, which the line in that test does not take away. Not changed here.
- `calc.py`: 10 passed, 2 failed. The two are "every new item has a source" and "a use", and they name only items of other parts.
- One lone laser turret 1 loses to six medium biters, while tiers 2 and 3 win. The test for all three uses four.

Changed after the reviews of the finished code:

- Thorium fuel cells are exempt from the +15% productivity of a dimension, which would have bred uranium-233 from nothing.
- "Zirconium refining" now leads to magnesium.
- The long copper test takes the new byproducts away and passes again (4 of 4).

Known weak points:

- A tier 3 radar charts up to 109 by 109 chunks, about 11,900. That makes a save larger. Not measured.
- A thorium reactor that replaces a running helium-cooled one stands still until it gets thorium cells.

Save compatibility: nothing removed. Tier 1 is the building that existed before, under its old name. Thrusters in old saves have two thirds of their thrust until they are upgraded.

Files: `refractorio/prototypes/equipment.lua`, `equipment-late.lua`, `refractorio/shared/equipment.lua`, `refractorio/scripts/equipment.lua`, `thermal.lua`, `cooling.lua`, `prospecting.lua`, `refractorio/locale/en/equipment.cfg`, suites `equipment` and `equipment-flight`.

## 2026-12-24: Add high-power lines, the platform relay, beams and power cells

Committed: 2026-12-24T03:18:27.968Z

Mod version: 0.1.1 plus parts of 0.2. The version number changes when 0.2 is complete.

Four new voltage tiers, the platform power relay, beams between planets, and power cells that are charged on one planet and used on another.

Built by a subagent on Opus 5.6 from a written brief, then joined and checked in the main session. Every choice is in part W of `docs/decisions-0.2.md`, and every recipe, technology and building with its numbers is in `docs/numbers-0.2.md`.

What a player sees:

- Four new line tiers: extra-high (500 MW), ultra-high (1 GW), superconducting (5 GW), niobium (20 GW). Towers for all, substations for the first two, a transformer to each from the tier below (400 MW and 4%, 1 GW and 4%, 2 GW and 2%, 10 GW and no loss). Indium cuts the helium of a superconducting tower from 40 to 10.
- Platform relay: ground station, relay on a parked platform, receiver anywhere on that planet. 200 MW up, 180.5 MW down. Rubidium relays lose 2% per hop instead of 5%. Relays add up and feed their platform.
- Beams between planets: transmitter (900 MW), caesium transmitter, niobium transmitter (18 GW), receiver (5 GW). A window on the transmitter chooses the planet. Every building shows its state and megawatts.
- Power cells in lead, nickel and lithium (1, 5, 25 GJ), a charger, and generators of 2, 5 and 20 MW.
- Nine new technologies: niobium lines, platform power relay, power beam, long-range, deep-space and niobium power beams, lead, nickel and lithium power cells.

Ideas tried and dropped:

- A receiver measured right after a change of load seemed to give 4% too much: that was its buffer emptying. The test now waits 11 seconds.
- Rebuilding the whole window every second: a click could have been lost. Only its texts change now.
- Settling mixed transmitters by adding up their loads: plain transmitters would then have cut a niobium beam badly.

Tests, as the subagent ran them:

- `power2` 58 passed: limits and 5% overloads at all four tiers up to 21 GW, burnout, supply area, mixed tiers, transformers, upgrade in place, charger, round trip 90.9% at normal and legendary, wear over 79,920 charges each (5.03, 2.04, 0.55%), all planets, empties returned.
- `beams` 37 passed alone, 38 with the shattered planet part: relay 200 in and 180.5 out, two relays, platform gone, back and in flight, curve at 400 and 852 MW delivered, two transmitters, sharing, caesium, mixed, niobium 18 GW giving 16.18 GW, two senders, K 12 (837 MW), K 8 (809 MW), refusals.
- `recipes`, `power`, `space`, `cold`, `features`, `saves.py` (15) pass. `calc.py`: nothing of this part is left in its lists.

Changed after the reviews of the finished code:

- Relay stations and receivers of better quality no longer pass more than 200 MW or 5 GW. Before, a legendary receiver could give more. Two new tests, so `beams` has 40.
- Beam transmitters and receivers weigh 1 t instead of 1.3 to 1.8 t, so a rocket can lift one.

Known weak points:

- Blueprints forget the target of a transmitter.
- Quality towers of the last two tiers feed further than what touches them.
- A quality added by another mod after Refractorio would speed up a charger. It would still use the energy per cell stated, because speed does not change that ratio.

Save compatibility: nothing removed. Existing lines, poles and transformers keep their numbers.

Files: `refractorio/prototypes/power.lua`, `refractorio/shared/power.lua`, `refractorio/scripts/beams.lua`, `relay.lua`, `relay-link.lua`, `refractorio/locale/en/power.cfg`, suites `power2` and `beams`.

## 2026-12-24: Lay out the technologies that join the parts of 0.2

Committed: 2026-12-24T02:25:39.961Z

Mod version: 0.1.1 plus the first parts of 0.2.

- Adds the technologies that tie the coming parts together: extra-high, ultra-high and superconducting lines, landing on the shattered planet, the relict science pack, the gate, and one technology for each of the four dimension metals. Costs and packs are in `docs/numbers-0.2.md` and the choices in Q1 to Q6 of `docs/decisions-0.2.md`. Most of them open nothing yet.
- The relict science pack exists as an item that laboratories and biolabs accept. It cannot be made yet.
- Columbite, zircon, thorite and plutonium ore can be processed once their technology is researched, so every recipe now has a technology.
- Tests: each suite states its own running time in its first line, and the scripts find the mod and write their output without paths that fit one machine only. All 327 recipes are made in the game engine.

Save compatibility: nothing removed.

Files: `refractorio/prototypes/progression.lua`, `refractorio/locale/en/progression.cfg`, `tests/run.py`, `tests/calc.py`, `tests/saves.py`, first lines of the suites.

## 2026-12-24: Add the chemistry of the full periodic table

Committed: 2026-12-24T02:23:49.484Z

Mod version: 0.1.1 plus the first part of 0.2. The version number changes when 0.2 is complete.

The chemistry of the whole periodic table: 36 elements with full production chains and 61 byproducts. Four of the full chains start from ores that only the dimensions will have, and their technologies follow with the gate. The choices are E1 to E61 in `docs/decisions-0.2.md`, and every number is in the new `docs/numbers-0.2.md`.

What a player sees:

- **A tab "Elements"** in the crafting menu, with 115 new items and fluids. Icons carry the chemical symbol.
- **Ores.** Cassiterite and brine wells on Nauvis, heavy mineral sand and chromite on Vulcanus. Columbite, zircon, thorite and plutonium ore exist but are on no planet yet. In old saves the new ores appear in land not yet explored.
- **Mixes.** Iron slag, anode slime, flue dust, granite concentrate, light and heavy rare earths, uranium tailings, fission products, minor actinides, irradiated curium, bittern and rare gas, beside the platinum group metals of 0.1. Ten of a mix give one element that the player picks: 3, 2 or 1 of it, or a 25% chance of 1.
- **Residue.** Centrifuging ore leaves a 10% chance of it. 100 residue give one unit of a main metal, phosphorus, helium, nitrogen or fluorine, 1,000 one unit of a dimension metal.
- **Buildings.** Air separator, gas vent, irradiation chamber, bronze crusher, galvanised pole, galvanised underground pipe, sodium accumulator.
- **Decay.** Eleven radioactive items turn into the next element after 10 to 240 minutes. Cold storage does not slow them.
- **Twelve technologies**, from "Tin and zinc" to "Helium", and 279 recipes. Every solid can be dumped and every gas vented.

Changed from 0.1.1:

- Refining 10 copper gives a 35% chance of anode slime instead of a 10% chance of gold. Ten slime give 3 gold.
- Galena gives zinc concentrate: 0.5 per ten when washed, 1 when centrifuged. The centrifuge adds flue dust 0.3, and chalcopyrite adds anode slime 0.05.
- Magnetite and hematite can be centrifuged, for iron slag.
- Advanced crushing of a metallic asteroid gives 2 nickel. Scrap gives light rare earths 3% and cobalt 2% of the time, and the recycler has 14 result slots instead of 12.
- Advanced circuits and ore centrifuging come after "Tin and zinc".

Under the hood:

- A machine can be stopped for several reasons at once and starts again only when all of them are gone. Before, the last reason replaced the others.
- Each transformer type has its own loss. An overload counts from 1% over the limit, because the statistics read slightly high.
- `scripts/hub.lua` joins the coming parts to the game's events. Empty files for those parts are in place.
- Technologies that were already researched pay out recipes added by an update.

Ideas dropped or replaced on the way:

- Random traces falling out of ore on the belt became the residue recipes, after the gameplay review: a line would have clogged about once an hour.
- Heavy rare earths from xenotime in the ore centrifuge became a second holmium recipe, because the first would have been a loop.
- Radon as a gas became a vial, because gases cannot decay.
- Promethium-147 decaying into samarium was dropped, because it would jam science labs.
- Scandium went from a 5% to a 10% chance, rare gas from 2 to 5 per batch.

Save compatibility: 0.1.1 saves load, and the record of stopped machines is converted. It has not been tried on a real save yet; that test follows when 0.2 is complete.

Tests:

- New suite `recipes`: every recipe of the mod is made once in a real machine. 315 of 327 are. The other 12 belong to the dimension metals, which have no technology yet, and are reported as failures until they do.
- New suite `ores`: the new ores appear on their planets and nowhere else.
- `calc.py` checks that no loop makes an element from nothing, with and without productivity, that every byproduct has an outlet, every item a source and a use, every recipe a technology, and everything a name. Elements whose use comes with the equipment, power and gate parts are still reported.
- `features` no longer makes the recipes itself.

Files: `tools/elements.py`, `tools/materials.py` and `tools/generate.py` (tables, icons, names), `tools/numbers.py`, `refractorio/elements.lua`, `refractorio/materials.lua`, `refractorio/prototypes/substances.lua`, `chemistry.lua`, `chemistry-technology.lua`, `outlets.lua`, `refractorio/shared/`, `refractorio/scripts/hub.lua`, `worlds.lua`, `stops.lua`, locale and tests.

## 2026-12-24: Add the reviewed design for 0.2

Committed: 2026-12-24T02:08:12.437Z

Mod version: 0.1.1 (the mod itself is unchanged)

- Added `docs/design-0.2.md`, the design for 0.2: scope, element sources, equipment tiers, power, the shattered planet, the gate, dimensions, the table screen and saves.
- Two subagents on Opus 5.6 reviewed the first version of that design. The gameplay reviewer (started 01:54 UTC) calculated 17 findings from the documents and game data. The engine reviewer ran experiments in Factorio 2.1.28 on ten questions and found ten more risks. All are settled in `docs/decisions-0.2.md` as R1 to R30.
- Ideas that changed because of the reviews:
  - Random traces on belts became residue, which a recipe turns into the element you choose.
  - Every tier recipe asking for 100 to 200 of each element became three size classes, with far less of the scarce byproducts.
  - Beams with K of 4, 3 and 2 GW became 16, 12 and 8 GW.
  - Cells of 100 MJ, 250 MJ and 1 GJ became 1, 5 and 25 GJ, with a limit on how fast they give it out.
  - A 50 MW relay losing 10% per hop became 200 MW losing 5%.
  - Substations for superconducting and niobium lines were dropped.
  - Shattered planet resources gained ice, carbon, steam, sulfur and copper, so a base can live there.
  - Zirconium, thorium and plutonium each gained a second use.
- `docs/decisions-0.2.md`: added scope (S1 to S8), review findings (R1 to R30), technical limits (T1, T2), three more process choices (P10 to P12), and the changelog choices from the setup thread (C24 to C29).
- `tools/commit.py` can finish merges with a time stamp.

## 2026-12-24: Extend the changelog back to the first day of the project

Committed: 2026-12-24T01:59:42.817Z

Mod version: 0.1.1 (the mod itself is unchanged)

- `CHANGELOG.md` now reaches back to the first day of the project, December 22, 2026. The entries for commits are unchanged and stay at the top.
- Added a table of 26 ideas that shows how each one started, what replaced it, why, and where it stands now, including the ideas that were dropped.
- Added dated entries for the first brainstorm, Deep Systems 0.1.0, the modding primer, both reviews of 0.1, the pause and the draft that was never released, the AI playtester study, the periodic table, the name, the planet split and equipment tiers, the power redesign, and the 0.1.1 build.
- Added the work of all five subagents, with each of their 65 findings and what happened to it.
- Added notes on what could not be recovered.
- `README.md`: the line about the changelog mentions the history.

## 2026-12-24: Start the decision list for 0.2 and add the commit rules

Committed: 2026-12-24T01:53:52.227Z

Mod version: 0.1.1 (the mod itself is unchanged)

- Added `docs/decisions-0.2.md`, the list of every choice made for M while building 0.2. It starts with nine choices about how the work is done (P1 to P9), and 23 from the GitHub setup and version 0.1.1 that M has not confirmed (C1 to C23).
- `CLAUDE.md`: added the rules for commit authors, for time stamps with milliseconds, for calling the owner only M, and for keeping the decision list.
- Added `tools/commit.py`, which writes the same time stamp into the commit message and the changelog entry, and sets the author name.

## 2026-12-24: Add a detailed changelog and the rules for keeping it

Committed: 2026-12-24T01:47:07Z (original time; milliseconds were not recorded)  
Rewritten: 2026-12-24T01:49:30.006Z (author name and time stamps)

Mod version: 0.1.1 (the mod itself is unchanged)

- Added `CHANGELOG.md`, with an entry for every commit so far.
- Added `CLAUDE.md`, with the rules for keeping this changelog, for tests and for releases.
- Added links to both files to `README.md`.

## 2026-12-24: Add Refractorio 0.1.1 with its tests and a README

Committed: 2026-12-24T01:45:41Z (original time; milliseconds were not recorded)  
Rewritten: 2026-12-24T01:49:29.817Z (author name and time stamps)

Mod version: 0.1.1

The first upload of the mod. The files are identical to the 0.1.1 build. This entry describes everything the mod contains at this version. For what changed between 0.1.0 and 0.1.1, see [the mod's own changelog](refractorio/changelog.txt).

### Ores and minerals

- Five minerals replace iron and copper ore on Nauvis: magnetite and hematite (iron), chalcopyrite (copper), galena (lead) and bauxite (aluminium). Magnetite and chalcopyrite are guaranteed in the starting area. Hematite and bauxite appear in dry regions, and galena on high ground.
- Map presets that change iron and copper carry their settings over to the new minerals.
- Vanilla iron and copper ore are now the washed form, called iron concentrate and copper concentrate.
- Uranium, tungsten and holmium ore are renamed uraninite, scheelite and xenotime. Asteroid chunks are named after real asteroid types.

### Ore processing

- **Smelting raw ore:** 4 magnetite or chalcopyrite, or 3 hematite, make one plate.
- **Jaw crusher:** crushes ore, with some stone. Smelting 2.5 crushed ore makes one plate, or 2 for hematite.
- **Ore washer:** turns 10 crushed ore and 100 water into 4 concentrate, or 5 for hematite. It gives stone, plus a little sulfur from copper, silver from lead or gallium from bauxite.
- **Ore centrifuge:** makes the same amount of concentrate with far more byproducts: sulfur and gold from chalcopyrite, silver from galena, gallium from bauxite. Iron ores are not centrifuged.
- **Electrolyser:** makes 2 aluminium from 4 alumina and 1 coal or carbon. It also splits olivine into magnesium, silicon and some iron concentrate.
- **Copper refining:** 10 copper plates become 8, with a 10% chance of 1 gold. Its research opens after the science pack of the first other planet.
- **Stone leaching:** 100 stone and 50 sulfuric acid give small amounts of alumina, lead concentrate, silver and gallium on any planet.
- **Dumping:** a jaw crusher can destroy surplus stone, sulfur, lead concentrate, silver, gold, gallium, magnesium and silicon.

### Changed vanilla recipes

- Batteries use lead instead of iron.
- Advanced circuits need lead, and processing units need gold.
- Basic speed, productivity, efficiency and quality modules need silver.
- Substations need silver and aluminium.
- Flying robot frames and low density structures need aluminium.
- Nuclear reactors need 200 lead, and fusion reactors need 50 platinum group metals.
- Melting iron or copper from lava takes 20 calcite.
- Recycling returns the ingredients of the changed recipes. It leaves out a metal if another recipe makes the same item without it.

### New ways to make existing items

- Costlier versions without the new metals: processing units without gold, low density structures without aluminium, advanced circuits without lead and radiators without aluminium.
- Low density structures from magnesium, and solar panels from silicon or from gallium and silver.
- Promethium science packs from promethium-147, which comes from reprocessing nuclear fuel and decays within an hour.

### Asteroids

- Advanced crushing gives extra results: platinum group metals from metallic chunks (10% chance), ice from carbonic chunks and olivine from oxide chunks.

### Power

- **Voltages:** low, medium and high, each with its own poles. Small poles are low, medium and big poles are medium, and substations and the new high voltage tower are high.
- **Limits:** a network carries at most 10 MW on low, 50 MW on medium and 200 MW on high voltage.
- **Machines:** each has a lowest voltage and also runs on any higher one. On too low a voltage it stops and shows why. Tooltips show the voltage.
- **Wires:** copper wires between different voltages are cut.
- **Transformers:** the LV/MV one carries 20 MW and the MV/HV one 100 MW, in either direction, with a 4% loss.
- **Overloads:** after a warning, an overloaded network loses up to 15% of its poles, which leave ghosts. It does not burn again until its load has dropped, or after ten minutes if the load never drops.
- Platforms are exempt, because they have one built-in supply.

### Prospecting and deep deposits

- **Sampling kit:** drag it over ore within 48 tiles to see what is there and how much.
- **Prospector radar:** surveys the area, marks ore on the map and finds the hidden deep deposits of magnetite, chalcopyrite and galena on Nauvis. A radar covers about 2.7 deposit areas.
- **Deep deposits:** none within 400 tiles of the start. They hold about 3 million ore on average at that distance, and more further out. The same map seed always gives the same deposits.
- **Deep drill:** the only drill that reaches deep deposits.
- **Survey terminal:** sends the ore found so far and the position of the newest deposit to the circuit network.
- **Autonomous survey:** a researched spidertron explores around a radar by itself. Point at it and press Ctrl+Shift+E. It avoids enemy bases and returns when badly damaged.
- **Mining productivity:** still endless, but each level adds less than the last.

### Cold chain

- **Refrigerated chest:** contents spoil at a quarter of the normal speed while powered.
- **Refrigerated wagon:** half speed while a locomotive on the train has fuel.
- **Cryogenic vault:** a tenth of the normal speed, using power and cold fluoroketone.
- **Cooled cargo bay:** for platforms. Half speed if every bay is cooled, and less effect if only some are.
- Cooling never stops spoilage, and it does not affect promethium-147.

### Space platform temperature

- Platforms freeze far from the sun and overheat close to it. The platform hub shows the temperature.
- Freezing or overheating machines run at a quarter speed.
- A hot heat pipe beside a machine keeps it working in the cold. The electric heater warms heat pipes from electricity.
- One radiator covers 150 platform tiles.

### Technologies

- New: ore crushing, ore washing, ore centrifuging, electrolysis, high voltage, copper refining, stone leaching, prospecting, autonomous survey, refrigeration, cooled cargo bay, cryogenic storage, space thermal control and olivine processing.
- Some vanilla technologies now require these. For example, Vulcanus and Fulgora need space thermal control, and uranium processing and assembling machine 3 need high voltage.

### Settings and saves

- Three map settings switch voltage tiers, pole burnout and platform temperature on or off.
- When the mod is added to a running Space Age save, voltage tiers and platform temperature start switched off.
- Saves from Deep Systems 0.1.0 carry over: big poles become high voltage towers, stopped machines restart, and radars survey again.
- A `refractorio` remote interface lets other mods and the tests read survey, deposit and temperature data.

### Tests and repository files

- `tests/run.py`: six test suites that run in the game engine (features, power, deposits, space, copper, cold).
- `tests/saves.py`: opens a 0.1.0 save and a plain Space Age save in the current version.
- `tests/calc.py`: checks recipe loops, recycling, dumps and ore cost per science pack.
- `tests/last-run-*.txt`: results for the 0.1.1 build, 168 passed and 0 failed.
- `README.md`: requirements, installation, layout and how to run the tests.
- `.gitignore`: leaves out Python caches, zip files and `.DS_Store`.

## 2026-12-24: Initial commit

Committed: 2026-12-24T01:43:41Z (original time; milliseconds were not recorded)

- Created the repository with the MIT license.

# Before the repository: 2026-12-22 to 2026-12-24

This part covers the project from its first message to the first commit. It was written afterwards, on December 24, from the project's messages, design documents, review reports, saved builds and work logs. Times are UTC, newest entry first. They come from those records, which were read to the second, so no milliseconds are given here. The owner is called M. Work on 0.2, with its own reviews and choices, is listed with its commits and is not part of this history.

**Who did the work:** M set the goals and made the decisions. Claude did the design, building and testing. Five subagents worked on the project in this period, and all of them were reviewers. Their full reports were still readable and are summarized below. The build work, the periodic table, the modding primer and the study of AI playtesters show no subagents.

**What is missing:** a first attempt to start the two reviews of December 22 was interrupted, and no report from it was found. Files that existed only while the first build was being made were not kept, apart from the source, the tests and the icon script.

## How the ideas changed

| Idea | First version | What replaced it, and why | Where it stands |
| --- | --- | --- | --- |
| Type of mod | Layers of complexity, in the spirit of GregTech | M narrowed it at once: deep systems on top of the normal game, not a punishing overhaul, because one of those already exists | Kept |
| Name | Deep Systems, a working name | Refractorio, picked by M from a list of names ending in "io" | In 0.1.1 |
| Ore use | Better machines need less ore per plate (4, 2.5, 2, then 1.4) | Better machines give more byproducts instead. Both reviewers showed that ore stopped mattering by the middle of the game | In 0.1.1 |
| Mining productivity research | Unchanged from the normal game | Claude proposed a cap. M refused it and chose shrinking gains without end | In 0.1.1 |
| Lava on Vulcanus | 1 calcite per melt | 20 calcite, so that lava is no longer nearly free | In 0.1.1 |
| Large iron deposits | Visible patches | M chose deep iron, then real geology everywhere, then deep iron again. The other Nauvis minerals stay realistic, and the other planets are balanced for play | In 0.1.1 |
| Deep deposits | About 16 per radar in the paused draft | Claude proposed about four. M set two to three | In 0.1.1 |
| Voltage on machines | Each machine accepts a fixed range of voltages | A machine runs on its own voltage or higher, because upgrading a machine in place could stop it | In 0.1.1 |
| High voltage | No limit | Every voltage has a limit. This replaced a proposed rule that generators only feed low and medium voltage | In 0.1.1 |
| Overloads | Could almost never happen | Limits on each cable were proposed and refused by M, who chose that a random share of poles breaks. The share was later capped at 15% | In 0.1.1 |
| Getting more gold | A late recipe that favours gold | M's idea: refine the copper a second time, losing some of it. M first said iron and then confirmed copper | In 0.1.1 |
| Cold on platforms | Machines stop | Machines slow down, so that ships can still make ammunition. Heat was later changed the same way | In 0.1.1 |
| Lithium | Only on Aquilo | A trace on Nauvis was drafted for 0.1, then moved to 0.2 because it had no early use | Planned for 0.2 |
| Materials without a real source | Come as byproducts of other processes. Promethium was to come from uranium fission | M let promethium stay in space. A small amount from spent nuclear fuel was kept beside it | In 0.1.1 |
| End of the game | Separate galaxies to travel between, perhaps on a map of the real Milky Way | Called dimensions, reached through a gate at the shattered planet. The Milky Way map was put off | Planned |
| Travel through the gate | A random chance that the portal breaks on the way home | It breaks only on the way home, and only if the stored power falls short | Planned |
| Gate cost | Each dimension costs double the last | Four times the last, set by M: 2, 8, 32 and 128 GW to hold the gate | Planned |
| Power tiers | Low, medium and high | M called three steps weak. Six tiers, each with a limit set by its material, all leading up to the gate | Planned, first three in 0.1.1 |
| Elements | A handful of real minerals | The full periodic table, at M's request | Planned for 0.2 |
| Tin | In every circuit | Never required. It only makes a cheaper advanced circuit, because it would have blocked the first lab | Planned for 0.2 |
| Superconducting wire | Loses no power | Lossless transformers and transfer between planets, because wires already lose nothing in this game | Planned for 0.2 |
| Gleba and Fulgora | Move sodium and chlorine to Gleba, and gold to Fulgora | Dropped. Without gold on Nauvis the first rocket could not be built | Dropped |
| Luck in dimensions | Random good and bad modifiers, as in Path of Exile maps | Spending rare elements to weight the roll, and a riskier gamble in the style of that game's orbs, were sketched | Not settled |
| Overclocking | Machines on a higher tier run about twice as fast for about four times the power | Proposed by Claude and tested in the engine. M has not decided, so it was left out of 0.1.1 | Open |
| AI players as testers | Let AI agents judge how much fun the mod is | A study found them useful for finding where players get stuck, weak at judging fun, and costly. M wanted to talk about it further | Not taken up |
| Enemies that attack only high voltage poles | An example from a talk about what scripts can do | Possible with a script, but not taken further | Not planned |

## 2026-12-24: The project moves to GitHub

- **01:42** M asked for a GitHub repository.
- **01:43** M created it, public and with an MIT license. A private one had been suggested, and M chose to keep it public.
- **01:46** M asked for a README, a changelog with the details of every commit, and then version 0.2 with every choice written down.
- The commits that followed are listed in the first part of this file.

## 2026-12-23: Refractorio 0.1.1 built

Started 02:34:56, handed over 02:53:18. This is the second build, and the first under the name Refractorio. Its contents are listed under the commit "Add Refractorio 0.1.1 with its tests and a README".

**M's answers to the second review, 02:34:** two to three deep deposits per radar, and yes to the fixes for iron, overloads, gold, Vulcanus, rarity, lithium, and lead and silver. Copper was not named, and was taken as a yes. The voltage finding had already been settled by the power redesign.

**Changed since 0.1.0:**

| What | 0.1.0 | 0.1.1 |
| --- | --- | --- |
| Limits per network | 10 MW low, 60 MW medium, none on high | 10, 50 and 200 MW |
| Transformers | 10 and 60 MW | 20 and 100 MW |
| Big poles | High voltage | Medium voltage. A new aluminium tower and substations carry high voltage |
| Machine voltage | A fixed range | Its own voltage or higher |
| Magnetite per plate: raw, crushed, washed, centrifuged | 4, 2.5, 2, 1.4 | 4, 2.5, 2.5, and iron is no longer centrifuged |
| Calcite to melt lava | 1 | 20 |
| Mining productivity | 10% per level | 10%, 7.5%, 6%, 5%, down to 2.5% at level 10 and 0.6% at level 50 |
| Freezing and overheating machines | Stop | Run one period in four, which speed modules cannot cancel |
| Sulfur per craft of centrifuged copper ore | 2 | 0.4 |

- **New:** hidden deep deposits, the deep drill, copper refining, stone leaching, the cooled cargo bay, a radiator without aluminium, and dumping for every byproduct.
- **Chosen by Claude while building:** advanced circuits use lead, basic modules use silver, metals that existed only on Nauvis can be leached from stone, and the machines needed to settle a planet run on medium voltage.
- **Fixed during the build:** networks burning out again and again, faults in long runs in the cold, and faults in the save tests.
- **Tests:** 168 checks passed and none failed: 146 in the engine, 7 on recipes and 15 on saves.
- **Simulations:** a radar found 2.6 deep deposits on average, from 1 to 4. A copper line ran for two hours without jamming and made 4,493 plates and 173 gold. Science packs cost 2.0 to 2.4 times the ore of the normal game, and 2.5 to 2.8 times with foundries.
- **Not tested:** artwork, feel, multiplayer, a full playthrough, a large old save, and whether an unheated ship survives real asteroids.
- **Still to do from the reviews:** a warning when small poles are replaced one at a time, and hints from the sampling kit.

## 2026-12-23: Power rebuilt around the gate

02:21 to 02:36, design only.

- **02:21** M called low, medium and high weak. Claude proposed six tiers and overclocking.
- **02:22** M asked what refining has to do with voltage. It is a game rule, not physics, so the link was explained and kept.
- **02:23** M chose a maximum for each type of line, with the whole system leading up to the power needed for dimensions.
- **02:26** M set the order: power lines, power through a space platform or space elevator, power between planets limited by distance, power as far as the shattered planet, and at the very end a Dyson sphere built with all the dimensions.
- **02:29** The redesign was ready. Six tiers carry 10 MW, 50 MW, 200 MW, 500 MW, 1 GW and 5 GW, and niobium raises the last to 20 GW. The gate's stored charge leaks away, so it takes at least 2 GW to hold it.
- Tests in the engine showed that overclocking, charging a gate and sending power through a platform all work.
- **02:31** M accepted it as a first version. **02:32** M raised the cost of each further dimension from double to four times the last, and confirmed that reading at 02:35.
- **Still open:** overclocking, and whether the Dyson sphere starts after the third dimension or after all four.

## 2026-12-23: Elements split between planets, and equipment tiers

02:11 to 02:39, design only.

- **02:11** M asked that no core planet can run every production chain, and that dimensions supply the high-end elements. Niobium, zirconium, thorium and plutonium went to the dimensions. M then asked for a map of elements by planet.
- **02:16** M asked how anyone reaches Vulcanus if rockets need its titanium. A check of every trip found seven loops of that kind. The new rule is that the first version of anything a trip needs uses only elements already within reach.
- The same check ended the idea of moving gold to Fulgora, and sodium and chlorine to Gleba.
- **02:19** M asked for tiny amounts on Nauvis, so that nothing blocks progress, and for equipment in tiers. **02:20** Quality goes on top, and tier 2 is impractical to build before its planet is reached.
- Tiers were drafted for 12 kinds of equipment. Each tier is 50% stronger than the last. One tier 2 thruster would take about 28 hours from the Nauvis traces, against under two minutes from its own planet.

## 2026-12-23: Named Refractorio

- **01:49 to 01:52** M suggested spending unused elements to weight the random modifiers of dimensions, and then a gamble in the style of Path of Exile orbs. Both were sketched and kept for later.
- **01:56** M asked for a name ending in "io". The options were Refractorio, Extractorio, Elementorio, Stratorio, Periodio, Voltio, Lodio, Orio, Dimensio, Riftorio and Oganessio.
- **01:58** M picked Refractorio. None of the 26,388 mods on the official portal used the name.

## 2026-12-23: The full periodic table designed and reviewed

- **00:06** M asked which real elements could be useful, and then for the full periodic table.
- **00:13** The first catalogue covered 118 elements: 36 with full production chains, 61 as byproducts and 21 in name only, because they decay too fast or are too scarce to use.
- **00:20** M accepted four choices: byproducts are optional, they arrive in 13 mixes, the 21 are found with a particle accelerator, and all elements arrive in one build.
- **00:21 to 00:25** One subagent reviewed the design, as described below.
- **02:31** M accepted all 14 fixes. They were in the design by 02:36. Red mud was dropped as a mix and irradiated curium was added, so there are still 13. Each of the 61 byproducts now has exactly one job, and no stage of the game newly requires more than three elements.

### Subagent: element reviewer (Opus 5.6), report at 00:25:50

It read the design, the source of 0.1, the game data and the modding documentation. It did not run the game. M accepted every fix.

| No. | Finding | Severity | Fix |
| --- | --- | --- | --- |
| 1 | Several chains need themselves to start, such as chlorine, which needs plastic to be made and makes plastic | Critical | Basic items keep their recipes, and new elements go into better versions |
| 2 | Tin in every circuit, and zinc in pipes and poles, block the first minutes | Critical | Tin is never required, and basic pipes and poles stay as they are |
| 3 | Splitting a mix jams on the elements nobody wants | Critical | Each needed element gets its own recipe, and every separated element can be dumped |
| 4 | Landing on another planet can strand the player | Critical | A small local source or another recipe for every element a rocket needs |
| 5 | Superconducting wire improves nothing, because wires lose no power | Critical | Lossless transformers and better transfer between planets |
| 6 | Some optional elements are really required, such as protactinium for thorium fuel | Major | Protactinium joins the thorium chain, and drilling mud only adds speed |
| 7 | Nauvis needs about ten kinds of deposit before the first platform, against about five in the normal game | Major | At most two or three newly required elements per stage |
| 8 | The 61 bonuses overlap. Seven elements improve magnets | Major | One short upgrade ladder per job, and one job per byproduct |
| 9 | Some uses do nothing, such as control rods or longer signal range | Major | Those uses are replaced, and each row says how it is built |
| 10 | Decay and irradiation give one item for one item, which does not fit several of the chains | Major | An irradiation chamber with ordinary recipes |
| 11 | Returned catalysts can be raised in quality for free | Major | Catalysts are exempt from quality and productivity |
| 12 | Recycling can create rare elements | Major | Recycling follows the mod's recipes and leaves the rare metal out |
| 13 | Gold and fluorine arrive too late for steps that need them | Major | Some gold from the centrifuge at the start, and no fluorine for basic uranium |
| 14 | Cold storage would slow radioactive decay | Minor | Every radioactive item is exempt |

It also listed plain errors, which were corrected. Hassium lasts about 46 seconds and not 16, gallium was listed under the wrong residue, and several byproducts had no mix.

Finding 12 led to a check of the mod itself. In 0.1.0 a recycled battery returned iron that never went into it. That was fixed in 0.1.1.

## 2026-12-23: AI playtesters studied

- **00:03** M asked for automated tests, which became a fixed step of the process. FactorioTest was looked at and not tried.
- **00:04** M asked whether AI agents could play the mod and say how fun it is.
- **00:06** The answer: agents have finished the normal game in runs their makers reported, no run on an overhaul mod was found, and their ratings of fun are not reliable. A run would cost very roughly 25 to 115 dollars.
- **00:09** M found the cost relatively high and wanted to talk further. Simulations with ready-made factories, which need no AI, went into the test plan instead.

## 2026-12-23: Second review of 0.1

Requested by M on December 22, so that 0.1 got a review of its own. The two subagents started at 00:03:38 and 00:03:44. They worked separately from a brief with every decision so far, the source of the paused draft and the game data. Neither ran the game. M settled the results at 02:34.

The two reports were combined into ten findings:

| No. | Finding | Raised by | What happened |
| --- | --- | --- | --- |
| 1 | Centrifuged copper makes far more sulfur than anything uses, and the line jams | Both | Less sulfur, and every byproduct can be dumped |
| 2 | Voltage stops mattering once everything runs on high | Both | A limit on every voltage |
| 3 | One radar covers about 16 deep deposits with some 65 million ore | Both, in part | Two to three per radar, further out, and only the deep drill reaches them |
| 4 | Better machines do nothing for iron, and hematite equals magnetite once crushed | Both | No centrifuging of iron, and more iron from hematite |
| 5 | An overload blacks out the whole base, and robots rebuild it only for it to burn again | Both | At most 15% of poles, ghosts left behind, and no second burnout until the load drops or ten minutes pass |
| 6 | Copper refining comes too early and makes gold too cheap | Both | It opens after the first other planet and gives less gold |
| 7 | Ships can be stuck overheating at Vulcanus | Fable 5.2 | Heat slows machines, and one radiator needs no aluminium |
| 8 | Lead, aluminium, silver and gallium come only from Nauvis | Fable 5.2 | Stone leaching on any planet |
| 9 | Trace lithium has no use before Aquilo | Both | Moved to 0.2 |
| 10 | Lead and silver have too few uses | Both, in part | Lead in advanced circuits, silver in basic modules |

### Subagent: Opus 5.6, report at 00:08:10, 12 findings

1. Copper jams on sulfur, and a steel chest fills in about five minutes. *Fixed, see 1.*
2. Deep deposits remove the ore pressure they were meant to add. *Fixed, see 3.*
3. A base on high voltage alone beats everything else. It proposed limits on what generators can feed. *Solved another way, see 2.*
4. Copper refining with productivity or quality modules makes copper from nothing. *Both are barred from the recipe.*
5. Copper refining makes the gold-free processing unit and the centrifuge pointless. *Fixed, see 6.*
6. Better machines do nothing for iron. *Fixed, see 4.*
7. An overload means a near-total blackout. With 20% of poles lost, a line of 28 survives 0.2% of the time. *Fixed, see 5.*
8. At a quarter of the speed, cold may be cheap to ignore near Aquilo. *Kept at a quarter. A test showed about two magazines of ammunition a minute.*
9. Trace lithium has no use. *Moved to 0.2.*
10. Replacing small poles one at a time may leave the line disconnected. *Still to do.*
11. One cooled cargo bay cools a whole platform of any size. *The effect now follows the share of cooled bays.*
12. Radiators are a flat tax, and the status text asks for more than needed. *Left as it is.*

### Subagent: Fable 5.2, report at 00:11:03, 15 findings

1. Copper refining becomes a source of free copper and gold, and a way to raise quality. *Productivity and quality are barred from the recipe.*
2. Only stone has an outlet, so every other byproduct jams its line. *Fixed, see 1.*
3. Processing iron further has no purpose. *Fixed, see 4.*
4. Voltage disappears once substations arrive. It proposed medium voltage for substations. *Solved another way, see 2.*
5. A burnout is a hunt for poles by hand, or a silent loop of robots. *Fixed, see 5. Its idea of exempting turrets was not taken up.*
6. Overheating stops fuel production, and the cure exists only on Nauvis. *Fixed, see 7.*
7. Four metals are locked to Nauvis. *Fixed, see 8.*
8. Big drills, quality and foundries still cut ore use several times over. *Big drills cannot reach deep ore. The rest is watched in the ore cost test.*
9. Trace lithium has nothing to be spent on. *Moved to 0.2.*
10. Hematite is magnetite in another colour. *Fixed, see 4.*
11. Deep deposits never need replacing, and deep galena is not needed. *Fewer deposits. Deep galena was kept.*
12. Prospecting is a timer and not a decision. *A hint from the sampling kit is still to do.*
13. Radiators and the cooled bay are flat taxes. *Changed for the bay, left as it is for radiators.*
14. A speed penalty can be cancelled with speed modules. *Machines run one period in four instead.*
15. The calcite cost of lava does not hold anyone back. *Accepted as a cost in transport, to be tuned through play.*

## 2026-12-22: Development paused, and a draft that was never released

- **23:53** M had not realised that development had started, and thought this was still brainstorming.
- **23:54** M paused it and set the order that has applied since: brainstorm, then adversarial review, then development.
- **23:56** The unfinished work was saved as a draft of Deep Systems 0.1.1. It was never released.
- **Tested in the draft:** lava at 20 calcite and mining productivity with shrinking gains.
- **Written but not tested:** machines on their own voltage or higher, big poles and high voltage as a separate technology, smaller surface patches, deep deposits with a deep drill, and trace lithium from bauxite.
- Most of it went into 0.1.1 later, with other numbers. The lithium was left out, and big poles became medium voltage.

## 2026-12-22: First review of 0.1 and its findings

- **23:35** M asked for two adversarial reviews by subagents, one on Opus 5.6 and one on the newest Fable, which was 5.2.
- **23:41** Both were in. Eight plain errors were fixed before 0.1.0 was handed over.
- **23:46** M did not see the distance to the shattered planet as a problem, because it is part of the normal game. That finding moved to the plans for 0.2, and M asked for a new review of 0.1 alone.
- **23:47** M asked for power transfer between planets with diminishing returns, and for charged cells with several battery types.
- **23:48** M rejected the finding about a broken gate. The gate was only ever meant to break on the way home, and that rule had been left out of the text the reviewers read.
- **23:49 to 00:02** M went through the seven findings that were left. The results are in the table of ideas above.

**The eight errors fixed in 0.1.0:**

- An unconnected pole of the right voltage let a machine run on the wrong network.
- Rockets could not be built on other planets, because gold and aluminium came only from Nauvis. Costlier recipes without them were added.
- Low density structures cast in a foundry skipped the aluminium.
- Stone from crushing had no outlet and could jam the line.
- Refrigerated storage could be placed on platforms.
- The survey terminal did not notice ore being mined out.
- Adding the mod to an existing save could black out the base. Voltage and platform temperature now start switched off there.
- Removing the ore settings of the normal game could break other planet mods.

### Subagent: Opus 5.6, report at 23:39:39, 12 findings

1. Everything after 0.1 sits behind a flight of about 3.7 hours each way. *Moved to 0.2. M sees the distance as part of the normal game.*
2. Power made at home cannot reach the gate. *Led to power between planets and charged cells.*
3. One unconnected pole bypasses voltage. *Fixed in 0.1.0.*
4. Gold strands a player who lands without supplies. *Fixed in 0.1.0.*
5. Foundries and lava erase the mineral system. *The missing aluminium was fixed in 0.1.0, and the ore and lava costs in 0.1.1.*
6. Gold gets stuck behind copper with late machines. *Led to copper refining.*
7. Free travel undermines power and automation. *Open, for the dimensions.*
8. Random dimensions reward trying again instead of building. *Open, for the dimensions.*
9. A broken gate can strand people. *Rejected, because the rule was missing from the text.*
10. Prospecting tells players what the map already shows. *Led to hidden deep deposits. The terminal was fixed in 0.1.0.*
11. The cold chain misses the trip from Gleba by platform. *Led to the cooled cargo bay.*
12. Adding the mod to an existing save causes a blackout. *Fixed in 0.1.0.*

### Subagent: Fable 5.2, report at 23:41:01, 12 findings

1. A broken gate strands the player. *Rejected, as above.*
2. Ore use falls with progress and then reaches zero. *Led to byproducts instead of savings, dearer lava and slower mining productivity.*
3. Prospecting solves no problem. *Led to hidden deep deposits.*
4. Byproducts jam every ore line. *Stone was given an outlet in 0.1.0, and everything else in 0.1.1.*
5. Rockets need gold everywhere, and it exists only on Nauvis. *Fixed in 0.1.0.*
6. Voltage is a rebuild tax, and overloads almost never happen. *Changed in 0.1.1.*
7. Stored power does not make each trip cost something. *Later answered by a gate that leaks its charge.*
8. 0.2 sits beyond the end of the game. *Moved to 0.2, as above.*
9. Freezing can kill ships, and breaks existing saves. *The saves were fixed in 0.1.0, and cold slows machines since 0.1.1.*
10. The engine cannot do some of the random modifiers per dimension. *Open, for the dimensions.*
11. The cost of the scripts grows with the size of the base. *No decision was recorded.*
12. Some content has little use, and removing ore settings may break other mods. *The ore settings were fixed in 0.1.0, and hematite was improved in 0.1.1. For the rest, no decision was recorded.*

## 2026-12-22: Modding primer written

- **23:41** M asked for a document on how Factorio mods work and what limits them, compared with Quake 2.
- **23:44** It was ready. Factorio mods are Lua on top of a closed engine, while Quake 2 let modders rewrite the game rules in C. Quake 2 wins on freedom, and Factorio on running many mods together.
- It led to a talk, from 23:55 to 23:59, about scripts that make an object act on its own, and about how far enemy behaviour can be changed.

## 2026-12-22: Deep Systems 0.1.0 built

Started 23:24:06, handed over 23:48:40. This is the first build, under the working name.

- **Preparation:** each idea was checked against the modding documentation and on a real Factorio 2.1.28 server.
- **Minerals:** magnetite, hematite, chalcopyrite, galena and bauxite, with crushing, washing, centrifuging and electrolysis. The better the machine, the less ore per plate.
- **Power:** low, medium and high voltage, transformers with a 4% loss, and poles that burn out when a network is overloaded.
- **Prospecting:** sampling kit, prospector radar, survey terminal and spidertrons that explore.
- **Cold chain:** refrigerated chest at a quarter of the normal spoil speed, wagon at half and cryogenic vault at a tenth.
- **Space:** platforms that freeze or overheat, heaters, radiators, and extra materials from asteroids.
- **Artwork:** the icons were drawn by a script.
- **Tests:** scripted tests in the game engine. Nobody had played it. No count of its checks was found.

## 2026-12-22: The first brainstorm

23:17 to 23:35.

- **23:17** M's first idea: a Factorio mod that adds layers of complexity, like GregTech. A minute later, deep systems on top of the normal game instead of a punishing overhaul.
- **23:18 to 23:21** Power and ore processing first, with real minerals and perhaps the whole periodic table later. Ore use goes up so that exploring stays worthwhile. The challenge is automating the move further out, with radars and exploring spidertrons.
- **23:21 to 23:23** Space Age is included, with space minerals based on what is really known. Cooling slows spoilage and never ends it. Platforms freeze near Aquilo, and Claude added overheating near the sun.
- **23:23** M asked for a first version, to be improved step by step up to 1.0.
- **23:24 to 23:26** Materials without a real source become byproducts. Promethium is still collected on the way to the shattered planet, where players can land and build. That landing was set for 0.2.
- **23:27 to 23:34** Separate galaxies became dimensions, reached through a gate at the shattered planet. They have random modifiers and free travel both ways, and power is the price of getting there.
- **23:29** M asked for the ideas in a document. The first design outline was shared a minute later.
- **Put off:** spidertrons that place an outpost blueprint, and the real Milky Way as the map.
