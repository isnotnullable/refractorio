# Refractorio 0.2: design

This version includes the settled findings of two reviews (R1 to R30 in `decisions-0.2.md`). Everything here builds on the periodic table design and the power design that M accepted on December 23. Where those left something open, this file fills it in, and `decisions-0.2.md` lists the choice.

**Since 0.2.1, everything beyond the gate waits for 0.3**, as M decided: the opening in section 7, the dimensions in section 8, tier 7 lines and niobium beams, tier 4 equipment, and all uses of the four dimension metals. They are built and tested, but switched off. Part K of `decisions-0.2.md` has the details. **Since 0.2.4 charging the gate waits as well:** in 0.2 it is only built. **Since 0.2.5 the particle accelerator and its 21 discoveries wait too.**

## 1. Scope

In 0.2:

1. All 97 usable elements: 36 full chains and 61 byproducts with one job each (five are also used in the accelerator), arriving in 13 mixes. Traces of every full-chain element on Nauvis.
2. Equipment tiers, with quality on top.
3. A periodic table screen, and a particle accelerator that finds the 21 elements that exist in name only.
4. Voltage tiers 4 to 6 and the niobium line, the platform power relay, beams between planets and shipped power cells.
5. The shattered planet as a place to land, with its own resources, science pack and technologies.
6. The gate, and four dimensions with random modifiers, one for each of niobium, zirconium, thorium and plutonium.
7. Overclocking with speed modules: every 1% of speed costs 3% of power, so two modules of level 3 give twice the speed for four times the power (since 0.2.3, part O of `decisions-0.2.md`).

Left for later: the Dyson sphere, dimensions beyond the fourth, the corruption gamble, outposts placed by spidertrons, the Milky Way map, freezing belts and pipes in space, a dimension science pack.

## 2. Rules every part follows

- Basic items keep their recipes. The first version of anything a trip needs uses only elements at home in places already reachable. New elements make better or cheaper versions.
- One mix per source. Splitting a mix gives the wanted element plus residue. Every mix, byproduct and residue can be dumped or vented.
- Catalysts come back from 99 runs in 100, since 0.2.9 by M's decision. No bonus applies to the catalyst, and their recipes take no quality modules.
- Recycling follows the mod's recipes and never returns something a cheaper recipe leaves out.
- Radioactive items ignore cold storage, from one list.
- Prototype names start with `ds-`.

## 3. Elements

### Sources

| Source | Machine | Gives |
| --- | --- | --- |
| Crushed magnetite or hematite | Ore centrifuge | Concentrate, iron slag |
| Crushed chalcopyrite | Ore centrifuge | Concentrate, sulfur, gold, a little anode slime |
| Copper plates | Electrolyser (copper refining) | Copper, anode slime. The slime is split for gold |
| Crushed galena | Ore centrifuge | Lead concentrate, zinc concentrate, silver, flue dust |
| Cassiterite, new, Nauvis high ground | Crusher, washer, centrifuge | Tin concentrate; granite concentrate from the centrifuge |
| Brine wells, new, Nauvis dry regions | Pumpjack, chemical plant | Salt and bittern |
| Heavy mineral sand, new, Vulcanus | Crusher, electrolyser with chlorine and magnesium, or with calcium at half the yield | Titanium, scandium |
| Columbite, zircon, thorite, plutonium ore, new, one per dimension | Crusher, then centrifuge or electrolyser | Niobium and tantalum; zirconium and hafnium; thorium; plutonium |
| Chromite, new, Vulcanus | Crusher, foundry with carbon | Chromium |
| Calcite | Electrolyser | Calcium |
| Scrap | Recycler | Adds light rare earths and cobalt |
| Xenotime | Chemical plant | Holmium ore and heavy rare earths |
| Spoilage | Chemical plant | Phosphorus |
| Air | Air separator, new | Nauvis: oxygen, argon, a trace of nitrogen, rare gas. Gleba: nitrogen in bulk. Aquilo: helium |
| Water | Electrolyser | Hydrogen, oxygen |
| Metallic asteroid chunks, advanced crushing | Crusher | Adds nickel; platinum group metals as now |
| Uraninite | Centrifuge | Uranium tailings |
| Spent fuel cells | Centrifuge | Fission products and minor actinides |
| Curium, thorium, bismuth, neptunium | Irradiation chamber, new | Irradiated curium, protactinium, polonium, plutonium-238 |
| Crushed Nauvis ore or platinum ore | Ore centrifuge | Now and then a random rare element |

