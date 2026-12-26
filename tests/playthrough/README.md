# Automated playthroughs

These scripts play the mod, and plain Space Age for comparison, before M does. They look for what the recipe and script tests can't see: walls, long waits, lines that block, ships that don't come home. The results of the last run are in `tests/last-run-playthrough.txt`.

| Script | What it does |
| --- | --- |
| `play.py name [seed=] [hours=] [spm=] [biters=true] [mod=none]` | A scripted player builds a factory from nothing to the rocket silo technology and writes down when each step was done and what it waited for |
| `bases.py mod.json [planet ...]` | A base for the science pack of each planet, planned by `economy.py`, runs in the game |
| `fly.py name [to=vulcanus] [radiators=] [mod=none]` | A ship that lives off asteroids flies between Nauvis and a planet |
| `tree.py mod.json [vanilla.json]` | Walks the technology tree: can everything be made with what a player has by then? |
| `economy.py mod.json vanilla.json [item ...]` | Raw material, machines, power and rockets for 60 science packs a minute, and what piles up |
| `economy.py mod.json vanilla.json stranded` | What a player can make on each planet without supplies |
| `ores.py <mod folder or none> seed ...` | How far away the nearest ores are |

The `.json` files come from `factorio --dump-data`. `FACTORIO` is the game's folder and `OUT` the folder for results.

What is simplified:

- In `play.py` the map, ore patches, drills, machines, power, voltage and research are the game's own. Items go to a shared stock instead of belts, and biters are off unless `biters=true`, which counts those that reach the factory and removes them. Building takes a fixed time for each machine. The player stops at the rocket silo technology.
- In `fly.py` flight, asteroids, turrets, collectors and temperature are the game's own. A script does the work of the inserters, and power is given.
- In `bases.py` machines, recipes, voltage and freezing are the game's own. A script does the work of the inserters. Power, heat, nutrients as fuel and the raw materials of the ground are given, lightning does no harm, and items in the shared stock don't decay.
- `economy.py` leaves out modules and quality.

Seeds that lie next to each other give nearly the same map, so choose seeds that are far apart.
