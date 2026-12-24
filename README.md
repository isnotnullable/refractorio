# Refractorio

A Factorio mod that layers deeper systems onto Space Age: real minerals with byproducts, voltage tiers and transformers, prospecting, a cold chain that slows spoilage, and space platforms that freeze far from the sun and overheat close to it.

Current version: 0.1.1. See the [detailed changelog](CHANGELOG.md), or the [short one shown in the game](refractorio/changelog.txt).

## Requirements

- Factorio 2.1 with the Space Age expansion
- Not compatible with `deep-systems`, the mod's earlier name. Remove it first. Saves made with version 0.1.0 carry over, but back them up before opening them.

## Install

Copy the `refractorio` folder into your Factorio `mods` folder (`%APPDATA%\Factorio\mods` on Windows), then start the game. To build a zip instead, run this from the top of the repository:

```
git archive --format=zip -o refractorio_0.1.1.zip HEAD refractorio
```

In a new game everything is on. When added to an existing Space Age save, voltage tiers and platform temperature start switched off. You can turn them on in the mod settings.

## Layout

- `refractorio/`: the mod
- `tests/`: automated tests that run in the game engine
- `CHANGELOG.md`: every change, commit by commit, and the history of the project before the first commit
- `CLAUDE.md`: rules for the changelog, tests and releases

Prototype names keep the `ds-` prefix from Deep Systems so that old saves load.

## Tests

The scripts need Python 3 and a headless Factorio server with Space Age data.

| Script | What it checks |
| --- | --- |
| `tests/run.py` | Features, power, deposits, space, copper and cold storage, each in its own game |
| `tests/saves.py` | Opening a 0.1.0 save and a plain Space Age save |
| `tests/calc.py` | Recipe loops, recycling and ore cost per science pack (needs numpy and scipy) |

Set `MOD` to the absolute path of the mod folder or zip:

```
MOD="$PWD/refractorio" FACTORIO=/path/to/factorio python3 tests/run.py
```

Some paths are still fixed inside the scripts and have to match your machine:

- `saves.py` and `calc.py` expect Factorio at `/tmp/w/fac/opt/factorio`.
- `saves.py` also needs the old `deep-systems_0.1.0.zip`, which is not in this repository.
- `calc.py` also needs a data dump of the game without the mod at `/tmp/w/vanilla.json`.

The `last-run-*.txt` files hold the results for the 0.1.1 build.

## License

[MIT](LICENSE)