### Traces

Changed in 0.2.7, by M's decision: a trace comes at random and lands on the belt. One centrifuging of ten ore in 1,000 gives one of the 15 planet and space elements (not promethium), and one in 10,000 one of the four dimension metals. Gases come in a barrel. Sorting them out is the player's puzzle, and every solid trace can be dumped. Splitting ten of a mix still gives 0.1 residue, and 100 residue give one random element.

### Splitting

A split takes 10 of a mix for 5 seconds, in the ore centrifuge (bittern: chemical plant, rare gas: air separator). Common elements give 3, uncommon 2, scarce 1, and very scarce a 25% chance of 1.

### Radiation

Added in 0.2.8. Radioactive items harm a player within 8 tiles, most of all when carried. What decays faster harms more. Harm grows with the square root of the amount, up to 20 health a second, and the first point a second is harmless. Armour takes away 10% to 80%. Lead-lined chests, reactors and irradiation chambers keep it in, and tanks and spidertrons keep it out. The numbers are N1 to N32 in `decisions-0.2.md`.

## 4. Equipment tiers

Each tier is 1.5 times as strong as the one below. Thruster tier 1 is weakened to two thirds of today. What a tier costs of each full-chain element:

| Class | Tier 2 | Tier 3 | Tier 4 | Equipment |
| --- | --- | --- | --- | --- |
| Large | 100 | 150 | 200 | Thruster, reactor, prospector radar |
| Medium | 20 | 30 | | Radiator, chemical plant, mining drill, vault |
| Small | 5 | 8 | | Turret, chest, robot, solar panel, cell |

A byproduct in a tier recipe costs 10, 5 or 2 for large equipment, by how scarce it is, and 1 or 2 for the others.

| Equipment | Tiers | Also improves |
| --- | --- | --- |
| Thruster | 1 to 4 | Less fuel for the same thrust |
| Radiator | 1 to 3 | Tiles covered; lighter |
| Power cell | 1 to 3 | Lighter, lasts more charges |
| Solar panel | 1 to 3 | Tier 2 and 3 give some power at night |
| Chemical plant | 1 to 3 | Less pollution |
| Construction and logistic robot | 1 to 3 | Speed |
| Electric mining drill | 1 to 3 | Area |
| Nuclear reactor | 1, 3, 4 | Fuel value of its own fuel |
| Laser turret | 1 to 3 | Less power per shot |
| Refrigerated chest and vault | 1 to 3 | Slower spoilage, never stopped |
| Prospector radar | 1 to 3 | Range |

Other byproduct jobs follow the accepted catalogue, one item, building or recipe each.

## 5. Power

| Tier | Limit of a network | Tower and substation from | Transformer from the tier below |
| --- | --- | --- | --- |
| 4 Extra-high | 500 MW | Titanium, chromium | 400 MW, 4% loss |
| 5 Ultra-high | 1 GW | Titanium, holmium, nitrogen | 1 GW, 4% loss |
| 6 Superconducting | 5 GW | Superconductor, helium | 2 GW, 2% loss |
| 7 Niobium | 20 GW | Niobium, titanium, helium | 10 GW, no loss |

- Superconducting and niobium lines have towers only. A tower supplies just the buildings that touch it, so everything else has to step down.
- An overload counts from 1% over the limit.
- **Relay.** Ground station (high voltage, 200 MW), relay on a platform in orbit, ground receiver. Each hop loses 5%. Several relays add up. It works only while the platform is stopped at the planet.
- **Beam.** A transmitter on ultra-high voltage sends up to 0.9 GW to a chosen planet with a receiver. Delivered = K x sent / (K + sent), per sending planet and target. K is 16 GW for hops up to 15,000 km, 12 GW up to 30,000 km, and 8 GW to the shattered planet, which needs a relay platform parked at the edge of the solar system. The three ranges are three technologies. A caesium transmitter has 1.5 times the K. A niobium transmitter takes 18 GW and has 10 times the K. The two do not add up.
- **Cells.** A charger fills cells from the grid, and a cell generator burns them and returns the empty cell. Lead 1 GJ, nickel 5 GJ, lithium 25 GJ, given out at 2, 5 and 20 MW per generator. A rocket carries 50, 100 and 100. Chargers take no modules and no quality bonus. A charge wears out 5%, 2% and 0.5% of cells.

