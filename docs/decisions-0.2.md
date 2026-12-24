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

## E. Elements and their chemistry

Every recipe number is in `numbers-0.2.md`. This part lists the choices behind them.

| No. | Picked | Alternatives | Why |
| --- | --- | --- | --- |
| E1 | A mix is split one element at a time: ten of the mix give the wanted element, and the rest is lost as residue | One split that gives everything at once | One split with eight outputs would jam. It means choosing, for example, bismuth or cadmium from the same dust. **Open to M** |
| E2 | Yields of ten units: common elements 3, uncommon 2, scarce 1, very scarce a 25% chance of 1. Very scarce are rhenium, europium, thulium and einsteinium | Real abundances | Real ratios run to thousands to one |
| E3 | Lanthanum gives 2 and curium 2, where the design draft had 3 and 1 | 3 and 1 | Lanthanum is one step scarcer than neodymium, and curium feeds a long chain that loses two fifths in the chamber |
| E4 | Splits take 5 seconds in the ore centrifuge. Bittern is split in a chemical plant by 100, rare gas in the air separator by 20 | One new machine for all | The ore centrifuge has no pipes |
| E5 | Splits, traces and refining take no productivity or quality bonus | Allow it | It closes loops, see R1 |
| E6 | Iron ore can be centrifuged now: magnetite gives 0.5 slag and hematite 0.3 per ten crushed ore. In 0.1 it never could | Slag from washing | The catalogue takes manganese and vanadium from iron ore |
| E7 | Zinc comes with galena: 0.5 zinc concentrate per ten crushed ore washed and 1 centrifuged. Flue dust 0.3, only from the centrifuge | A zinc ore | The catalogue says so |
| E8 | Cassiterite follows the same steps and amounts as magnetite, on high ground. It gives 0.4 granite concentrate in the centrifuge. There is no deep deposit of it | Deep tin | M's deep deposits are iron, copper and lead |
| E9 | Raw cassiterite cannot be smelted before "Tin and zinc" is researched, unlike the 0.1 ores | From the start | It would fill the crafting menu with something of no use yet |
| E10 | Refining 10 copper gives 8 back and a 35% chance of anode slime, instead of a 10% chance of gold. Ten slime split into 3 gold, so gold is about the same: 0.105 per 10 copper | Gold and slime together | The accepted catalogue has slime from the second refining. It now takes a centrifuge on high voltage to get the gold |
| E11 | Centrifuging chalcopyrite keeps its 15% gold and adds 5% anode slime | Move all gold into the slime | Gold supply before the first rocket stays as M knows it |
| E12 | Promethium-147 now has two sources: the vanilla reprocessing recipe keeps its 25% chance, and fission products split into 1. Its use stays the final science pack | Drop the vanilla chance | Old factories keep working. This was one of the unanswered findings of 0.1 |
| E13 | When promethium-147 has decayed nothing is left, although it really turns into samarium | Samarium | Samarium would pile up in front of the science labs |
| E14 | A new recipe separates spent fuel: 5 cells give 3 uranium-238, 2 fission products, 1 minor actinides and a 5% chance of plutonium, in 90 seconds instead of 60. The vanilla recipe stays | Change the vanilla recipe | Old factories would jam on the new outputs |
| E15 | The same for uraninite: a second recipe adds 1 tailings and takes 16 seconds instead of 12 | Change the vanilla recipe | As E14 |
| E16 | Heavy rare earths come from a second holmium recipe: 10 xenotime give 450 solution instead of 500, and 2 heavy rare earths. The design draft had the ore centrifuge doing it | The centrifuge | Xenotime to xenotime in a centrifuge would be a loop |
| E17 | Caesium, krypton, xenon, palladium, rhodium and ruthenium do not come from spent fuel, indium and tantalum not from scrap, germanium not from asteroids, potassium and iodine not from Gleba's plants, mercury not from Vulcanus. The catalogue named these as second homes | Add them | One mix per source is the rule from the review, and each has a first home |
| E18 | Scrap gives light rare earths 3% and cobalt 2% of the time, in the part of its odds that used to give nothing | Take the share from other results | Nothing that M knows gets rarer |
| E19 | The recycler has 14 result slots, two more than before | Fewer results | See R19 |
| E20 | Advanced crushing of a metallic chunk also gives 2 nickel | A nickel split from the platinum group | Metallic asteroids are mostly iron and nickel |
| E21 | Brine wells use the numbers of crude oil: same density, same yield, in dry regions of Nauvis. 100 brine give 5 salt and 20 bittern | Evaporation ponds | The pumpjack exists |
| E22 | 2 salt split into 1 sodium and 30 chlorine. Off Nauvis, chlorine arrives as salt | Barrels of chlorine only | Titanium is made on Vulcanus |
| E23 | Mineral sand lies on the ash fields of Vulcanus and chromite on the basalt, none within the landing area | Near the landing | The landing area is already full |
| E24 | 10 crushed sand, 20 chlorine and 2 magnesium give 4 titanium, or with 8 calcium 2 titanium. Each batch has a 10% chance of scandium. The draft had 5% | Magnesium only | Calcium keeps titanium inside Vulcanus science, see R11. At 5% one robot tier would eat a patch |
| E25 | Chromium is made in the foundry with carbon, 4 from 10 crushed ore. Calcium is made from calcite, 2 from 5 | Electrolysis for both | Closest to the real processes |
| E26 | Dimension ores: 10 crushed columbite give 2 niobium and 0.2 tantalum, zircon with chlorine and magnesium 2 zirconium and 0.2 hafnium, thorite 2 thorium, plutonium ore 2 plutonium and 0.1 minor actinides | Higher yields | They are the best materials in the mod, and dimension patches are rich |
| E27 | "Plutonium ore" is an invented ore | Uranium ore with more plutonium | Natural plutonium exists in our universe only as traces. Other universes may differ |
| E28 | Phosphorus takes 20 spoilage and 1 carbon in a chemical plant | Bones, or a mineral | It gives spoilage a use on Gleba |
| E29 | The air separator needs 2 MW and gives, every 10 seconds, 100 oxygen, 10 argon, 5 rare gas and 2 nitrogen on Nauvis, 200 nitrogen and 50 oxygen on Gleba, 50 helium and 20 nitrogen on Aquilo. The draft had 2 rare gas | Air on Vulcanus and Fulgora too | The catalogue names these three. Neon, krypton and xenon would have been very slow at 2 |
| E30 | The gas vent is free, needs no power and releases 100 units a second of the gas you choose. It also drains brine and bittern | A flare that needs fuel | It exists so that nothing jams |
| E31 | 100 water split into 100 hydrogen and 50 oxygen, 5 seconds | More per batch | Electrolysis stays the slow and costly way |
| E32 | A trace recipe turns 100 residue into 1 of 12 metals or 20 units of helium, nitrogen or fluorine, and 1,000 residue into 1 niobium, zirconium, thorium or plutonium | The random trace on the belt that the accepted catalogue describes | It would clog a line about once an hour. The player picks the trace instead. **Open to M** |
| E33 | Traces cover full chains only, and not promethium | Byproducts too | M asked for traces so that nothing locks, and byproducts are never required |
| E34 | Every split leaves a 10% chance of residue, the same as centrifuging ten ore | None | Slag and dust lines add to it |
| E35 | Decay times in minutes: radium 20, radon 10, polonium 15, actinium 60, protactinium 10, americium 240, curium 120, berkelium 30, californium 60, einsteinium 10, plutonium-238 240 | Real half-lives | Real ones run from days to centuries. The order is roughly kept where one step feeds the next. **Open to M** |
| E36 | What they decay into: radium to radon, radon, polonium and actinium to lead, protactinium to uranium-233, americium to neptunium, curium to plutonium, berkelium to californium, californium to curium, einsteinium to berkelium, plutonium-238 to uranium-238 | Vanish | Each is the real next element or the end of its real chain |
| E37 | Neptunium, plutonium, technetium, thorium and uranium do not decay in the game | Slow timers | Their real half-lives are thousands of years or more |
| E38 | Radon is an item in a vial, not a gas | A fluid | Fluids cannot decay, and radium has to turn into something in the same slot |
| E39 | The irradiation chamber (3 MW, high voltage) takes 5 targets and 1 uranium fuel cell for 60 seconds and gives 3 products and the empty cell. With 1 actinium it gives 5 | Neutrons from a nearby reactor | A recipe needs no script. The accepted catalogue gives actinium "better yield from the irradiation chamber", and all four targets get it |
| E40 | Catalysts (palladium, ruthenium, iridium) come back unchanged every time | A small loss | The design rule says so. One piece then lasts forever, which makes them cheap. **Open to M** |
| E41 | Fixed uses for byproducts, as recipes: manganese gives 10 steel for 40 iron instead of 50; molybdenum 80 lubricant instead of 40; mercury 5 gold instead of 3 from ten slime at five times the pollution; strontium 3 zinc instead of 1; palladium 30 petroleum gas instead of 20; ruthenium 100 ammonia from 50 nitrogen and 150 hydrogen; iridium 6 silicon instead of 4; tantalum 2 supercapacitors instead of 1; europium 2 quantum processors instead of 1; cerium quality modules for 3 circuits of each kind instead of 5; potassium 3 explosives instead of 2, without coal; selenium 60 nutrients instead of 40; neon 3 processing units for the parts of 2 | Other bonuses | Each is a third to double, enough to be worth building and never needed |
| E42 | Uses for full chains, as recipes: oxygen makes 2 steel in 4 seconds instead of 1 in 16; hydrogen gives 11 iron from 10 concentrate; calcium cleans ten slag into 5 iron concentrate and 5 stone, and makes 15 concrete instead of 10; chlorine 3 plastic instead of 2; sodium 3 aluminium instead of 2; tin saves 1 plastic and 1 cable per advanced circuit; zinc 3 piercing magazines instead of 2; fluorine halves the time of uranium enrichment at 50 units, in the cryogenic plant; neodymium 3 electric engines from 2 engines; oxygen makes 1,500 thruster oxidiser from 100 without iron | Other uses | They follow the jobs in the accepted catalogue |
| E43 | Silicon comes from ordinary stone: 20 stone and 4 coal give 2, or 4 with chlorine. Processing units on silicon need 10 green circuits instead of 20 | Quartz as an ore | The catalogue lists common rock as its home |
| E44 | A bronze crusher, half as fast again as the jaw crusher, is what "bronze bearings for faster early machines" became | Faster assemblers or belts | One building, early, next to the new ore |
| E45 | Galvanised steel is a pole with reach 12 and supply area 9 by 9 (medium pole 9 and 7 by 7), and an underground pipe that runs 20 tiles instead of 10 | Upgrade ordinary pipes | Pipes have nothing to improve |
| E46 | The sodium accumulator holds 20 MJ and moves 600 kW, against 5 MJ and 300 kW | Other sizes | "Cheap grid batteries" in the catalogue |
| E47 | Fertiliser is an item from phosphorus and nitrogen, used for 6 bioflux instead of 4 from the same fruit | Faster growing plants | A recipe is safer than a script on every plant |
| E48 | Uranium-233 and plutonium-238 are items of their own beside uranium and plutonium | One item per element | The catalogue names both |
| E49 | Mixed fuel uses 1 plutonium in place of the uranium-235 of ten ordinary fuel cells | A separate fuel cell | It works in every reactor |
| E50 | Rare gas, bittern and brine are fluids. All other mixes are items | All items | They are liquids and gases |
| E51 | Dumps take 10 or 20 at a time, and every element, mix and residue can be dumped. Dump and vent recipes open with the first technology that makes the byproduct and are hidden in the technology window | Show them all | About 90 lines would bury the useful recipes |
| E52 | Everything new has a tab of its own in the crafting menu, sorted by element family. The icons carry the chemical symbol | Mix them into the vanilla tabs | 115 items would swamp those |
| E53 | Icons are drawn by `tools/generate.py`, from tables with one line per element | Drawn by hand | They can be redone in one run |
| E54 | British spelling: aluminium, caesium, galvanised | American spelling | 0.1 used "aluminium" |
| E55 | Twelve technologies: tin and zinc, mix separation, trace recovery, brine chemistry, gas separation, silicon refining, refractory metals, rare earths, phosphorus, platinum catalysts, isotopes, helium | One per element | Costs run from 100 red and green to 1,000 with production science |
| E56 | "Tin and zinc" is now required before advanced circuits and ore centrifuging | Optional | Tin's first use is the advanced circuit, and the centrifuge handles both ores |
| E57 | Gleba's air opens with gas separation, so nitrogen needs no Gleba science | Behind Gleba science | The planet itself is the lock |
| E58 | The endless productivity technologies for steel, plastic, processing units and the like also cover the new recipes for the same product | Vanilla recipes only | Otherwise late factories would have to go back to the old recipes |
| E59 | New ores in old saves appear only in chunks not yet explored, at normal settings | Ask to regenerate | See R18 |
| E60 | Icons, colours and descriptions of all 115 new items were chosen here | | No text or art was given |
| E61 | All costs of the new buildings were chosen here: air separator, vent, irradiation chamber, crusher, pole, pipe, accumulator | | None was given. They are listed in the numbers file |

