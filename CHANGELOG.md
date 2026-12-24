# Changelog

Every commit in this repository, newest first, with the details of what it changed. Each heading is the commit's exact title. Merge commits are left out, because they only join commits that are already listed.

The shorter list of changes for players, which the game shows, is in [refractorio/changelog.txt](refractorio/changelog.txt).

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