## 6. The shattered planet

It becomes a planet at its present place and distance. The flight and the promethium stay as they are.

- **Ground.** Crust fragments between gaps of open space. Near-total cold: machines need heat, as on Aquilo. No sun worth using, no day, thin gravity.
- **Falling debris.** Rocks strike at random near buildings, starting an hour after the first landing. A debris shield, powered, stops strikes within its range.
- **Resources.** Nickel-iron (iron, nickel, some sulfur and copper), olivine, platinum ore, icy crust (ice and some carbon), and core vents that give 500 °C steam.
- **Science.** The relict science pack, made only there.
- **Technologies.** None takes an agricultural pack itself, but landing builds on olivine processing, which does. The shield and nickel-iron smelting come with the discovery, before landing. Then: core heat and superalloy, deep-core mining after both, relict science, capacitor bank, the gate.
- **Orbit.** Far fewer asteroids than today, so a ship can park. The route there keeps the same asteroids.
- **Leaving.** A rocket silo works there. Rocket parts can come from imports at first, and from local materials later.

## 7. The gate

- The gate stands on the shattered planet. Feeders within 60 tiles, each on its own superconducting or niobium network, charge its bank with up to 4.5 or 18 GW. There is no limit on the number of feeders.
- The bank leaks a tenth of its charge every minute. The first opening takes 1.2 TJ and each further one four times the last: 1.2, 4.8, 19.2 and 76.8 TJ.
- Before opening, you choose the element and up to three discovered name-only elements, and see the odds of the modifiers. Each of the four elements can be opened once. The window shows how many feeders the opening needs, and recommends niobium first.
- You cross with a button in the gate's window. Every crossing takes a tenth of that dimension's opening charge. Leaving home waits until the bank has it. Coming home always works, but if the bank falls short, the gate may break, with a chance equal to the missing share. The gate's window shows the chance.
- Zirconium lining cuts the leak from 10% to 7% a minute. A plutonium igniter, used up at an opening, cuts its charge by 15%.
- A broken gate stops crossings from home and cargo. It is repaired from the home side with parts.

## 8. Dimensions

- A new surface with Nauvis's minerals, the tuned element's ore close to the arrival point, and a return gate that stands there from the start.
- Three good and two bad modifiers, drawn from a list, without repeats or opposed pairs.
- Name-only elements each double the weight of one good modifier for 10% more opening charge. Heavier ones triple it for 20%.
- Cargo: a cargo port next to the gate and one at the return gate move items both ways. Moving cargo takes 20 MJ per kilogram from the bank, and never takes it below what a return needs.
- Whoever dies in a dimension comes back at its return gate.
- No rockets, platforms or beams reach a dimension, and it has no deep deposits. Power there comes from cells or local generators.

| Good | Bad |
| --- | --- |
| Richer surface ore | Poorer surface ore |
| More of the tuned element | Weaker sunlight |
| Stronger sunlight | Longer nights |
| Longer days | Stronger enemies |
| Fewer enemies | More enemies |
| Faster machines | Slower machines |
| Machines use less power | Machines use more power |
| Extra productivity (not for recycling, barrels or recipes that return an ingredient) | More pollution |

## 9. The table screen and the accelerator

- A button in the shortcut bar and a key open the table. A tile lights up within ten seconds after the force first makes that element, and its tooltip shows the source, home and job.
- The accelerator runs on ultra-high voltage. Each of the 21 discoveries is a recipe with a target item and a long, power-hungry run. It gives nothing but the discovery.

## 10. Saves

A 0.1.1 save keeps working: old items and buildings stay, new ores appear in unexplored land of planets that already exist, thrusters become tier 1, and the shattered planet changes from a passing point to a planet.
