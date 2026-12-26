# Refractorio

A Factorio mod that layers deeper systems onto Space Age:

- the full periodic table: 36 elements with production chains, and 61 byproducts with a job each. The particle accelerator for the other 21 is finished but switched off until 0.3
- six voltage tiers with limits and transformers, power relayed through orbit, beams between planets, and power cells to ship
- better versions of thrusters, reactors, robots and more, on top of quality
- overclocking with speed modules: two of level 3 run a machine at twice the speed for four times the power
- prospecting, a cold chain that slows spoilage, and space platforms that freeze far from the sun and overheat close to it
- a shattered planet to land on, and a gate there to build. Charging it, and what lies beyond it, is finished but switched off until 0.3

Current version: 0.2.11. See the [detailed changelog](CHANGELOG.md), or the [short one shown in the game](refractorio/changelog.txt).

## Requirements

- Factorio 2.1 with the Space Age expansion
- Not compatible with `deep-systems`, the mod's earlier name. Remove it first. Saves made with version 0.1.0 carry over, but back them up before opening them.

## Install

Copy the `refractorio` folder into your Factorio `mods` folder (`%APPDATA%\Factorio\mods` on Windows), then start the game. To build a zip instead, run this from the top of the repository:

```
git archive --format=zip -o refractorio_0.2.11.zip HEAD refractorio
```

In a new game everything is on. When added to an existing Space Age save, voltage tiers, platform temperature and radiation start switched off. You can turn them on in the mod settings.

## Layout

- `refractorio/`: the mod
- `docs/`: the design of 0.2, every choice made while building it, all its numbers, and a list for playtesting
- `tools/`: scripts that write the element tables, icons and numbers, and make commits
- `tests/`: automated tests that run in the game engine
- `CHANGELOG.md`: every change, commit by commit, and the history of the project before the first commit
- `CLAUDE.md`: rules for the changelog, tests and releases

Prototype names keep the `ds-` prefix from Deep Systems so that old saves load.

## Tests

The scripts need Python 3 and a headless Factorio server with Space Age data.

| Script | What it checks |
| --- | --- |
| `tests/run.py [suite ...]` | Every suite in `tests/refractorio-test/suites`, each in its own game |
| `tests/saves.py` | Opening a 0.1.0 save and a plain Space Age save |
| `tests/update-save.py <folder of the old mod> [fixture]` | Opening a 0.1.1 save with ships at the shattered planet, a 0.2.0 save with an open dimension, a 0.2.2 save with overclocked machines, or a 0.2.4 save with a running particle accelerator |
| `tests/calc.py` | Recipe loops, recycling, names, pictures, outlets and ore cost per science pack (needs numpy and scipy) |
| `tests/playthrough/` | A scripted player, a ship, the technology tree and the ores on many maps. See the [README](tests/playthrough/README.md) there |

They use the `refractorio` folder of this repository, or what `MOD` points to. `OUT` is the folder they write to. `BEYOND=1` turns on what waits for 0.3 behind the gate. The suites `gate` and `dimensions` do that by themselves.

```
FACTORIO=/path/to/factorio python3 tests/run.py
```

Some paths are still fixed inside the scripts and have to match your machine:

- `saves.py` and `calc.py` expect Factorio at `/tmp/w/fac/opt/factorio`.
- `saves.py` also needs the old `deep-systems_0.1.0.zip`, which is not in this repository.
- `calc.py` also needs a data dump of the game without the mod at `/tmp/w/vanilla.json`.

The `last-run-*.txt` files hold the results for the 0.2.11 build.

## License

[MIT](LICENSE)