## Q. The order of technologies

| No. | Picked | Alternatives | Why |
| --- | --- | --- | --- |
| Q1 | Extra-high voltage needs metallurgic science, ultra-high also electromagnetic and agricultural, superconducting lines also cryogenic. They cost 500, 1,000 and 2,000 | One pack more for each | Each tier then uses metals of planets already visited |
| Q2 | Landing on the shattered planet costs 3,000 and needs every pack up to cryogenic, production and utility, but no agricultural and no promethium pack | Behind promethium science | The ship that can fly there exists by then. Promethium science should not be a gate to the next planet, because it needs biter eggs. **Open to M** |
| Q3 | The gate costs 5,000 with the relict pack, and needs superconducting lines first | Ultra-high voltage | The feeders draw 4.5 GW each |
| Q4 | Each of the four dimension metals has one technology, all of them open after the gate, 1,000 each | A fixed order | M asked for a random and chosen order of dimensions |
| Q5 | The relict science pack looks like a pale blue cryogenic pack | New art | See S8 |
| Q6 | The relict pack goes into laboratories and biolabs | Biolabs only | A biolab stands only on Nauvis |

## T. Technical limits

| No. | Limit | What was done |
| --- | --- | --- |
| T1 | Scripts cost time on large bases | Work is spread over ticks, as in 0.1. No large base was measured |
| T2 | No test with a real player, screen or multiplayer client is possible here | Windows and crossings are tested through scripts only |
