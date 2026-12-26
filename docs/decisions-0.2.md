# Choices made for M in Refractorio 0.2

M asked for 0.2 to be built without questions, and for every choice to be listed here so that the two of us can go over them one by one. Each entry says what was picked, what else was possible, and why. "Open to M" marks what is gone through before 0.3. Everything else is settled for 0.2 (S9), and can change after playtesting.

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
| P7 | Commits end with their time stamp. No `Co-Authored-By` or session lines | Keep them, as Claude first did | **Decided by M on December 24.** The lines were also taken out of all older commits, so those have new ids. Files, authors and times did not change |
| P8 | `tools/commit.py` writes the stamp, so message and changelog always match | Write both by hand | Fewer mistakes |
| P9 | Pull requests are merged by making the merge commit here and pushing it, not with GitHub's button | GitHub's merge button | The button would write its own author name without the model. Pull request 2, from the setup thread, was merged with GitHub's function, so its merge commit has the plain author `isnotnullable` |
| P10 | The design got two reviewers, both on Opus 5.6: one for gameplay, one for the engine with permission to run experiments | Fable and Opus, as for 0.1 | M named those two models for the 0.1 reviews only. Two different jobs find more than two equal ones |
| P11 | Review findings are settled here without M | Wait for M | M asked not to be prompted |
| P12 | `tools/commit.py --merge` stamps merge commits | Stamp them by hand | Fewer mistakes |
| P13 | Five agents built power, equipment, byproduct jobs, the shattered planet and the gate at the same time. The element table, accelerator, chemistry and technologies were built in the main session | One after another | M allowed as many agents as help |
| P14 | All agents ran on Opus 5.6 | Other models | The same as the main session |
| P15 | They worked in one shared folder, each in its own files, and tested on copies | A separate copy of the repository each | Separate copies were not possible here |
| P16 | Agents did not commit. Their work is committed part by part from the main session, so the parts between the first and the last of these commits do not run alone | One commit for everything; commits by the agents | Each part keeps its own changelog entry. Only the state after the last part was tested as a whole |
| P17 | Choices, dropped ideas and test results of each agent were handed over in writing and are in this list and in the changelog | A summary | M asked for every choice |
| P18 | The finished code gets one more review, and an agent compares this list with the build, twice | None | P10 covered the design only |
| P19 | In the recipe test, runs longer than 90 seconds jump to 98% after 50 seconds | Wait for every run | A lithium cell takes 550 s and oganesson 600 s |
| P20 | The save test for the shattered planet raises the version on a copy if both versions are the same, which was so until 0.2.0 was set | Raise the version first | The game then sees an update |
| P21 | The mod's remote interface now also has functions that change things: set the bank, open the gate, use a crossing without a player, start a debris strike, shift the quiet hour, make a dimension. Any other mod or a console command can call them | Only in the test mod | "Used by the test mod, and open to other mods" |
| P22 | The numbers file `docs/numbers-0.2.md` belongs to this list. It has every new and changed recipe, technology, building and item with its values, written by a script from the finished build | Repeat every number here | A script forgets nothing |
| P23 | The numbers file leaves out what this list states in words: weights, wall resistances, ammunition, module effects and ore density | List them too | They are few |
| P24 | The review of the finished code found 8 faults, all fixed. Two comparisons of this list with the build found 69 and then 23 choices that were missing, all added |  | So M can see what the first draft had missed |
| P25 | The in-game description of the mod (`info.json`), the README text and the short player changelog were worded here. The mod's author is given as "M" | M's own words | Every release needs them. M's name is kept out of public files |
| P26 | The recipe and engine tests run three suites at a time | One after the other | Saves time on this machine |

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
| C11 | Advanced circuits take 1 lead (not with tin, see E42), and the four basic modules take 1 silver | Other steady uses for lead and silver | M agreed to one steady use each, but not to which |
| C12 | Medium and big poles are medium voltage. High voltage has a new aluminium tower, plus the substation | Big poles stay high voltage | Early outposts can still be reached with copper and steel |
| C13 | Rocket silo, foundry, electrolyser, electromagnetic plant and cryogenic plant run on medium voltage | High voltage, as first planned | High voltage needs aluminium, so a landing on another planet could have been stuck |
| C14 | Leaching 100 stone with 50 acid gives 2 alumina, 1 lead concentrate, 0.1 silver and 0.05 gallium, on any planet | Small deposits on other planets; asteroids | M agreed to "small amounts elsewhere". Stone exists or can be made on every core planet but Aquilo |
| C15 | Copper refining gives 8 of 10 plates back and 0.1 gold (anode slime instead since E10), and opens with the science pack of any first other planet | Other amounts; a fixed planet | M agreed to the step and to unlocking it after the first other planet |
| C16 | Only the deep drill reaches deep deposits. The big drill of Vulcanus does not | Allow both | The big drill halves the ore used, which would make deep deposits last twice as long |
| C17 | A deep deposit holds about 8 million ore on average, and none lies within 400 tiles of the start | Smaller or closer | M set 2 to 3 per radar, but not the size |
| C18 | A second radiator recipe without aluminium, and recipes without lead, gold or aluminium for the parts a rocket needs | No such recipes | M agreed for the radiator. The others prevent being stranded |
| C19 | Freezing or overheating machines run one period in four | A speed penalty | Speed modules could cancel a penalty |
| C20 | An overloaded network does not burn again until its load has dropped, or after ten minutes | Burn again at once | M agreed to the 15% cap. The ten minutes were a detail |
| C21 | Iron and copper ore stay in the game as "iron concentrate" and "copper concentrate", and uranium, tungsten and holmium ore are called uraninite, scheelite and xenotime | New items | Vanilla recipes and other mods keep working |
| C22 | Added to a running Space Age save, voltage tiers and platform temperature start switched off | On, with a warning | The factory was not laid out for them |
| C23 | Hematite and bauxite appear in dry regions, and galena on high ground | Everywhere | It follows real geology in broad strokes Since 0.2.11 it is a preference and not a cut, see J21 |
| C24 | The history before the repository is in `CHANGELOG.md` itself, below the commits | A separate file | One place to look |
| C25 | That history is grouped by topic, newest first, with real UTC times to the second and no invented milliseconds | One entry per message | Easier to read, and honest about precision |
| C26 | It has a table of 26 ideas with first version, replacement, reason and state, and one line for each of 65 subagent findings | Full reports | M asked for iterations of ideas and subagent work, and full reports would bury them |
| C27 | Conversations are summarised and not quoted, and the project's private documents are not linked | Quote and link | The repository is public |
| C28 | Two old findings that nobody answered are marked so: script cost on large bases, and little-used content such as promethium-147 | Leave them out | They are still open. For 0.2 see T1 and E12 |
| C29 | Later design ideas are included as planned or open, and subagents are named by role and model | Only finished work | It shows where 0.2 came from |

## S. Scope

| No. | Picked | Alternatives | Why |
| --- | --- | --- | --- |
| S1 | 0.2 has the usable elements, equipment tiers, the table screen, voltage tiers 4 to 6, relay, beams, cells, the landable shattered planet, and a gate that can be built. Charging it, the accelerator, the dimensions and what needs their metals wait for 0.3 | Everything in 0.2, which was built first and was version 0.2.0 | **Decided by M on December 24:** building the gate is 0.2, what lies beyond is 0.3. How that was carried out is in part K |
| S2 | The Dyson sphere is left out | Build it after the third or fourth dimension | M placed it "very late with all the dimensions". The question of when it starts was never answered |
| S3 | No dimensions beyond the fourth | Endless ones | Their price needs the Dyson sphere |
| S4 | The corruption gamble with the three heaviest elements is left out | Build a first version | M asked to keep it for refinement, and its odds are unsettled |
| S5 | Every machine can run at twice the speed for four times the power, in every game | Leave it out, as Claude first did; a map setting | **Decided by M on December 24.** Built in 0.2.2 as a switch. Later that day M made speed modules the way to do it, in 0.2.3 (O34 to O50) |
| S6 | Outposts placed by spidertrons, the Milky Way map, and freezing belts and pipes in space are left out | Any of them | None was agreed for 0.2 |
| S7 | No dimension science pack. Technologies past the gate use the existing packs and the relict pack | A pack per dimension | The goal M gave for that stage is automating the supply line, not more science |
| S8 | No visible beams or sphere, and no new building models | Commission art | Buildings are tinted copies of vanilla ones, as in 0.1 |
| S9 | Everything still open for 0.2 is settled on Claude's judgement, without further cards. What is not marked as decided or confirmed by M is settled as it is written here | Go on one by one | **Decided by M on December 25:** use your best judgement for everything, and extensive playtesting will be needed |
| S10 | The choices stay easy to change after playtesting. `docs/playtest-0.2.md` lists what to try and what to report. It covers what the tests cannot show. **Decided by M on December 26:** automated playthroughs come first, and M plays once the small problems are out | No list | The tests have no screen, no player and no factory that ran for a hundred hours |
| S11 | Choices about 0.3 marked "Open to M" stay open and are gone through before 0.3 (K11, K26) | Settle them as well | 0.3 is not being built yet, and playtesting 0.2 may change them |

## K. What waits for 0.3

M decided that building the gate belongs to 0.2 and everything beyond it to 0.3. These are the choices made to carry that out, from version 0.2.1 on.

| No. | Picked | Alternatives | Why |
| --- | --- | --- | --- |
| K1 | In 0.2 the gate can be researched and built, at its full price and with its technology of 5,000. Charging it waits for 0.3 together with opening it. Its window says so | Charge it but not open it, as in 0.2.1 to 0.2.3; a reward for a full bank | **Decided by M on December 24.** Carried out in 0.2.4, with K12 to K20 |
| K2 | The finished parts stay in the mod, hidden and closed to research, behind one internal switch that players do not see | Delete them and bring them back later; a setting for players | Nothing is lost, old saves keep loading, and the tests go on covering them |
| K3 | Twelve technologies wait: refining of niobium, zirconium and plutonium, thorium breeding, niobium lines, niobium power beam, niobium gate feeder, cargo through the gate, bank lining, igniter, thruster 4 and the thorium reactor | Keep some of them with metal from traces | Each needs hundreds of a metal that 0.2 gives only as traces |
| K4 | So 0.2 ends at 5 GW lines, thruster 3 and the helium-cooled reactor | Other metals for the top tier | Those tiers were designed around the dimension metals |
| K5 | Niobium, zirconium, thorium and plutonium still come as traces and light up in the table. Niobium, zirconium and thorium have no use in 0.2. Since 0.2.7 they come at random, 1 in 10,000 centrifugings for the four together (E88), and can be dumped (E93) | Hide them too | They still count as elements to collect |
| K6 | Plutonium has its mixed fuel in 0.2: 1 plutonium, 19 uranium-238 and 10 iron make 10 fuel cells in 10 s, without uranium-235. Its other uses, the igniter and the accelerator, wait for 0.3 | Leave mixed fuel for 0.3, as in 0.2.1 to 0.2.5 | **Decided by M on December 25.** Carried out in 0.2.6, with K28 to K31 |
| K7 | Hafnium, tantalum and protactinium cannot be made in 0.2. Their tiles say that they come with 0.3, so the table can reach 115 of 118 (94 since 0.2.5, see K21) | A source of their own for 0.2 | They only turn up beside dimension metals |
| K8 | The particle accelerator and its 21 discoveries wait for 0.3 | Keep them in 0.2, where all they did was light the table | **Decided by M on December 24.** Carried out in 0.2.5, with K21 to K27 |
| K9 | A game from 0.2.0 that has opened a dimension keeps it, can still travel there and back, and keeps what was researched. No further one opens | Close it | Nobody loses anything |
| K10 | The new build is version 0.2.1 | Replace 0.2.0 under the same number | The game only updates a save when the number rises |
| K11 | Choices about the dimensions, the four metals and what is made of them stay in this list and are gone through before 0.3, not now | Go through them now | They can still change until then |
| K12 | The gate feeder waits for 0.3: its recipe and item are hidden, and the capacitor bank technology no longer opens it | Leave it, without a use | M's choice names the feeders |
| K13 | The capacitor bank technology stays at 3,000 and opens the bank capacitor, because the gate is built from 100 of them. Only the charging waits | Take capacitors out of the gate; make the technology cheaper | The gate keeps its price (G13), and nobody builds it anew in 0.3 |
| K14 | The gate's window shows one line, that charging and opening come with 0.3. No charge, no numbers | Show an empty bank; show the 1.2 TJ of the first opening | Numbers nobody can work on would only confuse |
| K15 | Feeders that already stand stay, take no more power once they are full, and say that charging starts in 0.3 | Remove them and give the parts back | They work again in 0.3 |
| K16 | A bank that was charged in 0.2.1 to 0.2.3 leaks empty at the usual tenth a minute | Freeze the charge until 0.3 | It leaks without a feed anyway, and a frozen 1.2 TJ would be a head start |
| K17 | A game from 0.2.0 that has opened a dimension goes on charging with the feeders it has, because crossings are paid from the bank (K9). It cannot make new feeders | Free crossings; no crossings | Nobody gets stuck away from home |
| K18 | Superconducting lines (5 GW) stay in 0.2 and are still needed before the gate's technology. In 0.2 only power transfer and a hard-driven factory have a use for them | Move them to 0.3 as well | M's choice was about the gate only. **Confirmed by M on December 25** |
| K19 | The finished gate gives nothing in 0.2 | A reward | M chose the version without one |
| K20 | The new build is version 0.2.4 | Replace 0.2.3 | Same as K10 |
| K21 | The table can reach 94 of 118 elements in 0.2. The 21 tiles stay, and say that they come in 0.3 | Hide those tiles; count to 94 | It stays the full periodic table |
| K22 | Berkelium, californium and einsteinium lose their only use until 0.3. They can still be made, light their tiles and be dumped. Their texts say what waits | Hide them too; give them another use in 0.2 | They are part of the 94 that M's choice named, and they decay by themselves. **Confirmed by M on December 25** |
| K23 | Bismuth, curium, americium, neon, boron and the other targets and beams keep the jobs they had beside the accelerator | New jobs | Each has one |
| K24 | In a save where the accelerator was already researched, it stays researched and discoveries stay. A run under way still counts. New runs cannot be chosen, because their recipes are hidden | Take the technology and the discoveries away | Same as K9. What was found counts in 0.3 |
| K25 | Ultra-high voltage lines (1 GW) stay in 0.2. Beam transmitters still need them | Move them to 0.3 as well | M's choice was about the accelerator only. Belongs to K18 |
| K26 | Prices, technology and reactions of the accelerator (A1 to A13, A24) do not change, and are gone through before 0.3 | Go through them now | Same as K11 |
| K27 | The new build is version 0.2.5 | Replace 0.2.4 | Same as K10 |
| K28 | Mixed fuel opens with the isotopes technology, which also opens the separation of spent fuel. That costs 1,000 packs as before | A technology of its own; with nuclear fuel reprocessing | Whoever has plutonium can use it at once. In 0.3 it stays there and no longer comes with plutonium refining |
| K29 | A hundred spent cells give one plutonium directly, and about four more as their curium decays over two hours. That is fuel for about 50 new cells | More plutonium from spent fuel | The amounts are those of 0.2.0. It stretches uranium and never makes more than it burns without new uranium-238 |
| K30 | In a save that has the isotopes technology, the recipe is there after the update | Research it again | The game adds it by itself |
| K31 | The new build is version 0.2.6 | Replace 0.2.5 | Same as K10 |
| K32 | The new build is version 0.2.10 | Replace 0.2.9; 0.3 | Same as K10 |
| K33 | The new build is version 0.2.11 | Replace 0.2.10 | Same as K10 |

## O. Overclocking

M decided that every machine can run at twice the speed for four times the power, in every game (S5). O1 to O33 are the choices made to build that as a switch in version 0.2.2. **M then replaced the switch with speed modules.** What holds since 0.2.3 starts at O34.

| No. | Picked | Alternatives | Why |
| --- | --- | --- | --- |
| O1 | Overclocking is free: no technology, item, cost or setting. Every machine has it from the first minute of every game, and starts at normal speed | A technology; a price; a map setting | That is how M's answer reads: every machine, in every game |
| O2 | It is a switch on each machine, not something that is always on | All machines always twice as fast | Always on would just be new numbers for every machine. A switch makes it a decision |
| O3 | Exactly twice the speed and four times the power of what the machine would do otherwise, with all its modules, beacons and bonuses | Add 100% speed and 300% power beside the modules, which the game does by itself | The game adds such shares up, so with strong efficiency modules the 300% vanished and double speed was free. The review measured that. Replaced by O34 |
| O4 | One step only, twice for four times | Several steps, such as 1.5 times for 2.25 times the power | M chose those two numbers. Each product costs twice the energy |
| O5 | 39 machines have it: all crafting machines, furnaces, crushers, recyclers, labs, mining drills, pumpjacks and the rocket silo. So do machines of other mods of the same kinds, if they accept changes of speed and power | Only the machines of Refractorio | "Every machine" |
| O6 | Left out: the gas vent, because it uses no power to pay with, and the captive biter spawner, because it is an animal and the game refuses all effects on it | Give both a script of their own | A vent at double speed would be free |
| O7 | Also left out, because the game has no speed for a script to change there: inserters, belts, pumps, radars, beacons, agricultural towers, asteroid collectors, turrets, and everything that makes power | Faster copies of each | Copies would double the number of buildings |
| O8 | The cell charger, the particle accelerator and the burner mining drill take overclocking, but still no modules, beacons or bonuses of a dimension | Leave them out | Overclocking can only waste power, so cells cannot give back more than went in. A charge costs twice the energy |
| O9 | An overclocked accelerator draws 3.6 GW, so it needs a superconducting line. A charger draws 200 MW, all that a high voltage line carries | Lower numbers for these two | A real reason for the better lines |
| O10 | Machines that burn something use four times the fuel, and biochambers four times the nutrients | Power only | They have no other power |
| O11 | Pollution is four times as high too | Leave it as it was | The game ties it to power |
| O12 | The small draw of an idle machine does not change | Four times as well | The game leaves it out, and nothing is gained from idle machines |
| O13 | Quality, productivity and the chance of quality are not touched | A lower chance of quality, as with speed modules | Power is the whole price |
| O14 | The voltage a machine needs does not change, but the limit of its line counts the higher draw. Poles can burn out when many machines are switched at once | A higher voltage for overclocked machines; a warning before switching | The message after switching says how much more power that is. The limits already do the rest |
| O15 | Frozen and overheated machines still run one period in four, at double speed. They need no more heat from the pipes | Block overclocking there; four times the heat | It is half the normal output for four times the power, not a way around the cold |
| O16 | The rocket silo makes parts twice as fast. The launch itself takes as long as before | Leave the silo out | The game has one speed for the parts and none for the launch |
| O17 | Three ways to switch: Ctrl + Shift + O on the machine under the cursor, a button in the shortcut bar that gives a tool to drag over many, and a box beside the machine's window | One of them | The box is easy to find, the tool is quick |
| O18 | Dragging switches on. Shift, or the right mouse button, switches off | A tool that reverses each machine | Mixed groups would stay mixed |
| O19 | It works from any distance and at once, on ghosts too, but only on machines of one's own force | Only within reach | Recipes can be set from the map as well |
| O20 | A message at the cursor says how many machines changed and by how much power or fuel | No message | The most important number when a line has a limit |
| O21 | Overclocked machines have two small orange arrows in the upper right corner, only with Alt on | Always visible; a line in the machine's status | Alt shows recipes and modules as well. The status line is needed for voltage and cold |
| O22 | Icon, names and texts for the key, the tool and the box | Other words | Every feature needs them |
| O23 | It stays through upgrades in place, blueprints, ghosts, copy and paste, cloning, and a destroyed machine that is built again | Start at normal speed each time | It would be lost all the time |
| O24 | Copying the settings of a normal machine, or placing a blueprint of one, over an overclocked machine switches it back. So do blueprints made before 0.2.2 | Never switch off this way | A copy should be a copy |
| O25 | Mining a machine and then undoing that gives a machine at normal speed | Remember it for undo | It could not be tested without a player at the game. Known gap |
| O26 | Changes of modules and beacons are followed within two seconds, or longer above 1,200 overclocked machines | At once | The game does not tell a mod when modules change. For 3,000 machines it costs a fortieth of a millisecond per tick |
| O27 | In old saves every machine starts at normal speed. If the mod is taken out, overclocked machines keep their speed, and if it comes back it takes them over | Clear them | The game stores the effect itself, and a mod that is gone cannot clean up |
| O28 | Other mods can ask and switch through the remote interface: `can_overclock`, `overclocked` and `set_overclock` | No access | Same as P21 |
| O29 | Circuits cannot switch it | A signal | Not asked for |
| O30 | No in-game tip page | A page with pictures | The button's text explains it |
| O31 | The new build is version 0.2.2 | Hold it back until all choices are gone through | M can try it while the review goes on |
| O32 | The plan and the code were reviewed together by one agent on Opus 5.6 that was told to break them. It found seven things. Five are fixed: the efficiency hole, a tag lost on ghosts, a possible crash with blueprints, the effect left over after taking the mod out, and icons shown to all after forces merge. Of the last two, machines moved by a script are followed, and undo is listed above | Two reviewers; stop and wait for M before building | One feature. M waived the stop for 0.2 |
| O33 | Not tested: real mouse and key input, how the box and the arrows look, and making blueprints by hand. A stand-in for the player was used | Wait for a test by hand | The test machine has no screen |
| O34 | Speed modules are the overclocking. The switch of 0.2.2 is gone, with its key, its box, its button and tool, its arrows and its remote functions | Keep the switch as well | **Decided by M on December 24.** It replaces O1 to O33, except where an entry below says that something stays |
| O35 | Every 1% of speed costs 3% of power. Speed module 1 stays at +20% speed and goes from +50% to +60% power, module 2 stays at +30% and goes from +60% to +90%, module 3 stays at +50% and goes from +70% to +150% | The prices of the game, at which two of level 3 give twice the speed for 2.4 times the power | **Decided by M on December 24.** Two modules of level 3 are now exactly twice the speed for four times the power |
| O36 | The price is a straight line: three times the speed costs seven times the power, and four times the speed costs ten | A price that rises with the square of the speed, so nine and sixteen times | The game adds modules up. A square would need a script on every machine |
| O37 | The loss of quality on speed modules stays at 1%, 1.5% and 2.5% | None, as with the switch (O13) | It is the game's own, and M only spoke of power |
| O38 | Efficiency modules can lower the price again: two speed and two efficiency modules of level 3 give twice the speed for three times the power | Let the price ignore them, as O3 did | They take slots that could hold speed. M's choice named this |
| O39 | Speed modules of higher quality give more speed for the same power, as in the game. A legendary one of level 3 gives +125% speed for +150% power | Raise the power with quality too | The game has no such value on a module. Quality is hard to get, so it is a fair reward. **Confirmed by M on December 24** |
| O40 | Beacons pass on both shares, so speed from beacons costs three times as well | A price of its own for beacons | Otherwise beacons would be the way around the price |
| O41 | Machines without module slots cannot be overclocked: assembling machine 1, jaw and bronze crusher, stone and steel furnace, burner mining drill, cell charger, particle accelerator, gas vent and biter spawner | Give them slots | M's choice named this. The next machine up has slots. The charger, the accelerator and the burner drill refuse all effects again, as before 0.2.2 |
| O42 | Speed modules keep their recipes, technologies and places, so overclocking starts with the speed module technology and not in the first minute | Open them earlier; make them cheaper | Nothing about that was asked for |
| O43 | Drilling mud stays at +40% speed without extra power | The same price | It is the reward for barium, fits one machine, and is not a speed module (B13) |
| O44 | The price also holds for speed modules of other mods, unless they already cost more | Only the three of the game | Otherwise any added module would be the cheap way |
| O45 | Power limits, voltage, cold, heat, fuel and pollution work as in O10, O11, O14 and O15, because the game does the same with modules | New rules | Nothing had to change |
| O46 | The text of the speed module says what it costs and warns of the limit of the power line | The game's own text | The rule should be readable in the game |
| O47 | In a save of 0.2.2, machines that were switched on go back to normal, and a message says how many | Put speed modules in them for free; leave them fast | Free modules would be a gift, and leaving them would keep a price nobody can pay any more. If 0.2.2 is skipped or no machine was switched, nothing happens |
| O48 | Blueprints from 0.2.2 may still carry the mark of the switch. It does nothing | Clean them | The mod cannot reach a player's blueprint library |
| O49 | The new build is version 0.2.3 | Replace 0.2.2 | Same as K10 |
| O50 | Claude checked this change alone, without another agent | A second review | It removes a script and changes three numbers |

## R. How the findings of the two reviews were settled

G is the gameplay review, F the engine review. "Taken" means the proposed fix was used.

| No. | Finding | Settled as |
| --- | --- | --- |
| R1 | G1, F: a productivity modifier creates matter from recipes that return their input | Taken. Refining, charging, splits and returned catalysts are exempt, and the modifier is +15% |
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
| R26 | F: the relay at the edge of the solar system is under heavy asteroids | Taken. That orbit gets fewer, and the routes are unchanged (see H4 for what that took) |
| R27 | F: machines remember only one reason for being stopped | Taken. They keep a set of reasons |
| R28 | F: dimensions have no deep deposits | Accepted as it is, and said in the game |
| R29 | F: multiplayer and save safety | Taken as building rules. No multiplayer test is possible here |
| R30 | F: tests at the edge of the solar system end the game | Taken in the tests |

## E. Elements and their chemistry

Every number is in `numbers-0.2.md`, which belongs to this list. This part lists the choices behind them.

| No. | Picked | Alternatives | Why |
| --- | --- | --- | --- |
| E1 | A mix is split one element at a time: ten of the mix give the wanted element, and the rest is lost as residue | One split that gives everything at once | One split with eight outputs would jam. It means choosing, for example, bismuth or cadmium from the same dust. **Confirmed by M on December 25** |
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
| E30 | The gas vent costs 10 iron plates and 5 pipes, needs no power at all and releases 100 units a second of the gas you choose. It also drains brine and bittern | A flare that needs fuel | It exists so that nothing jams |
| E31 | 100 water split into 100 hydrogen and 50 oxygen, 5 seconds | More per batch | Electrolysis stays the slow and costly way |
| E32 | Rare elements come at random: centrifuging ore now and then gives one of 19, and nobody chooses which. It lands on the belt with the rest | A recipe for each, chosen by the player, as in 0.2.0 to 0.2.6 | **Decided by M on December 25,** because it is a logistical problem to solve. Carried out in 0.2.7, with E87 to E104 |
| E33 | Traces cover full chains only, and not promethium | Byproducts too | M asked for traces so that nothing locks, and byproducts are never required |
| E34 | Every split leaves a 10% chance of residue. Centrifuged ore did too until 0.2.6 (E90) | None | Slag and dust lines add to it |
| E35 | Decay times in minutes: radium 20, radon 10, polonium 15, actinium 60, protactinium 10, americium 240, curium 120, berkelium 30, californium 60, einsteinium 10, plutonium-238 240 | Real half-lives | Real ones run from days to centuries. The order is roughly kept where one step feeds the next. **Confirmed by M on December 25** |
| E36 | What they decay into: radium to radon, radon, polonium and actinium to lead, protactinium to uranium-233, americium to neptunium, curium to plutonium, berkelium to californium, californium to curium, einsteinium to berkelium, plutonium-238 to uranium-238 | Vanish | Each is the real next element or the end of its real chain |
| E37 | Neptunium, plutonium, technetium, thorium and uranium do not decay in the game | Slow timers | Their real half-lives are thousands of years or more |
| E38 | Radon is an item in a vial, not a gas | A fluid | Fluids cannot decay, and radium has to turn into something in the same slot |
| E39 | The irradiation chamber (3 MW, high voltage) takes 5 targets and 1 uranium fuel cell for 60 seconds and gives 3 products and the empty cell. With 1 actinium it gives 5 | Neutrons from a nearby reactor | A recipe needs no script. The accepted catalogue gives actinium "better yield from the irradiation chamber", and all four targets get it |
| E40 | Each run has a 1% chance of using up the catalyst (palladium, ruthenium, iridium), so one lasts for about 100 runs | They last forever, as in 0.2.0 to 0.2.8 | **Decided by M on December 25.** Carried out in 0.2.9, with E105 to E112 |
| E41 | Fixed uses for byproducts, as recipes: manganese gives 10 steel for 40 iron instead of 50; molybdenum 80 lubricant instead of 40; mercury 5 gold instead of 3 from ten slime at five times the pollution; strontium 3 zinc instead of 1; palladium 30 petroleum gas instead of 20; ruthenium 100 ammonia from 50 nitrogen and 150 hydrogen; iridium 6 silicon instead of 4; tantalum 2 supercapacitors instead of 1; europium 2 quantum processors instead of 1; cerium quality modules for 3 circuits of each kind instead of 5; potassium 3 explosives instead of 2, without coal; selenium 60 nutrients instead of 40; neon 3 processing units for the parts of 2 | Other bonuses | Each is a third to double, enough to be worth building and never needed |
| E42 | Uses for full chains, as recipes: oxygen makes 2 steel in 4 seconds instead of 1 in 16; hydrogen gives 11 iron from 10 concentrate; calcium cleans ten slag into 5 iron concentrate and 5 stone, and makes 15 concrete instead of 10; chlorine 3 plastic instead of 2; sodium 3 aluminium instead of 2; tin saves 1 plastic, 1 cable and the lead per advanced circuit; zinc 3 piercing magazines instead of 2; fluorine, 50 units, moves uranium enrichment into the cryogenic plant, whose speed halves the time; neodymium 3 electric engines from 2 engines; oxygen makes 1,500 thruster oxidiser from 100 without iron | Other uses | They follow the jobs in the accepted catalogue |
| E43 | Silicon comes from ordinary stone: 20 stone and 4 coal give 2, or 4 with chlorine. Processing units on silicon need 10 green circuits instead of 20 | Quartz as an ore | The catalogue lists common rock as its home |
| E44 | A bronze crusher, half as fast again as the jaw crusher, is what "bronze bearings for faster early machines" became | Faster assemblers or belts | One building, early, next to the new ore |
| E45 | Galvanised steel is a pole with reach 12 and supply area 9 by 9 (medium pole 9 and 7 by 7), and an underground pipe that runs 20 tiles instead of 10 | Upgrade ordinary pipes | Pipes have nothing to improve |
| E46 | The sodium accumulator holds 20 MJ and moves 600 kW, against 5 MJ and 300 kW | Other sizes | "Cheap grid batteries" in the catalogue |
| E47 | Fertiliser is an item from phosphorus and nitrogen, used for 6 bioflux instead of 4 from the same fruit | Faster growing plants | A recipe is safer than a script on every plant |
| E48 | Uranium-233 and plutonium-238 are items of their own beside uranium and plutonium | One item per element | The catalogue names both |
| E49 | Mixed fuel uses 1 plutonium in place of the uranium-235 of ten ordinary fuel cells | A separate fuel cell | It works in every reactor |
| E50 | Rare gas, bittern and brine are fluids. All other mixes are items | All items | They are liquids and gases |
| E51 | Dumps take 10 or 20 at a time, and every byproduct, mix and residue can be dumped or vented. Dump and vent recipes open with the first technology that makes the byproduct and are hidden in the technology window | Show them all | 111 lines would bury the useful recipes |
| E52 | The elements, mixes, parts and dumps have a tab of their own in the crafting menu, sorted by element family. New buildings are in the usual tabs. The icons carry the chemical symbol | Mix them into the vanilla tabs | Over 100 items would swamp those |
| E53 | Icons are drawn by `tools/generate.py`, from tables with one line per element | Drawn by hand | They can be redone in one run |
| E54 | British spelling: aluminium, caesium, galvanised | American spelling | 0.1 used "aluminium" |
| E55 | Twelve technologies: tin and zinc, mix separation, trace recovery, brine chemistry, gas separation, silicon refining, refractory metals, rare earths, phosphorus, platinum catalysts, isotopes, helium | One per element | Costs run from 100 red and green to 1,000 with production science |
| E56 | "Tin and zinc" is now required before advanced circuits and ore centrifuging | Optional | Tin's first use is the advanced circuit, and the centrifuge handles both ores |
| E57 | Gleba's air opens with gas separation, so nitrogen needs no Gleba science | Behind Gleba science | The planet itself is the lock |
| E58 | The endless productivity technologies for steel, plastic, processing units and the like also cover the new recipes for the same product | Vanilla recipes only | Otherwise late factories would have to go back to the old recipes |
| E59 | New ores in old saves appear only in chunks not yet explored, at normal settings | Ask to regenerate | See R18 |
| E60 | Icons, colours and descriptions of all 121 new materials were chosen here | | No text or art was given |
| E61 | All costs of the new buildings were chosen here: air separator, vent, irradiation chamber, crusher, pole, pipe, accumulator | | None was given. They are listed in the numbers file |
| E62 | **Second use for phosphorus:** flamethrower ammunition, 3 steel, 1 phosphorus and 50 crude oil give 2, against 5 steel and 100 oil for 1 | No such recipe | The catalogue's "flamethrower ammunition" |
| E63 | Recipes that take productivity modules: all ore steps, all metal refining (titanium, chromium, calcium, niobium, zirconium, thorium, plutonium, phosphorus, silicon, zinc, tin), salt, sodium, tailings, spent fuel, holmium with rare earths, **the irradiation chamber**, superalloy, relict pack, everything smelted on the shattered planet, and all recipes for known products that vanilla allows it on, except the two in J17. The three catalyst recipes take it too: only the metal that comes back is exempt | None on new sources, as for splits | Follows vanilla. |
| E64 | Take no productivity: splitting water, air separation, concrete with calcium, all buildings, discoveries. No quality either on air, irradiation, catalysts, discoveries and gold by mercury | Allow it | Air and water cost nothing but power. The rest came with the copied recipes |
| E65 | Buildings: the air separator is a tinted oil refinery (5 x 5, 3 module slots, 6 pollution, medium voltage), the gas vent a chemical plant, the irradiation chamber a centrifuge (3 x 3, 2 module slots, 4 pollution), the bronze crusher an assembling machine 1 (120 kW against 90, 4 pollution, low voltage) | Other sizes, slots or voltages | Vanilla values of the copied building. Voltage follows the stage of the game |
| E66 | The galvanised pole is medium voltage | High voltage | It replaces the medium pole |
| E67 | New recipes for known products open with the old technology of the product, even when the new ingredient comes much later: tin advanced circuit with "Advanced circuit", brass magazines with "Military 2", processing unit on silicon with "Processing unit", europium quantum processors with "Quantum processor", fluorine enrichment with "Kovarex", oxygen oxidiser with "Space platform thruster" | With the technology of the new element | No strong reason; it came out this way while building |
| E68 | The advanced circuit with tin takes no lead, and concrete with calcium takes no iron ore. Sodium accumulators take no lead | Keep both | Tin solder replaces lead. See E42 |
| E69 | Thruster oxidiser from oxygen can be made only on space platforms, and takes 20 water | Anywhere | As the vanilla recipe |
| E70 | The recipe for enriching uranium with fluorine takes the same 60 seconds as Kovarex enrichment. The half time comes only from the cryogenic plant's speed of 2 | 30 seconds | No strong reason; it came out this way while building |
| E71 | Every new gas and liquid can be put in barrels, 12 kinds, with their own barrel recipes | No barrels | The game does it for every fluid. V6 and B33 rely on it |
| E72 | Dumps for things that only an asteroid, a barrel or decay gives open with ore washing. Dumps for traces: E93 | With the element's technology | The same rule as E51 |
| E73 | Elements without an outlet: aluminium, lithium, holmium, tungsten, fluorine, promethium chunks | Dump them too | They are only made on purpose, so nothing jams |
| E74 | Amounts of ore: cassiterite has the density of galena (3) but patches 20% rarer. Heavy mineral sand is twice as rich as chromite (16,000 to 8,000 in the formula) and both sit in 12 spots per region laid out like tungsten | Equal amounts | No strong reason; it came out this way while building |
| E75 | Cassiterite, brine, mineral sand and chromite each have size, richness and frequency in the map settings | None | Like every ore. See H12 for the shattered planet |
| E76 | Stacks: elements, mixes and salt 100, ores and crushed ore 50, everything that decays 50 | 100 for all | Vanilla ore and plate |
| E77 | Each element belongs to one of nine families, which decides its place in the crafting menu, its colour and its tooltip: 113 to 116 count as "other metals", scandium and yttrium as transition metals, germanium to tellurium as metalloids, selenium as a non-metal, lanthanum to lutetium as "Rare earths" | Other textbooks draw the lines elsewhere | No strong reason; it came out this way while building |
| E78 | Names of the buildings, recipes and technologies: air separator, gas vent, irradiation chamber, bronze crusher, galvanised pole; "Gold from anode slime with mercury", "Processing units drawn by neon laser", "Silicon in an iridium crucible" and so on; "Refractory metals", "Trace recovery", "Isotopes" | | None was given. See E60 for the items |
| E79 | The six new ores that chemistry uses are crushed like the others: 2 ore give 2 crushed ore in 1 second, 20% chance of stone | Other yields per ore | Same rule as 0.1 |
| E80 | The tab order inside "Elements": nine families, then mixes, parts, then dumps and vents. Ores, crushed ore, concentrates and salt are in "Intermediate products", machines, power links, cells and the gate in "Production", the rest with the vanilla thing they resemble | All 194 new items in the new tab | No strong reason; it came out this way while building |
| E81 | Text of every element (where it comes from, home, job, family) in the tooltips and the table | | Written while building, in `tools/elements.py` |
| E82 | Icons are made by a script: 64 pixels, the element's symbol and number in the Carlito font, coloured after the real substance as far as it has a colour | Drawn by hand | No artist |
| E83 | The 24 recipes for filling and emptying the 12 new barrels open with the ordinary "Fluid handling" technology, before any of these fluids can be made | With the technology of each fluid | The game adds barrel recipes there by itself |
| E84 | A dump recipe takes 2 seconds, a vent 1 second for 100 units. 20 at a time: granite, lead and zinc concentrate, stone, sulfur, iron and copper plates, carbon, ice. All others 10 at a time | One amount for all | The first group comes in larger amounts. No strong reason; it came out this way while building |
| E85 | No outlet either for tin concentrate, alumina, ores and crushed ores, uranium-233, plutonium-238, promethium-147, superalloy, bearings and fertiliser (in addition to E73) | Dump them too | They are only made on purpose, so nothing jams |
| E86 | Cassiterite and brine never appear in the starting area. Brine has 1.8 spots per square km against 2.5 for the ores, all of one size, and never runs dry | A small starting patch | As galena and bauxite in 0.1 **Changed in 0.2.11:** brine has 2.5 spots, see J22 |
| E87 | The chance is fixed at one trace in 1,000 centrifugings of 10 ore for the 15 planet and space elements together, about one an hour for a centrifuge without modules | One in 1,000 for each of the 15, which would be 13 an hour | It is the rate the card named and what 100 residue gave before: one element from 10,000 ore |
| E88 | The four dimension metals together come once in 10,000 centrifugings, so one of any kind comes once in 909 | The same chance as the others | The accepted catalogue makes them ten times rarer |
| E89 | Within each group every element is equally likely, whatever the ore | Chances by real geology, or a short list for each ore | A list for each ore would tell you which trace to expect, and M wants it random |
| E90 | Centrifuged ore leaves no residue any more. Only splits do | Residue and traces both | The trace takes its place. Two rare outputs for one purpose would be double |
| E91 | Platinum ore and the zinc recipe with strontium give traces like the six ores of Nauvis. Washing gives none. The refining of thorite and plutonium ore in the centrifuge gives none either | Nauvis ores only, as the catalogue has it; washing too | Both left residue before, as the ores did, and the other two never did |
| E92 | At most one trace comes out of a run. Productivity does not multiply it. Quality modules can raise its quality, because the game cannot switch that off for one product | No limit; no quality modules in the centrifuge | A single roll decides. E5 stays true for productivity |
| E93 | Whoever can centrifuge ore can also dump all 16 solid traces, in batches of 10 in a crusher. Lithium, holmium plates and tungsten plates get a dump for that | Dump with the element's own technology, as before | A trace can come long before that technology, and nothing may block for good. Storing them in a chest works just as well |
| E94 | Helium, nitrogen and fluorine come as a full barrel of 50, not as 20 units | A pipe on the centrifuge; leave the gases out | The centrifuge has no pipes, and a barrel goes on a belt like the rest. The empty barrel is yours to keep |
| E95 | Fluorine gets a barrel, which the game does not have. It can be emptied but not filled, and fluorine can be vented | Let players fill it | Otherwise fluorine could be shipped from Aquilo, which the game rules out on purpose |
| E96 | Residue keeps one use: with the trace recovery technology, 100 of it give one random element in 10 s in the ore centrifuge, with the same shares | Remove residue and the technology; dump only | Stocks from older games and from splits keep their worth. The 19 recipes for a chosen element are gone |
| E97 | One of the 19 comes out of 100 residue for certain, so 1 in 11 is a dimension metal. Before, those took 1,000 residue each | Keep 1,000 for them | A single recipe cannot have two prices |
| E98 | Trace recovery keeps its price of 200 red, green, blue and space packs | Cheaper, because it does less | The random element also comes without it |
| E99 | Traces start with the first centrifuged ore, not with a technology | With trace recovery | The catalogue calls it an extra from ordinary ore processing |
| E100 | No message and no alarm tell of a trace. The recipe's description warns of it, and the periodic table lights up, also for a barrel | A message for every trace | Finding and sorting it is the puzzle |
| E101 | One trace at the end of a belt does not stop it, because an inserter still reaches the ore behind it. About four do | Block at the first one | That is how belts work, measured in the test. The number of hours depends on the size of the line |
| E102 | In an old save, a centrifuge set to a chosen element changes to the random recipe and keeps its residue. A chemical plant set to helium, nitrogen or fluorine loses its recipe and stands idle | Stop all of them | The ore centrifuge has the new recipe and the chemical plant has not |
| E103 | Residue that is still inside a centrifuge working on ore is removed at the update, a few pieces at most. Residue in chests, on belts and elsewhere stays | Leave it | It would block the machine: it is no product of its recipe any more. The test on an old save found that |
| E104 | The new build is version 0.2.7 | Replace 0.2.6 | Same as K10 |
| E105 | The chance is the same for all three catalysts | A chance for each, by how long its recipe takes | M chose 1% for each run |
| E106 | At normal speed one palladium lasts about 3 minutes (2 s a run), one ruthenium 8 (5 s) and one iridium 13 (8 s). Speed modules wear them out as much faster |  | It follows from the times of the recipes, which stay as they were |
| E107 | One palladium now brings about 1,000 more petroleum gas, one ruthenium 10,000 ammonia, one iridium 200 more silicon. From asteroids, a palladium or ruthenium takes about 50 metallic chunks and an iridium 100, so palladium cracking pays only with platinum ore from the shattered planet, or where the metal is left over | Better yields to make up for it | Yields and other amounts were left alone. They can be raised if the recipes turn out not to be worth it. **Changed in 0.2.10,** see E113 |
| E108 | Wear is a matter of chance, not a counter: some catalysts last for 10 runs and some for 300 | An item with 100 uses | The recipe does it without a script, and catalysts still stack |
| E109 | Productivity does not multiply the catalyst, but it makes each run give more, so one catalyst goes further. Quality modules still do not fit | Productivity wears it faster | As J18 and E64 |
| E110 | The production statistics do not count catalysts, neither the ones going round nor the ones used up | Count both | Counting them would show each catalyst about a hundred times |
| E111 | The nuclear recipes that give something back (irradiation, thorium fuel, fluorine enrichment) do not wear anything | 1% there too | What they give back is no catalyst |
| E112 | The new build is version 0.2.9 | Replace 0.2.8 | Same as K10 |
| E113 | Palladium cracking and the iridium crucible work in batches five times as large: 150 light oil and 150 water give 150 petroleum gas in 10 s, and 100 stone, 20 coal and 100 chlorine give 30 silicon in 40 s. The rate and yield are the same, but a catalyst lasts five times as long: palladium 17 minutes and iridium 67. One palladium now brings 5,000 more petroleum gas, one iridium 1,000 more silicon | Leave them, although they did not pay; a lower chance than M's 1% | The chance stays the 1% that M chose, and both recipes are worth their metal again. Claude's judgement, as M asked (S9) |
| E114 | Ammonia with ruthenium keeps its small batch | Five times as well | 10,000 ammonia for one ruthenium is worth it already |

## N. Radiation

| No. | Picked | Alternatives | Why |
| --- | --- | --- | --- |
| N1 | Radioactive items harm whoever carries them or stands close, by distance | Only when carried, M's fallback if distance had not worked | **Decided by M on December 25.** Carried out in 0.2.8, with N2 to N32 |
| N2 | The reach is 8 tiles from the edge of the chest, belt or machine that holds them. The harm falls off fast: 73% of the full harm beside a chest, 53% at 2 tiles, 23% at 4, 5% at 6 | 5 or 15 tiles; the exact inverse square | One can still walk through a factory, but not live in it |
| N3 | Carried items count as distance 0, also in the hand, the trash slots and the trunk of the vehicle you sit in | Harm from the main inventory only | Otherwise they would be easy to hide |
| N4 | Four levels, by how fast an element decays. Strong 1: up to 20 minutes (radon, radium, polonium, protactinium, einsteinium, and the radon tracer). Medium 0.6: up to 60 (actinium, californium, berkelium, promethium-147). Weak 0.3: longer (curium, americium, plutonium-238). Faint 0.1: things that do not decay in the game | One level for all; real radiation doses | What decays faster radiates more. That is also the real rule |
| N5 | Faint are technetium, neptunium, plutonium, uranium-233, uranium tailings, fission products, minor actinides, irradiated curium and spent fuel cells, of uranium and thorium | Leave out spent fuel, since it is no element | Spent fuel is the most radioactive thing in a real plant |
| N6 | Uranium ore, uranium-235, uranium-238, fresh fuel cells, thorium and the ores of the dimensions harm nobody | Faint too | They radiate very little, and ordinary uranium mines and Kovarex plants stay as they are |
| N7 | Harm grows with the square root of the amount: 25 radium in the pocket make 5 a second, 100 make 10. All sources are added up before the root | Grow in proportion | A pile shields itself, and a full chest would otherwise kill at once. It makes no difference how a stock is divided |
| N8 | At most 20 health a second, before armour. A character has 250 | No limit | It leaves about 13 seconds to run |
| N9 | 1 health a second is taken off, because a body mends that much. Up to 100 faint, 11 weak, 2 medium or 1 strong item in the pocket are harmless | No threshold; 0.5 with a hard edge, as first built | A few spent cells must not kill someone who is away from the keyboard. The second reader found that the hard edge did |
| N10 | While radiation harms, health does not heal | Healing goes on | Healing gives 9 a second and would cancel nearly everything |
| N11 | 100 radium in the pocket kill in 28 seconds without armour |  | The result of the numbers above, measured in a test |
| N12 | Armour takes away 10% (light), 20% (heavy), 35% (modular), 50% (power), 70% (power MK2) or 80% (mech). Better quality gives no more | A radiation suit of its own; a lead lining for the armour grid | No new item to carry and craft. It shows in the armour's own tooltip |
| N13 | Energy shields do not help | They soak it up like any damage | One shield recharges faster than most radiation harms, so it would end the danger |
| N14 | New building: lead-lined chest. 1 steel chest and 20 lead plates, 1 s, 48 slots like the steel chest. Nothing gets out, and what is inside still decays | Shielding for every chest nearby; lead walls | A clear answer to storage. Walls would need a line of sight for every source |
| N15 | The lead-lined chest comes with uranium processing | With isotopes | Spent fuel comes with nuclear power, right after it |
| N16 | The lead-lined chest has no logistic version, and robots cannot be served from it | Requester and provider versions | Can be added when it is missed |
| N17 | Sealed as well: irradiation chamber (it is built with 100 lead plates), all reactors, burner and radioisotope generators, heaters, and the hub of a space platform | Only the chest | They are built to hold it. Passengers of a platform cannot leave its hub, which the second reader pointed out |
| N18 | Everything else lets it out: chests, refrigerated chests and vaults, wagons, cars, centrifuges, chemical plants and all other machines, labs, belts, inserters, robots, cargo pods, landing pads, items on the ground, other players and dead bodies | Machines shield | Belts and centrifuges are where you meet the elements |
| N19 | Inside a tank or spidertron nothing from outside gets in. Cars and trains do not protect | No vehicle protects | A way to work in a hot area |
| N20 | Only players are harmed, not biters, pets, buildings or robots | All living things | M asked for the player |
| N21 | Every player is checked once a second, in six groups. One player in the middle of 288 full belts costs about 2 ms once a second | All in the same tick, as first built; more often | The second reader pointed out that eight players would make one long tick |
| N22 | A line at the top of the screen shows the harm a second while there is any, yellow, or red from 5 on. The first time, a message explains it. Another one tells you when radiation has killed you | A Geiger counter sound; a flash | I cannot hear or see the game here, and a wrong sound every second would annoy |
| N23 | Every radioactive item says in its tooltip how strong it is | In its description | It is next to the decay time |
| N24 | A new kind of damage, radiation. Other mods can give armour a resistance to it, and it counts | Use poison damage | Poison has its own resistances |
| N25 | A map setting, Radiation harms players, switches it off. On by default | No setting | As for the other rules of the mod |
| N26 | In a game that had an older version of the mod, radiation is on. It starts two minutes after the update, and a message says so | Off until switched on; on at once | M asked for it, and nobody should die while loading a save |
| N27 | When the mod is added to an existing game without it, radiation starts switched off, like voltage and temperature | On | The same rule as for those |
| N28 | Radiation does not wait for a technology, and no element decays faster or slower because of it. E35 stays as it was |  | M confirmed the decay times in the same message |
| N29 | What radiates is not shown on the map or on the ground | Coloured areas around sources | The line at the top tells you when you are in one |
| N30 | Not tested here: how the line at the top looks, and a real player walking about. The test uses characters without a player and a stand-in for the screen |  | As T2 |
| N31 | A second reader, a subagent, went through the finished feature and found ten things. Eight were changed: platform hubs, small doses, trunks, robots and cargo pods, one long tick, missing hints, the notice after an update, and missing tests. The other two were the flash and sound (N22) and this list, which was not written yet | No review | The way M wants major features done. M's rule to build 0.2 without stopping for questions was taken to hold for this too |
| N32 | The new build is version 0.2.8 | Replace 0.2.7 | Same as K10 |

## Q. The order of technologies

| No. | Picked | Alternatives | Why |
| --- | --- | --- | --- |
| Q1 | Extra-high voltage needs metallurgic science, ultra-high also electromagnetic and agricultural, superconducting lines also cryogenic. They cost 500, 1,000 and 2,000 | One pack more for each | Each tier then uses metals of planets already visited |
| Q2 | Landing on the shattered planet costs 3,000 and needs every pack up to cryogenic, production and utility, but no agricultural and no promethium pack | Behind promethium science | The ship that can fly there exists by then. Promethium science should not be a gate to the next planet, because it needs biter eggs. **Confirmed by M on December 25** |
| Q3 | The gate costs 5,000 with the relict pack, and needs superconducting lines first | Ultra-high voltage | The feeders draw 4.5 GW each |
| Q4 | Each of the four dimension metals has one technology, all of them open after the gate, 1,000 each | A fixed order | M asked for a random and chosen order of dimensions |
| Q5 | The relict science pack looks like a pale blue cryogenic pack | New art | See S8 |
| Q6 | The relict pack goes into laboratories and biolabs | Biolabs only | A biolab stands only on Nauvis |

## V. Equipment tiers

Five agents and the main session built the parts of 0.2 side by side, each from a written brief. "The brief" in the tables below means that text, and "M's" numbers come from the designs M accepted. Every choice an agent made is listed.

| No. | Picked | Alternatives | Why |
| --- | --- | --- | --- |
| V1 | Tier 1 is always the building that exists today, under its old name. Higher tiers are new entities `ds-<name>-2`, `-3`, `-4` | New names for every tier | Old saves and blueprints keep working |
| V2 | The reactors keep their design numbers: `ds-nuclear-reactor-3` and `-4`, no tier 2 | Number them 2 and 3 | The design counts 1, 3, 4 |
| V3 | Names in the game are "Thruster 2", "Radiator 3" and so on, like "Assembling machine 2". The reactors are "Helium-cooled reactor" and "Thorium reactor" | Metal names for the buildings | The number shows the order. Technologies carry the metal: "Titanium thruster" |
| V4 | Look: a tinted copy of tier 1, amber for tier 2, violet for tier 3, red for tier 4, the same in every line. Icons also carry a small number. Not seen on a screen, because the test game has no graphics | A colour per metal | One colour code to learn |
| V5 | A recipe takes one of the tier below. A full-chain element that "Equipment tiers" lists again for the higher tier is paid again: titanium in thruster 3 and radiator 3, neodymium in robot 3, tungsten in drill 3, uranium in reactor 3 | Count it as already inside the lower tier | The accepted table lists them and gives "150 of each element" for a tier 3 item. Without it a tier 3 robot would cost only three pieces of byproduct |
| V6 | 20 units of a fluid count as one item: 100 or 160 for a chest, 160 for a turret, 400 or 600 for a vault, 3,000 for reactor 3 and radar 3, 4,000 for reactor 4 | 5 or 10 units per item | It was the rate of the trace recipes until 0.2.6 (E32). 3,000 helium is ten minutes of one air separator on Aquilo, or 60 barrels |
| V7 | Phosphorus, a full-chain element, costs the full 5 in solar panel 2 and nickel the full 8 in panel 3 | 1 or 2 as "additions" | The design's class table is for every full-chain element |
| V8 | Byproducts: rhenium 2, hafnium 5, samarium 10, thallium 5 for large equipment; beryllium, vanadium, yttrium, erbium, arsenic, dysprosium 2; rhodium, ytterbium, scandium, gallium 1; gadolinium 1 in the chest and 2 in the vault | Samarium and thallium 2 by their yield of 1 | Samarium 10 and thallium 5 were in the task and cost less than the cobalt and helium beside them. The rest follows yields: 2 for elements that split into 2 or 3, and 1 for scarce ones |
| V9 | Each recipe also takes some ordinary parts: processing units (thrusters 10 and 20, reactor 3 50, radar 3 20, vault 3 and plant 3 5, drill 3 and turret 3 2, chest 3 1), advanced circuits (plant 2 5, radar 2 20), 2 electric engines (drill 2), 4 batteries (turret 2), 10 or 50 quantum processors (thruster 4, reactor 4) | Only the new elements | A better machine needs better electronics |
| V10 | Crafting times 2 to 40 seconds, longer for higher tiers. No productivity bonus on any of them |  | None was given |
| V11 | Recycling returns a quarter of the first recipe. The recipes with argon or praseodymium still use more of the metal than recycling gives back, and are not recycled themselves |  | Closes a loop |
| V12 | Weight in a rocket is the same for all tiers of a line: panels, robots, drills, chests 20 kg, radar 25, turrets 40, plants and vaults 100, thrusters 200, reactors 1 t | Let the game add up the metal | It would make a solar panel weigh 531 kg and a chemical plant 836 |
| V13 | Health, size, module slots, storage slots and pipe positions stay as in tier 1 | Raise them too | One clear gain per tier, and upgrading in place needs the same size |
| V14 | Upgrade planners step through every line, also from the helium-cooled to the thorium reactor although the fuel changes. Robots have no such step, because the engine cannot replace them in place | No step to the thorium reactor | Asked for wherever the engine allows it. Swapping that reactor needs thorium cells at hand |
| V15 | Tier 2 of plant, drill and radar runs on medium voltage, tier 3 on high voltage | Keep the voltage of tier 1 | One rule for all three. Upgrading a drill field on a low-voltage line stops it until the poles are changed. **Confirmed by M on December 25** |
| V16 | Thrusters: All tiers burn the same fuel; only the effectivity changes: 2/3, 1, 1.5, 2.25 of today's | Lower fuel use at the same thrust | Thrust is fuel times effectivity, so more thrust and less fuel for the same thrust are one number |
| V17 | Thrusters: Thruster 1 keeps its recipe | Make it cheaper | It already needs nothing from another planet |
| V18 | Thrusters: 60 titanium and 200 argon instead of 100 titanium | 50 or 75 titanium | Saves enough to be worth the gas, which one separator makes in 200 seconds |
| V19 | Radiators: 150, 225 and 340 tiles; 20, 13 and 9 kg |  | The tiles were given. Each weight is two thirds of the one before |
| V20 | Radiators: Quality now adds to the tiles of a radiator, 30% a step as in most machines. In 0.1 it did nothing | Leave quality out | The rule says quality works on top of tiers |
| V21 | Radiators: The share covered is tiles covered over tiles of platform. In 0.1 the number of radiators needed was rounded up first, so platforms that are only just too big now get warmer much more gently | Keep the rounding | Radiators of different sizes cannot be counted by the piece |
| V22 | Radiators: The platform's status says for how many more tiles radiators are needed, not how many radiators | Convert to tier 1 radiators | There are three sizes now |
| V23 | Solar panels: 60, 90 and 135 kW; 0, 15 and 30% of that at night (13.5 and 40.5 kW) |  | The shares were suggested. A tier 3 panel gives by night two thirds of what tier 1 gives by day |
| V24 | Chemical plants: Speed 1, 1.5, 2.25. Power 210, 315, 470 kW, so a batch costs the same. Pollution 4, 3, 2.25 a minute, so a batch makes 1, 1/2, 1/4 | Less power for a batch too | The design promises speed and less pollution |
| V25 | Chemical plants: The recipe categories are copied once more at the very end of loading, and so include what other parts or mods add to the vanilla plant | Copy once | They must accept everything the vanilla plant does |
| V26 | Robots: Speed and battery 1.5 and 2.25 times, power per tile the same, load the same. So one charge also carries them further | Save power for each tile | Faster robots with the old battery would spend their time charging |
| V27 | Robots: Two neodymium and one praseodymium instead of five neodymium |  |  |
| V28 | Robots: One technology per tier covers both kinds of robot | Two technologies | They share every element |
| V29 | Mining drills: Speed 0.5, 0.75, 1.125 a second. Area 5x5, 7x7, 9x9 tiles. Power 90, 135, 200 kW. Pollution 10, 15, 22 | Area 1.5 times as large each | Whole tiles only: the area grows 1.96 and 1.65 times. The big drill of Vulcanus stays ahead with 2.5 and 13x13, and only it halves the ore used |
| V30 | Reactors: 40, 90 and 160 MW | 60 MW for tier 3 | 90 is 1.5 times 1.5, as if a tier 2 stood between. 160 is the "four times" of the design |
| V31 | Reactors: The helium-cooled reactor burns ordinary uranium cells and gets 1.5 times the heat from each | A fuel of its own | "Less fuel for the same heat" |
| V32 | Reactors: Uranium-238 150 is the uranium in the helium-cooled reactor, as shielding | Uranium-235 | It gives the surplus a use |
| V33 | Reactors: All reactors count as neighbours of each other, whatever the tier | Only the same tier | Mixed blocks keep working while they are upgraded |
| V34 | Reactors: A thorium cell holds 32 GJ, so it lasts 200 seconds, the same as a uranium cell in tier 1. The rocket weight is the same, 100 kg | 8 GJ | Four times the heat with no extra handling |
| V35 | Reactors: Ten cells take 19 thorium, 1 uranium-233 and 10 iron. Ten spent cells give 1 uranium-233 and 9 thorium in 60 seconds in a centrifuge. So the uranium-233 comes back whole and ten thorium are used up | Less uranium-233 back, so that the irradiation chamber is always needed; some more, as in a real breeder | "Breeds its own fuel", and nothing is gained. The chamber is needed for the first batches and for every new reactor. **Open to M** |
| V36 | Reactors: Neither recipe takes a productivity bonus, unlike the uranium cell, and reprocessing takes no quality bonus | Allow it on the cells | A bonus would breed uranium-233 from nothing |
| V37 | Reactors: Spent thorium cells give no fission products | Give some | One source per mix (E17) |
| V38 | Reactors: Fuel cells look like uranium cells, tinted cyan |  |  |
| V39 | Laser turrets: Damage 1, 1.5, 2.25; reach 24, 27, 30; power per shot 800, 600, 450 kJ | Reach 1.5 times | 36 and 54 tiles would outrange everything but artillery. For the same damage a tier 3 turret uses a quarter of the power |
| V40 | Laser turrets: Rate of fire unchanged. All laser research counts for every tier |  |  |
| V41 | Cold storage: Chest and vault are two lines, with two technologies each ("Refrigeration" and "Cryogenic storage") | One line, from chest 1 to vault 3 | They differ in size, coolant and price, and the vault opens only with Aquilo's science |
| V42 | Cold storage: Contents spoil at 25, 16.7, 11.1% in chests and 10, 6.7, 4.4% in vaults | Suggested .83/.89 and .93/.955 | The same numbers, exact |
| V43 | Cold storage: The push-back on the spoil timer keeps the fractions that rounding used to drop | Round down | Vault 3 would spoil at 5% instead of 4.4% |
| V44 | Cold storage: Power and coolant are the same for all tiers: 100 kW for a chest, 500 kW and fluoroketone for a vault. Helium and nitrogen are only in the recipes | Vault 3 cooled by helium | An upgrade should not need new pipes |
| V45 | Cold storage: Upgrading a vault in place loses the coolant inside it, 400 units at most, and a chest needs a few seconds to get cold again | Carry it over | The hidden cooler is built anew |
| V46 | Cold storage: Refrigerated wagon and cooled cargo bay have no tiers | Add them | The design names only chest and vault |
| V47 | Prospector radars: Range 24, 36, 54 chunks; near area 2, 3, 4 chunks; power 0.6, 1.2, 2.4 MW at the same energy per sector | The same power | The area grows 2.2 times a tier. A full sweep takes about 7, 7.5 and 8.5 hours |
| V48 | Prospector radars: The near scan runs once a second in tiers 2 and 3 (1.2 and 2.4 MJ) | 250 kJ as in tier 1 | It would redraw 81 chunks ten times a second. The game's own manual advises once a second |
| V49 | Prospector radars: Nothing changes in what a radar can find. The catalogue's "finds deeper ore" became range | A deeper layer of deposits | The design says range |
| V50 | Technologies: 23 technologies, one per line and tier (robots share). Costs: tier 2 300 to 500 (vault 1,000), tier 3 1,000 to 1,500, thruster 4 2,500, thorium reactor 3,000, all 60 seconds |  | None was given |
| V51 | Technologies: Each needs the packs of every place its materials come from, so thruster 4 and the thorium reactor need the agricultural pack that the way to the shattered planet avoids | Leave it out | Zirconium needs magnesium, which is behind Gleba's science today |
| V52 | Technologies: Packs beyond the materials: production for drill 3 and the helium-cooled reactor, utility for robots 3, military for the turrets, production and utility for chemical plants 2 and 3, radiator 3, solar panel 3 and thruster 3 |  | They follow the vanilla technologies of the same machines |
| V53 | Technologies: Chemical plant 2 needs advanced asteroid crushing for nickel, so it comes after Gleba, like plant 3 | Another alloy | Stainless steel is in the catalogue |
| V54 | Power cells are not among the equipment tiers here. See W44 to W59 | | They belong to the power part |
| V55 | Not tested: looks, tooltips on a screen, the far range of the radars (read from the game's data; the test only saw the sectors next to them), a first ship under asteroid fire, how large a save grows with a tier 3 radar |  | No screen here, and a full sweep takes hours |

## B. Jobs of the byproducts

| No. | Picked | Alternatives | Why |
| --- | --- | --- | --- |
| B1 | **Boron.** Boron carbide wall: 800 health (stone 350); physical 6 / 40%, impact 45 / 70%, explosion 20 / 50%, fire 100%, acid 90%, laser 80% | A smaller step of 1.5; a new gate too | Meant for late biters: 16 blows of a big biter against 6. There is no boron gate, ordinary gates connect to it |
| B2 | 5 stone walls + 1 boron + 5 coal give 5 walls in 5 s | 1 boron for each wall | The brief's 1 to 2 is taken per batch. Walls are needed by the hundred, and 1 boron comes from about 250 brine |
| B3 | Coal in the wall recipe | The carbon item | Carbon needs Vulcanus research, and the wall would come far too late |
| B4 | **Bromine.** Bromine capsule: 16 damage every half second instead of 8, same radius 11 and 20 seconds. 1 poison capsule + 1 bromine, 8 s, red-brown cloud | Wider or longer cloud | One clear difference |
| B5 | **Iodine.** Medical kit heals 250 at once, which is a full character without bonuses (a fish heals 80), half a second between uses, does not spoil, stacks to 50. 1 iodine + 2 plastic + 1 iron plate, 4 s | Healing over time; 100% healing | One number, no script |
| B6 | The medical kit's icon is a pink repair pack with the iodine badge, and its sound is the repair pack's | New art | No new art in 0.2 |
| B7 | **Germanium.** Infrared gun turret: range 26 (gun turret 18, laser 24); damage, speed and health unchanged, no power. 1 gun turret + 2 germanium + 2 advanced circuits, 8 s | Range 22 or 30; power use | Clearly longer than a laser turret, still shorter than rocket turrets and big worms |
| B8 | **Terbium.** Stack inserter 1.5 times as fast, same energy per movement. 1 stack inserter + 1 terbium + 10 copper cable, 1 s | Double speed | The usual step of 1.5 |
| B9 | **Lutetium.** Lab at speed 2, 180 kW (lab 60), 2 module slots, medium voltage. 1 lab + 2 lutetium + 5 processing units, 5 s | Speed 1.5; more slots | The biolab keeps its place: half the packs used, 4 slots, but Nauvis only |
| B10 | The lutetium lab copies the pack list of the ordinary lab at the very end of loading | Copy once | It also takes packs that other mods add |
| B11 | **Osmium.** Rounds with 36 damage (uranium 24). 10 piercing magazines + 1 osmium give 10, 20 s | 1 osmium for each magazine; made from uranium rounds | Osmium is 1 from 10 platinum group metals. No resistance trick: 36 in one hit already beats armour better |
| B12 | **Thulium.** Sampling kit that reads 120 tiles (48 today). 1 sampling kit + 1 thulium + 5 circuits | 96 tiles | Thulium is the scarcest rare earth |
| B13 | **Barium.** Drilling mud is a module with +40% speed and no extra power, only for the deep drill, kept and not used up. 2 barium + 10 stone + 100 water, 5 s | Used up as a fluid or fuel | Real mud goes round and round. No script. Three give +120%: a level 3 speed module gives +50% but costs power. Speed modules still fit |
| B14 | The mud gives nothing back in a recycler | Give back barium | It is mud |
| B15 | To keep mud out of other machines, every machine with module slots lists the four vanilla module kinds plus those of other mods known at that moment | Let it fit everywhere | The engine has no other way. A mod that adds a module kind even later has to add itself to machines |
| B16 | Beacons do not take mud | Allow | "Only fits the deep drill" |
| B17 | **Radon.** Tracer: used on yourself, finds deep uraninite within 1,000 tiles. Decays in 10 minutes into lead, ignores cold storage. 1 radon + 2 iron plates + 1 plastic, 2 s | A building; thrown; shorter reach | At 1,000 tiles about three uses in ten on new ground find one. A radar reaches 768 |
| B18 | It says when it finds nothing new, and that deep deposits lie only under Nauvis when used elsewhere. It is used up either way | Refuse use elsewhere | The engine takes the item before a script hears of it |
| B19 | **Deep uraninite.** Weight 10 beside 45, 35 and 20, so one deposit in eleven. Other deep deposits get 9% rarer: 2.5 for each radar in the test, still inside M's 2 to 3 | An extra roll that leaves the others alone | The brief says "beside" |
| B20 | It holds a quarter of the ore of other deposits, about 2 million | The same 8 million | Uranium goes much further than iron |
| B21 | It needs sulfuric acid, like surface uraninite, 10 for each 10 ore | No acid | Same rule everywhere; the deep drill has the pipe |
| B22 | Its size and richness follow the uranium slider of the map | None | As the other deep ores follow theirs |
| B23 | Radars and exploring spidertrons say nothing about it. Once a tracer has placed it, it is on the map and in the survey like any other | Never show it | After the find it is ordinary ore |
| B24 | **Old saves:** deposits already found stay. Cells that were rolled but not found are rolled again. The places stay the same, but the ore in them can change | Leave rolled cells alone; add extra uranium | Otherwise uranium would be missing around every old base. Checked with a save from before |
| B25 | **Krypton.** Insulated heat pipe: on a freezing platform a machine beside it takes half the heat. 1 heat pipe + 1 aluminium + 2 krypton, 1 s. Everything else as a heat pipe | Less loss along the pipe; an effect on Aquilo too | Heat pipes lose nothing by themselves in Factorio: machines beside them take the heat, and on Aquilo the engine does that where the mod cannot reach. **On the surface of Aquilo or the shattered planet this pipe is no better than an ordinary one** |
| B26 | A machine touching both kinds of pipe uses the insulated one. The upgrade planner does not suggest this pipe | First pipe found | An ordinary pipe is as good on every planet |
| B27 | **Tellurium.** Radioisotope generator: 1 MW, no pollution, 3 by 5 tiles, looks like a green steam engine. 5 tellurium, 20 steel, 20 lead, 50 copper, 5 processing units, 10 s. Burns only what the grid asks for | 500 kW; always burning | As much as 17 solar panels at noon, and steady in the dark. A real one cannot be turned down |
| B28 | Plutonium-238 holds 1.2 GJ and americium 3.6 GJ. In the radioisotope generator (1 MW) that is 20 and 60 minutes. Plutonium-238 also has a generator of its own with 3 MW, where a piece lasts 7 minutes (B45 to B49) | One generator for both, as in 0.2.0 to 0.2.9 | The plan calls plutonium-238 "short and strong", but power belongs to the generator and not to the fuel in this engine. **Settled on December 25** on Claude's judgement, as M asked (S9). Carried out in 0.2.10 |
| B29 | Both keep their own decay timer (4 hours) in the generator. What decays there moves to a second slot, where an inserter takes it out | Let it block the fuel slot, which it did in the first test | An idle generator would jam |
| B30 | **Polonium.** Heater: 2 by 2 tiles, 2 MW, up to 500 °C, 240 MJ for each polonium, so 2 minutes. It burns all the time, needed or not. 10 steel, 10 lead, 5 heat pipes, 4 s. No limit on where it stands | 1 MW; the size of a heating tower | As strong as the electric heater, without power. The heating tower's sprites are shrunk to two thirds, without its pipe patches |
| B31 | No polonium in the building itself, no xenon in the ion thruster, no radon in anything but the tracer | A starting charge | They are fuel, and polonium and radon decay |
| B32 | **Technetium.** Heat exchanger with 20 MW instead of 10. 1 heat exchanger + 5 technetium + 10 steel, 5 s. Same size and temperature | Hotter steam | Twice the heat in the same space; two steam turbines more for each |
| B33 | **Xenon.** Ion thruster: 0.15 xenon a second at full thrust, a quarter of the thrust of the 0.1.1 thruster, which is thruster 2 now (three eighths of the new thruster 1). Nine on a 41 by 41 platform fly 132 km/s against 241. 5 low density structure, 10 processing units, 5 electric engines, 50 cable, 10 s | 0.6 a second, tried first | A flight to Vulcanus with nine takes about 150 xenon, three barrels. At 0.6 it would be twelve, hours of air separation |
| B34 | Both boxes of the thruster hold xenon, 20 units each. A row passes it on in two lines, which a pipe round one end joins | A script that shares it; a second gas | The engine wants two boxes. No script needed |
| B35 | Xenon got the fuel value of thruster fuel, 50 kJ a unit | None | Without a fuel value the engine gives no thrust |
| B36 | Stone walls, gun turrets, stack inserters, labs and heat exchangers name the new version as their upgrade in the upgrade planner | No default upgrade | They are strictly better, and replace in place |
| B37 | Technologies (count, packs): boron, bromine and iodine 200 red green blue military; infrared sights 200 the same; drilling mud 200 red green blue; rare earth instruments (lab and kit) 500 with space and electromagnetic; terbium inserter 1,000 with space, production, utility, agricultural and electromagnetic; osmium rounds 1,000 with space, production, utility and military; krypton and xenon devices 500 with space; radioisotope heat (generator, heater, exchanger) 500 with production; radon tracer 300 with production | Add the recipes to the technologies that split the mixes | Those already open up to 22 recipes, and some of these need military or space packs. Each group stays with the source of its elements |
| B38 | The terbium inserter has a technology of its own | With the other rare earths | The stack inserter needs Gleba, the lab and kit do not |
| B39 | Every one is a tinted vanilla building. Text and names are ours | New art | S8 |
| B40 | Recycling: walls, bullets, capsule, medical kit and buildings give back a quarter as usual; sampling kits, mud and tracer give no parts back | All or none | The kit works for good, the other two are used up or mud |
| B41 | **Not tested:** how anything looks or sounds (no screen here), using capsules as a real player, dragging the kit over 120 tiles with a mouse |  | The engine runs without graphics here. Capsules were used by a character through a script |
| B42 | Tooltips show tiles covered (radiators), output at night (panels), spoil speed (chests and vaults, also tier 1) and the lowest voltage of each machine | None | No strong reason; it came out this way while building |
| B43 | Medical kit weighs 10 kg, radon tracer the same. Both use the raw fish's action, so they work only on yourself | Throwable | Copied from the fish |
| B44 | Byproducts with a second use as accelerator target or beam: bismuth (5 discoveries), curium (3), americium (2), neon (2), boron (1). Gallium also keeps its solar panel from 0.1 | Only full chains as targets | Real reactions. A discovery is made once, so the one job still stands |
| B45 | Name: plutonium-238 generator. 3 MW, 3 by 5 tiles, an orange copy of the other one | Strong radioisotope generator; 2 or 5 MW | Three times the power is worth a building of its own |
| B46 | It costs 1 radioisotope generator, 5 tellurium, 100 copper plates and 5 processing units, 10 s, so twice the tellurium and processors for three times the power | From scratch | It is an upgrade of what one has |
| B47 | It comes with the radioisotope heat technology, whose price stays 500 packs | A technology of its own | One more step for one building would be too much |
| B48 | It takes plutonium-238 only. The ordinary generator still takes both fuels | Plutonium-238 only in the new one | Generators in old saves keep running |
| B49 | It cannot be placed over the ordinary generator to replace it, and is sealed against radiation like it (N17) | Replace in place | Their fuels differ, so a swap could leave americium behind |

## W. Lines, relay, beams and cells

| No. | Picked | Alternatives | Why |
| --- | --- | --- | --- |
| W1 | Lines: Tiers 6 and 7 are shown as "Superconducting line" and "Niobium line", tiers 4 and 5 as "Extra-high voltage" and "Ultra-high voltage". Colours: green, yellow, turquoise, violet | Voltage names for all | The first two are named for the voltage, the others for the material |
| W2 | Lines: Towers reach 36, 40, 44 and 48 tiles (high voltage: 32) | 32 for all | Each tier is a small step up in reach as well |
| W3 | Lines: Extra-high and ultra-high towers feed the same 4x4 area as a big pole. Superconducting and niobium towers feed 3x3, half a tile past their foot | Zero area | Zero would connect nothing. Measured: a lamp beside the tower runs, one a tile away does not |
| W4 | Lines: **A superconducting or niobium tower of higher quality feeds further than what touches it** (one tile per quality level, as with every pole in the base game) | Forbid quality towers | The game has no switch for this on a pole. **Settled on December 25** on Claude's judgement, as M asked (S9): kept |
| W5 | Lines: Substations: extra-high reaches 20 and feeds 20x20, ultra-high 22 and 22x22 (vanilla 18 and 18x18) | Same as vanilla | A reason to build them besides the limit |
| W6 | Lines: Extra-high tower: 5 steel, 4 titanium, 2 chromium, 8 copper cable |  | Close to the high voltage tower, with the two new metals |
| W7 | Lines: Ultra-high tower: 5 steel, 4 titanium, 2 holmium, 50 nitrogen |  | As above |
| W8 | Lines: Superconducting tower: 5 steel, 4 superconductor, 40 helium |  | As above |
| W9 | Lines: Superconducting tower with indium: 1 indium and 10 helium instead of 40 | Half the helium | A clear reward for a scarce byproduct |
| W10 | Lines: Niobium tower: 5 steel, 5 niobium, 5 titanium, 40 helium. No indium version | Indium here too | Indium has one job, and the design names the superconducting line |
| W11 | Lines: Extra-high substation: vanilla substation, 10 titanium, 5 chromium, 5 advanced circuits. Ultra-high substation: extra-high substation, 10 titanium, 5 holmium, 100 nitrogen | From scratch | Substations are upgraded step by step |
| W12 | Lines: Transformers. Extra-high: 40 steel, 20 titanium, 10 chromium, 5 silver, 200 cable. Ultra-high: 60 steel, 30 titanium, 20 holmium, 10 silver, 400 cable, 200 nitrogen. Superconducting: 60 steel, 50 superconductor, 20 silver, 400 helium. Niobium: 60 steel, 50 niobium, 50 titanium, 20 silver, 400 helium | No silver | The element catalogue gives silver to substations and transformers |
| W13 | Lines: Helium and nitrogen are paid once, when the tower is made | A steady flow | A line that needs a pipe would be a different kind of building |
| W14 | Lines: Substations of all kinds can be replaced in place, like towers. This makes the vanilla substation replaceable too | Remove and rebuild | Lines can already be upgraded in place |
| W15 | Lines: Niobium lines: a technology of its own, 3,000 of every pack except agricultural, military and promethium, after niobium refining and superconducting lines | Inside niobium refining | The brief asks for its own. It takes no agricultural pack, like the gate before it |
| W16 | Relay: One relay takes up to 200 MW, one receiver gives up to 200 MW | A receiver without a limit | Same number for all three buildings. 200 MW in gives 180.5 MW out |
| W17 | Relay: 5% is lost on the way up and 5% on the way down. Rubidium: 2% and 2% | One loss per relay | "5% per hop" has two hops. Rubidium saves 60% of the loss: 192 instead of 180.5 MW |
| W18 | Relay: The relay feeds its own platform first, and the ground gets the rest | Ground first, or no power for the platform | The accepted power design says the station can also power the platform |
| W19 | Relay: A receiver works on any voltage, a ground station needs high voltage | High voltage for both | Generators accept any line too, and the receiver is for outposts |
| W20 | Relays and stations work only on real planets, not in dimensions |  | The design excludes dimensions |
| W21 | Relay: Every relay on every platform parked at the planet counts, also several on one platform | One per platform | "Several relays add up" |
| W22 | Relay: The state of a relay is checked every second and whenever a platform changes state | Every tick | Costs almost nothing, and a departure stops it at once |
| W23 | Relay: Costs. Station: 50 steel, 50 aluminium, 20 processing units, 10 silver, 200 cable. Relay: 20 low density structures, 50 aluminium, 20 processing units, 200 cable. Receiver: 50 steel, 50 aluminium, 10 processing units, 200 cable. Rubidium relay: a relay, 5 rubidium, 20 processing units |  | All from Nauvis, because the relay comes before other planets. Rubidium as a byproduct in large equipment |
| W24 | Relay: Technology "Platform power relay": 300 of the first three packs and space science, 30 s, after high voltage, space science and mix separation. The rubidium relay is in it | A second technology for rubidium | Rubidium comes from Nauvis, at the same stage |
| W25 | Beams: The route length is the shortest way over the connections of the star map, whether or not they are discovered. Nauvis to Aquilo is 45,000 km, so it is too far: send by way of Gleba or Fulgora | Straight distance | Uses numbers the player can see. Relaying through a second planet costs a second loss |
| W26 | Beams: Vulcanus to Fulgora is 30,000 km, the second class |  | Follows from the same rule. The design text says 15,000 links all four, which holds only by way of Nauvis or Gleba |
| W27 | Beams: Any beam to or from the shattered planet has K 8 GW and needs the relay platform. The kind of relay there makes no difference, one is enough, and it takes no share | 5% per hop there too | The design gives K and the platform, not a further loss |
| W28 | Beams: Planets of other mods further than 30,000 km cannot be reached | The third class for them | The third class belongs to the shattered planet |
| W29 | Beams: Transmitters of different kinds on one pair share one curve, with K scaled by the mean of their factors, weighted by power (caesium 1.5, niobium 10, plain 1) | The best factor for all, or a curve each | The best for all would let one caesium transmitter lift nine others. A curve each would break "over the sum of all transmitters" |
| W30 | Beams: With many niobium transmitters, adding plain ones can lower what arrives by one or two percent |  | A side effect of the mean. Worked out on paper for 90 GW to the shattered planet |
| W31 | Beams: A transmitter draws only what the receivers can use | Always the full 0.9 GW | Nobody wants to burn power for nothing |
| W32 | Beams: A receiver gives up to 5 GW, on any voltage | 1 GW, or no limit | One feeds a superconducting line. Niobium beams need several, which then share |
| W33 | Beams: Receivers share by how much room each has, so what one does not need goes to the others | Equal parts only | No power is wasted |
| W34 | Beams: When several planets send to one that needs less, each is reduced by the same share | First come, first served | No planet is preferred |
| W35 | Beams: Transmitters send energy in steps of a quarter of a second. Buffers hold half a second, 2.5 GJ in a receiver | Every tick | Fifteen times less work. After a change of load the measured power takes some seconds to settle |
| W36 | Beams: Niobium transmitter draws 18 GW and needs a niobium line. It stops on anything lower |  | Design |
| W37 | Beams: A planet can be chosen only in range. It can be chosen without the technology, receiver or relay, and the window says what is missing | Hide it | The player learns what to build |
| W38 | Beams: Several forces: each has its own relays, receivers and curves | Shared | Multiplayer teams |
| W39 | Beams: The window opens with the normal "open" control and lists the planets already discovered, with distance, what this transmitter alone would bring, and what is missing | A signal, a map tool | Design asks for a small window |
| W40 | Beams: The target is copied by copy and paste of settings and kept when a transmitter is upgraded. **It is not kept in blueprints** | Blueprint tags | The common event code of the mod passes no tags. A known gap |
| W41 | Beams: Costs. Transmitter: 100 titanium, 100 holmium, 50 supercapacitors, 100 processing units, 200 concrete. Receiver: 100 titanium, 50 superconductors, 50 processing units, 200 concrete. Caesium: a transmitter, 2 caesium, 50 processing units. Niobium: a transmitter, 200 niobium, 200 titanium, 200 superconductors, 50 quantum processors |  | 100 and 200 are tiers 2 and 4 of large equipment. Caesium counts as scarce, so 2 |
| W42 | Beams: Technologies. "Power beam" 1,500 (15,000 km), "Long-range power beam" 2,000 (30,000 km, and the caesium transmitter), "Deep-space power beam" 4,000 (shattered planet, needs landing there), "Niobium power beam" 4,000 | Caesium and niobium transmitters in other technologies | The first needs ultra-high voltage and the relay. Niobium beams are apart from niobium lines, so that nobody has to research beams for the gate |
| W43 | Beams: Packs. Power beam: first three, space, metallurgic, electromagnetic, agricultural. Long: also cryogenic. Deep space: also production and utility. Niobium: also relict |  | Those of the lines and planets they need |
| W44 | Cells: One charger for all three cells: 50 MW, high voltage. 22, 110 and 550 seconds per cell | A charger per cell, or 20 MW | Four of them fill a high voltage line. Two chargers of normal pace keep about 45 lead generators running |
| W45 | Cells: Charging takes 10% more than the cell holds, 1.1, 5.5 and 27.5 GJ. A round trip gives back 90.9% before wear | 4% like a transformer | Lines and beams should stay the better way over a distance they can cover |
| W46 | Cells: A worn-out cell is lost with the charge that was put in, and nothing is returned | Scrap metal back | Simple. Losses with wear: 13.6%, 10.9%, 9.5% |
| W47 | Cells: Quality changes nothing about a charger or about what a cell holds. Generators of better quality give more power (up to 2.5 times) from the same energy | Block quality generators | That is how generators behave in the base game, and no energy is gained |
| W48 | Cells: A dimension's bonuses do not reach the charger |  | Rule R22. Measured |
| W49 | Cells: Chargers are not slowed by a dimension's penalties either |  | One switch covers both |
| W50 | Cells: Generators have no pollution, need no heat on cold planets, and also run on platforms | Ground only | The accepted power design says cells also serve ships, and cells have to start a base on Aquilo |
| W51 | Cells: Generators hold 1 stack of full and 1 stack of empty cells, 50 each. They stand on 3x5 tiles |  | The base game's own burner generator, which it never uses |
| W52 | Cells: A generator holds its energy only as cells, so a new one starts at once |  |  |
| W53 | Cells: Lead cell: 10 lead, 1 steel, 40 sulfuric acid. With antimony: 5 lead and 1 antimony |  | Half the lead for one byproduct |
| W54 | Cells: Nickel cell: 5 nickel, 1 lanthanum, 2 steel, 2 plastic. With cadmium: 1 cadmium instead of lanthanum | 8 nickel | 5 is tier 2 of small equipment |
| W55 | Cells: Lithium cell: 8 lithium, 8 cobalt, 1 advanced circuit, 2 plastic | Lithium plates | 8 is tier 3 of small equipment. The catalogue counts lithium, not the plate |
| W56 | Cells: Recycling a nickel cell never returns lanthanum, and recycling a charged cell gives a quarter of charged cells |  | Rule on recycling: a cheaper recipe leaves it out |
| W57 | Cells: No productivity on cells | Allow it | They are equipment |
| W58 | Cells: Costs. Charger: 40 steel, 40 lead, 20 advanced circuits, 200 cable. Generators. Lead: 20 steel, 10 gears, 5 advanced circuits, 50 cable. Nickel: 20 steel, 20 nickel, 10 advanced circuits, 100 cable. Lithium: 40 steel, 30 cobalt, 10 processing units, 200 cable |  | Tiers 2 and 3 of medium equipment |
| W59 | Cells: Technologies. Lead cells: 150 of the first three packs, 30 s, after batteries, high voltage and mix separation. Nickel cells: 500, also space, production, utility, electromagnetic, agricultural, after advanced asteroid processing and rare earths. Lithium cells: 1,000, also cryogenic | Nickel with cadmium before Fulgora | One technology per cell. It means the cadmium recipe saves lanthanum but does not open nickel cells earlier |
| W60 | Looks: Lines, substations and transformers are tinted copies. Relay, station, receivers and transmitters are the turning radar dish in different colours, twice the size for beams (6x6). Icons carry a small mark | Other buildings | A dish says "sends power through the air". No beam is drawn. **Nobody has seen any of it on a screen** |
| W61 | Looks: Cells are tinted batteries, dark when empty and with a lightning mark when charged. The charger is a tinted assembling machine 3 |  | As in the rest of the mod |
| W62 | Not tested: The transmitter's window was run against a stand-in for a player, not with a real one: clicks, layout and closing are unseen |  | No screen here |
| W63 | Not tested: No test with two forces, with dozens of links at once, or with a platform that really flies away on its own engines. The test puts it on the route by script |  | Time, and the engine reports the same state |
| W64 | Cables reach 30 tiles from every new transformer. Stacks: transformers and generators 20, relays and beam buildings 10 | Reach of the towers | The first is close to the high voltage tower's 32. No strong reason; it came out this way while building |
| W65 | Relays: energy moves four times a second, stations draw only what the relays pass on, and several stations, relays or receivers share by the room each has | Other rules than the beams (W31, W33, W35) | Same way of working as the beams |
| W66 | Relays and stations have 400 health, transmitters and receivers 800, cell generators 400 | | Copied or by size. No strong reason; it came out this way while building |
| W67 | A beam can only be aimed at places with a surface that can be landed on, and a target you have not discovered is not listed. A pasted target that is out of range is ignored | Show all | See W37 and W39 |
| W68 | Names: relay ground station, platform relay, relay receiver, beam transmitter and receiver, cell charger, lead/nickel/lithium cell generator, "HV/EHV transformer" and so on | | None was given |
| W69 | Transformers move energy every 6 ticks and hold two such steps in their buffer. All new ones have 200 health | | As the 0.1 transformers |
| W70 | Voltage: generators, heaters and the sodium accumulator work on any line | A tier for each | No strong reason; it came out this way while building |
| W71 | Beam buildings and relay ground stations cannot stand on platforms, relays only there | Everywhere | Their job |
| W72 | A machine that needs a lower voltage also runs on every new line, up to a niobium line of 20 GW | An upper limit for each machine | As in 0.1. Transformers are for limits and for long lines, not for protecting machines |
| W73 | The window of a beam transmitter opens with an empty hand, within reach or in remote view | Only when standing beside it | Transmitters stand far from each other |
| W74 | Relays, receivers, transmitters, feeders, ports, transformers and the shield each show their state as a coloured status line in their info panel | An icon above the building | Same as the 0.1 machines |

## H. The shattered planet

| No. | Picked | Alternatives | Why |
| --- | --- | --- | --- |
| H1 | Promethium science still opens the way to the planet, so a player who has it but not the landing technology can also land, only without the new recipes | Make promethium science need the landing technology, or block landings by script | The game has one switch for flying to and landing on a place. Old saves already use that route. **Settled on December 25** on Claude's judgement, as M asked (S9): kept. It fits Q2, landing before promethium science |
| H2 | The planet keeps the setting that lets ships turn around on the way when their conditions are met. A supply ship therefore has to wait for cargo ("more than 9 relict packs"), not for time or "all requests satisfied", or it turns around in mid-flight. The technology says so | Normal waiting at the planet | Without it, promethium collectors could no longer turn around and would have to fly all 4,000,000 km. Tested both ways. **Settled on December 25** on Claude's judgement, as M asked (S9): kept. |
| H3 | The landing technology shows the planet's map icon and also needs olivine processing and platinum catalysts | Only the edge of the solar system and helium | Its recipes use magnesium, silicon and the platinum group metals. Olivine processing itself needs the agricultural pack, but it is researched at home long before |
| H4 | The asteroids that both locations add along their routes are now written into the routes themselves | Only calm the orbits | Calming the orbits alone took about 40% of the promethium off the route. With this the counts on the last route are exactly those of the plain game |
| H5 | Both calm orbits (planet and edge of the solar system) get Aquilo's chunks and a fifth of its asteroids | All of Aquilo's, or none | With all of them the edge had as many asteroids as before, though smaller ones. Unarmed ships now last over 12 minutes and lose 9 to 15% of their floor |
| H6 | Pressure 20, gravity 2, magnetic field 5, robots use 5 times the energy, sunlight 1%, permanent night | Other values | Pressure 20 is found nowhere else, so recipes and buildings can be tied to it. Rocket silo, boiler, heating tower and robots still work |
| H7 | Landing ground is solid for 80 tiles. Further out 32 to 37% within 250 tiles is open space, and most of the land can be walked to | A small fragment, or no gaps | Room for a base, but not endless room |
| H8 | Two crust tiles, tinted copies of Aquilo's dust. No cliffs, rocks, decoration, weather, sounds or music of its own | More art | Looks could not be checked here, because the game runs without a screen |
| H9 | Foundation bridges the gaps | Ice platforms, or a new tile | It is the vanilla tile for hard ground |
| H10 | The first patch of each of the five resources lies 50 tiles from the landing place, in a ring, radius 13. Its direction depends on the map seed | Random distance | All are 28 to 43 tiles away on all seeds tested |
| H11 | First patches hold about 1,500 per tile of nickel-iron, 1,000 olivine, 500 platinum ore, 2,000 icy crust. Further patches: twice that, growing by the same amount again every 1,000 tiles, radius 20, about one of each per 300 x 300 tiles, none nearer than 130 | Poorer or richer | A first patch is 660,000 to 980,000 nickel-iron, or 108 to 160 rockets with foundries and electromagnetic plants, 32 to 48 without |
| H12 | Each resource has its own size, richness and frequency in the map settings | None | Like every other ore |
| H13 | Core vents: at least 3, usually 8 to 16, in the first field. Each starts at about 400%, 40 steam a second at 500 °C, or 3.9 MW. They never run down | Slow decline like oil | The core will not cool in a player's time. It also makes steam a steady supply |
| H14 | Vents need a new building, the core tap (pumpjack, 10 tungsten plates, 10 pipes). It needs no heating | An ordinary pumpjack | Otherwise core heat would need no technology. A tap that freezes on a hot vent makes no sense, and this way a cold base can start itself |
| H15 | Core heater: turns steam into heat for heat pipes, 10 MW, up to 500 °C (5 heat pipes, 20 steel, 10 pipes) | Only power from steam | It gives "core heat" its meaning: warmth without fuel. Three vents run one at full power |
| H16 | Nickel-iron: 10 crushed in the foundry, 8 s, give 5 iron plates, 1 nickel, 1 copper plate and a 50% chance of sulfur | A furnace, or more copper | A furnace has one output slot. Copper stays the bottleneck, as "a little copper" says |
| H17 | Nickel-iron and platinum ore are crushed first, 2 to 2 with a 20% chance of stone | Smelt them raw | The same step as every ore, and the only source of stone for concrete here |
| H18 | Platinum ore: 10 crushed in the ore centrifuge, 5 s, give 2 platinum, 1 platinum group metals and, since 0.2.7, a random trace as often as other ore (E91). Until then a 10% chance of residue | 3 platinum | Within the range of the design |
| H19 | Icy crust: 10 in the crusher, 2 s, give 10 ice and 5 carbon | Less carbon | Rocket fuel and plastic both come from carbon here |
| H20 | New recipe, carbon liquefaction: 10 carbon and 100 hydrogen give 40 heavy oil in 5 s | Bring heavy oil in barrels | Without it no plastic, rocket fuel or lubricant could be made here |
| H21 | New recipe, processing unit with platinum contacts: 10 green circuits, 2 red circuits, 2 silicon, 1 platinum, 5 sulfuric acid | Only the improvised one with 40 green circuits | A second use for platinum, and it saves most of the scarce copper. Gold cannot be had here in useful amounts |
| H22 | Magnesium goes into the 0.1 low density structure, which needs half the copper, and into the relict pack | A new building | The recipe exists and fits exactly what is scarce here |
| H23 | Outlets in the crusher for iron plates, copper plates, carbon and ice, 20 at a time | None | Copper is the bottleneck, so 75 iron plates with foundries, 177 without, are left over for every rocket part, and nothing carries them away. As with other outlets they open with the first technology that makes the item, so at home too |
| H24 | Local rocket parts: with foundries and electromagnetic plants 100 parts take 12,200 nickel-iron, 800 olivine, 290 platinum ore and 16,500 icy crust. Without them 40,600, 800, 435 and 20,100. A rocket takes 50 parts | Import | Low density structure, processing units, rocket fuel, the silo, the landing pad and heat pipes can all be made here from local ores alone. Calculated, not played |
| H25 | Must be imported: chromium and cobalt (superalloy); superconductors and supercapacitors (shield); tungsten (core tap, foundry); anything with holmium, lithium or carbon fibre | Traces | Platinum ore gives traces (E91), far too slowly to live on |
| H26 | Superalloy: 10 nickel, 3 chromium, 1 cobalt give 5, foundry, 10 s | Add tungsten or molybdenum | Close to real nickel alloys. One rocket carries 300 chromium or 100 cobalt, or 200 finished superalloy, so shipping the metals is slightly better |
| H27 | Relict pack: 5 superalloy, 5 platinum and 10 magnesium give 5 packs, 30 s, in an assembler or cryogenic plant, only on this planet | A quantum processor in it | Chromium and cobalt inside the superalloy are the import. 100 packs take 40 to 60 chromium and 13 to 20 cobalt. One rocket carries 1,000 packs |
| H28 | The relict pack technology needs superalloy. Its count and packs were set before | No prerequisite | The pack contains it |
| H29 | Debris starts exactly an hour after the first landing of a cargo pod or player, then one rock every 1 to 3 minutes, plus a few seconds for small bases | More rocks for bigger bases | Half of the time it is a surprise, and robots can keep up |
| H30 | Every chunk with buildings is equally likely, then every building in it | Every building equally | Cheap for large bases. A lone outpost is hit as often as one chunk of the main base |
| H31 | A rock misses by up to 3 tiles and does 200 physical damage within 3 tiles | Kill outright | Belts, pipes, heat pipes and poles break; assemblers, foundries and players in armour survive one hit. A player without a shield has 250 health |
| H32 | Rocks also hit the gate and anything else there | Spare it | The shield exists for that |
| H33 | Debris shield: 10 MW all the time, high voltage, reaches 40 tiles to every side, stops everything (100 steel, 20 processing units, 20 superconductors, 10 supercapacitors), 1,000 health. Below half power, frozen, or on the wrong voltage it stops nothing | Power per stopped rock | One visible, steady price. It takes about three vents |
| H34 | The shield is a copy of a beacon without module slots | A new kind of building | The game then draws its range when it is placed. Quality does not widen it |
| H35 | Alert on every rock that gets through, none for a stopped one | Alert for all | A stopped rock needs no action |
| H36 | Setting "Falling debris on the shattered planet", on by default, can be changed during a game | None | Asked for |
| H37 | Core drill: speed 7.5 against 2.5, 19 x 19 tiles against 13 x 13, takes 25% from the ground against 50%, 1.5 MW, high voltage, only on this planet (big mining drill, 20 superalloy, 20 electric engines, 10 processing units) | A mining bonus for the planet, or use everywhere | A building is something to make and place. Limited to this planet so that it does not outclass the drill tiers at home |
| H38 | Superalloy turbine: 3 times the steam and 17.5 MW instead of 5.8, same size, usable everywhere (steam turbine, 20 superalloy, 10 pipes) | Better efficiency | Turbine blades are what such alloys are for. More power from the same steam would be free energy |
| H39 | Technologies: core heat 1,000, superalloy 1,500, deep-core mining 1,500, all 60 s with the nine packs of the landing technology. No agricultural or relict pack | Unlock by digging the first ore | All can be researched before the flight, so one trip is enough |
| H40 | Names: nickel-iron, icy crust, core vent, core tap, core heater, core drill, superalloy turbine, debris shield, crust, broken crust, open space |  | None was given |
| H41 | Looks: tinted vanilla buildings; ore icons drawn by the icon tool; the falling rock is the metallic chunk's icon | New art | As in the rest of the mod |
| H42 | The solar value and temperature of ships there stay as in 0.1: -210 °C at the planet, -180 °C at the edge | A new value | Nothing had to change |
| H43 | No fall damage to ships, no ore left by fallen rocks, no warning time beyond the second a rock is in the air | Any of them | Left out to keep it simple |
| H44 | Not tested: how anything looks or sounds, the window for ship conditions, play with several people, a full supply line played through |  | No screen or player is available here |
| H45 | Debris is aimed at the buildings of every force except enemies and neutral. It never aims at people, robots, ghosts or cargo pods, but hurts them if they stand within 3 tiles | Aim at players too | No strong reason; it came out this way while building |
| H46 | While the debris setting is off the clock waits. A rock can fall within ten seconds of turning it on again | A new quiet hour | No strong reason; it came out this way while building |
| H47 | A stopped rock is seen bursting in the air beside the building | Nothing visible | No strong reason; it came out this way while building |
| H48 | The landing and take-off scenes are Aquilo's. The planet keeps its map picture and has 1% sun as shown in its data | Own scenes | Every planet needs one |
| H49 | Drill and turbine have 600 health, core and electric heater 500, core tap 200; the core drill has 4 module slots and 40 pollution; the core tap is a tinted pumpjack on low voltage with 90 kW, the core heater a tinted heating tower | | Vanilla values, health raised a little |
| H50 | Core heat needs the heating tower and nuclear power technologies, superalloy needs recycling, deep-core mining needs the big mining drill, core heat and superalloy | Only the landing | Their parts come from there |
| H51 | The quiet hour starts when someone really lands, not when a player looks at the planet from orbit | Looking counts, as in the first build | Found by the last review |
| H52 | Falling debris can also aim at anything else of a player's force that can be damaged: parked cars, trains, belts, pipes, walls | Only machines | One rule for everything. Follows from H45, where only the exceptions are listed |
| H53 | The alert for a hit goes only to the force that owns the building, not to others on the planet | Everyone there | Others cannot act on it |
| H54 | If thirty random places on the planet hold no building, the game tries again a second later | Skip that rock | Keeps the rhythm for small bases |
| H55 | Olivine dug on the planet goes through the recipes 0.1 has for olivine from asteroids. It has no new ones | Recipes of its own | Same item |

## G. The gate and the dimensions

Since 0.2.1 everything here about openings, crossings, cargo, lining, igniter, niobium feeders and dimensions waits for 0.3, and since 0.2.4 everything about feeders and charging too (part K).

| No. | Picked | Alternatives | Why |
| --- | --- | --- | --- |
| G1 | The bank is part of the gate building. "Capacitor bank" is a technology before the gate (3,000 x 60 s, every pack but agricultural, military and promethium) that opens an item, the bank capacitor, and the feeder | A bank building of its own; no such step | The design lists it as a step. One building is easier to place on small ground |
| G2 | The bank has no size limit. What it holds is set by feed against leak | A fixed size | The leak already limits it |
| G3 | "A tenth a minute" is a steady leak of 10% of the present charge per minute, so a bank left alone keeps 90.5% after a minute, and 1.2 TJ needs exactly 2 GW to hold | Exactly 90% after a minute | It gives the times and gigawatts of the accepted power design |
| G4 | The bank is updated twice a second | Every tick | Cheap on script time, not visible |
| G5 | One gate per force. A second one is taken down again and dropped as an item | A list of gates | The brief says one |
| G6 | A gate that is mined or destroyed loses its charge. Openings, lining, broken state and dimensions stay with the force, and a new gate takes over | Lose the lining or the dimensions | Debris can hit a gate, and dimensions should not be lost with it |
| G7 | A broken gate still charges | It does not | Otherwise repair would start at zero after every accident |
| G8 | Gate looks: the vanilla fusion reactor at twice its size, violet, 12 x 12 tiles, 10,000 health. Return gate the same in pale blue | Rocket silo, biolab | Largest vanilla machine that is one plain picture |
| G9 | Feeders look like a tinted lightning collector on 3 x 3 tiles, the cargo port like a roboport base on 4 x 4 | Accumulators, chests | Easy to tell apart |
| G10 | Gate and feeders stand only at pressure 20 and gravity 2, which is the shattered planet | By planet name | The engine has no condition by name |
| G11 | Gate, feeders and ports need no heat on the shattered planet | Freeze like other machines | They are containers and power devices, which do not freeze. **Settled on December 25** on Claude's judgement, as M asked (S9): kept |
| G12 | Bank capacitor: 5 supercapacitors, 10 superconductors, 2 platinum, 2 superalloy, 20 s |  | None was given |
| G13 | Gate: 100 bank capacitors, 1,000 superconductors, 1,000 titanium, 300 platinum, 300 superalloy, 120 s. It weighs a full rocket (1 t) | Cheaper or dearer | A goal to work for, all of it from home places. **Settled on December 25** on Claude's judgement, as M asked (S9): kept |
| G14 | Superconducting feeder: 10 bank capacitors, 100 superconductors, 100 titanium, 20 superalloy, 30 s |  | None was given |
| G15 | Niobium feeder: one superconducting feeder, 200 niobium, 100 superconductors | From scratch | Old feeders are not wasted |
| G16 | Cargo port: 5 bank capacitors, 100 titanium, 50 superconductors, 50 processing units |  | None was given |
| G17 | Lining: 1,000 zirconium, 200 titanium, once per force and for good. Igniter: 100 plutonium, 50 explosives, 5 bank capacitors. Neither gives its parts back in a recycler | Smaller amounts | About what a first trip brings home. **Open to M** |
| G18 | Repair: 100 platinum, 200 superconductors, 200 titanium | Free repair, or gate parts | "With parts (platinum etc.)". The catalogue gives platinum the gate repair |
| G19 | Lining, igniter and repair parts are put into the gate's own 20 slots, by hand or inserter, and then used with a button | Taken from the player's pockets | Works for robots, inserters and several players alike |
| G20 | Technologies after the gate, every pack but agricultural, military and promethium, 60 s each: cargo 2,000 (after the gate), lining 1,000 (after zirconium refining), igniter 1,000 (after plutonium refining), niobium feeder 1,000 (after niobium lines, which follow niobium refining) | One technology for all; niobium feeder straight after refining | Each follows its metal. A niobium feeder is of no use without its line |
| G21 | The capacitor bank also needs the superalloy technology |  | It is an ingredient |
| G22 | Feeder range is measured from centre to centre, 60 tiles | From the edges | Simple to explain |
| G23 | Two feeders on one line overload it. Nothing forbids that | Refuse a second feeder | The normal overload rules teach it |
| G24 | A feeder of better quality still draws only 4.5 or 18 GW | More with quality | It would burn the line. The engine speeds up its draw, so its buffer is made smaller instead |
| G25 | Prices are by the number of dimensions a force has open now | By element | As in the design |
| G26 | Swaying adds 10% or 20% of the plain price for each element. The igniter then takes 15% off the sum | Multiply each | Easy to add up in the head |
| G27 | A crossing costs a tenth of the plain price (0.12, 0.48, 1.92, 7.68 TJ), whatever was swayed or saved at the opening | A tenth of what was paid | One opening choice should not tax or discount every later trip. **Open to M** |
| G28 | The next unopened element is preselected: niobium, zirconium, thorium, plutonium. Advice to open niobium first is shown when another one is chosen | Nothing preselected | Follows R8 |
| G29 | All modifiers start with the same weight 1. A swayed one has 2 or 3, and two elements for the same modifier multiply (2 x 3 = 6) | Add them | Matches "double" and "triple" |
| G30 | Good ones are drawn first, then two bad ones evenly from those not opposed | Bad first | The good ones are what the player pays for |
| G31 | The roll is made at the opening and is not shown before. Reloading a save can change it | Fix it in advance | M asked for odds, not certainty. **Open to M** |
| G32 | Richer surface ore +100%, poorer -50%. This is richness, on all Nauvis minerals and oil, and not on the tuned ore | 50% or 200% | Clearly felt |
| G33 | More of the tuned element: twice the patch, 10 instead of 5 million |  |  |
| G34 | Stronger sunlight +100%, weaker -50% |  |  |
| G35 | Longer days: 24% more solar energy a day. Longer nights: 57% less. The day keeps its length of seven minutes | Longer cycles | Measured, see the notes |
| G36 | Fewer enemies: half the nest frequency, 0.6 of the size, about an eighth of the nests in the test. More enemies: double frequency, 1.5 of the size, about six times the nests | Milder settings | The map generator reacts strongly to these. The game text says only "fewer" and "more". **Open to M** |
| G37 | Enemies are 50% evolved in every dimension, and 95% with "stronger enemies" | Zero, or the same as on Nauvis | Zero would be harmless, and Nauvis may already be at the top, so the modifier would do nothing. **Open to M** |
| G38 | Faster machines +25%, slower -20% |  | One undoes the other exactly, although they never meet |
| G39 | Less power -30%, more power +40%. More pollution +100% |  |  |
| G40 | Productivity +15% works on every recipe, also on buildings, because the engine offers no other way. Recycling, barrels, cooling of fluoroketone and recipes that return an ingredient are exempt | Exempt everything that takes no productivity modules | That would take away the bonus vanilla foundries and electromagnetic plants have on such recipes at home |
| G41 | "Fewer enemies" may come with "stronger enemies" | Treat as opposed | Numbers and strength are two different things |
| G42 | If Nauvis has no enemies, the three modifiers about them are not drawn | Draw them anyway | They would be blanks |
| G43 | Which element sways what. Double, +10%: astatine strong sun, francium long days, fermium rich ore, mendelevium and seaborgium tuned ore, nobelium fewer enemies, lawrencium speed, rutherfordium less power, dubnium productivity, bohrium rich ore. Triple, +20%, from hassium (108) up: hassium and moscovium rich ore, meitnerium strong sun, darmstadtium long days, roentgenium fewer enemies, copernicium and livermorium less power, nihonium and tennessine speed, flerovium tuned ore, oganesson productivity | Any other order | Every good modifier has at least one of each strength. The best one, tripled productivity, needs the last element. **Open to M** |
| G44 | Swaying does not use an element up | Use up a discovery | They are discoveries, not items |
| G45 | The arrival is at the middle of the map. The return gate stands there, travellers appear nine tiles south of it, ground is solid for 60 tiles, and enemies are removed in that circle |  |  |
| G46 | The tuned ore is one patch, 32 tiles wide, 40 tiles east of the return gate, 5 million ore, thickest in the middle. There are no further patches | Several patches further out | 5 million is about 23 hours at 60 a second. **Open to M** |
| G47 | A dimension takes Nauvis's own map settings (sliders, starting area), but a random seed, endless size and normal terrain, even if Nauvis is a ribbon or an island map | Copy everything | An island map could leave no ore |
| G48 | A dimension forms in the background after an opening, before anyone can enter. In the test, four at once were ready within 22 seconds | Freeze the game for a moment | The brief asks for several ticks |
| G49 | Forces that share a map each open their own dimensions, hidden from the others | Shared ones | One gate per force |
| G50 | A new surface property "Open sky" is 0 in dimensions. Rocket silos and landing pads, those of other mods too, relay stations and beam buildings need 1 | A list in a script | The game itself then says why |
| G51 | You cross with a button in the gate's window while standing within 30 tiles, not by walking into it | Walk through | Every crossing costs a lot, and nobody should cross by accident. **Open to M** |
| G52 | Cars, tanks and spidertrons cross with everyone and everything in them for the price of one crossing. Trains do not | Charge by weight | Simple. But 0.12 TJ pays for only 6 t at the port, and a full trunk of steel is more than that, so hauling by hand can be cheaper than the port. **Open to M** |
| G53 | Coming home always lands at the gate, or at its last place if it is gone |  | "Always works" |
| G54 | A short return empties the bank even when the gate holds. When already broken, a return can do no further harm |  |  |
| G55 | The breaking chance is shown as if you left this moment |  |  |
| G56 | Cargo port: 48 slots, within 20 tiles of the gate or return gate, 100 kg a second, any number of ports. At home you choose the dimension, at a return gate it is fixed. Each port either sends or receives | One port that does both | One belt in, one belt out. 100 kg a second takes 2 GW. **Open to M** |
| G57 | Items heavier than 100 kg go through too, and the port then waits until it has caught up | Refuse them | A rocket silo (10 t) can be shipped |
| G58 | Cargo leaves the bank what a return costs: the dearest among this dimension and those where players of the force are at that moment (online or not) | Only this dimension; every open dimension | Protects whoever is away without blocking cargo for good |
| G59 | A port away from a gate is an ordinary chest. It cannot stand on platforms, like vanilla chests | Forbid building it | Simple |
| G60 | Whoever dies in a dimension comes back beside its return gate, with their body where it fell |  | As designed |
| G61 | The window is a panel beside the normal chest window of gate, return gate and port | A window of its own | Parts and buttons are in view together |
| G62 | Clicks are open to every player of the force, and each player has their own panel | Lock for the owner | Usual in the game |
| G63 | The panel's look, the pictures and the crossing of a real player are untested |  | No screen or player is possible here |
| G64 | Not built: a sound or animation at openings, closing a dimension, a pause switch for feeders (use a power switch) |  | Not asked for |
| G65 | The return gate cannot be damaged, mined or copied into a blueprint. It has 10 storage slots with no use of their own | Destructible | The way home must always work |
| G66 | Before anyone can enter, seven by seven chunks are made. Water within 60 tiles becomes dirt, ore, trees, rocks and cliffs within 12 tiles of the return gate and under the tuned patch are removed, and 96 tiles around are shown on the map | Leave the land as it is | Room to land and build |
| G67 | Names: niobium, zirconium, thorium and plutonium dimension; gate, return gate, gate feeder, cargo port, bank capacitor, plutonium igniter, zirconium lining | Own names for each universe | None was given |
| G68 | The igniter has to be switched on in the window and one is used for an opening. Element, swaying elements and igniter are chosen for the whole force and cleared after an opening. If the igniter is not in the gate, the full price counts | Use it automatically | No strong reason; it came out this way while building |
| G69 | The gate window lists the exact odds of all sixteen modifiers, the time until the bank is full at this feed, the charge where it settles, and the fewest feeders needed | Odds only | Partly in the design |
| G70 | A new cargo port sends, and serves the first dimension opened. Every sending port works with every receiving port of the same dimension, in the order they were built, filling started stacks first. Quality and spoil time stay | Pairs chosen by hand | No strong reason; it came out this way while building |
| G71 | If another mod or a command deletes a dimension, its element can be opened again and the price goes down a step. If two forces merge, the gate, bank, lining and dimensions of the first are kept and those of the other added | | No strong reason; it came out this way while building |
| G72 | Gate and cargo ports cannot be wired to circuits. Gate takes 5 seconds to mine | Wires | No strong reason; it came out this way while building |
| G73 | The tuned ores (columbite, zircon, thorite, plutonium ore) are tinted iron ore, are mined as fast as iron ore and grow on no planet | Own art and hardness | No strong reason; it came out this way while building |
| G74 | See G58. What the bank keeps for returns counts every player of the force who is in a dimension, also when offline | Only those online | Nobody should come back to a gate that breaks |
| G75 | Igniter, lining and repair parts of any quality do, and better ones give nothing extra | Normal quality only | A better part should not be refused |
| G76 | If two forces merge that both opened the same element, one dimension is kept and the other can only be left | Delete it | Nobody gets stranded |
| G77 | Everyone on foot pays for a crossing of their own; only a vehicle takes several people for one price. What a person carries is free | One price for all who leave together | The gate moves one traveller at a time. Belongs to G52 |
| G78 | Leaving through the gate needs only the price of that one crossing in the bank. Nothing is kept back for the return, neither the traveller's own nor that of others who are away (cargo ports do keep it, G58) | Keep a return in reserve | The window shows the breaking chance (G55), so it is the player's risk. **Open to M** |
| G79 | No waiting time between openings and none between crossings: only the bank limits them | A pause | Price and charging time are the brake |
| G80 | When a dimension is ready, the whole force gets a message with its three good and two bad modifiers | Only in the gate window | Everyone is affected |
| G81 | Crossing from remote view ends the remote view | Stay in it | The player should see where they arrive |
| G82 | Modifiers for speed, power, pollution and productivity act on every machine of everyone on that surface, whoever built it | Only the owner's | The engine sets them for a surface |
| G83 | The enemy level of G37 is only the start. It can still rise through time, pollution and destroyed nests, as on any planet | Fixed | The game's own rule |

## A. The element table and the accelerator

Since 0.2.5 everything here about the accelerator and the 21 discoveries waits for 0.3 (part K).

| No. | Picked | Alternatives | Why |
| --- | --- | --- | --- |
| A1 | The accelerator is a tinted electromagnetic plant (4 x 4 tiles, pale green), 900 MW, ultra-high voltage | A large new building; 100 MW | The design asks for ultra-high voltage. 900 MW fills one such line, so it is a project of its own |
| A2 | It takes no modules, beacons or dimension bonuses, uses no power when idle and makes no pollution. Quality still makes it faster, as with every crafting machine | Allow modules | One power figure to plan for |
| A3 | It costs 200 superconductors, 50 supercapacitors, 100 processing units, 100 titanium, 200 lead, 500 concrete, 60 s | Anything | Lead and concrete shield it, titanium is tier 2 of large equipment |
| A4 | Technology "Particle accelerator": 2,000 x 60 s, red, green, blue, space, production, utility, metallurgic, electromagnetic and agricultural, no military, cryogenic, promethium or relict. After ultra-high voltage, isotopes, production and utility science | After the relict pack; one technology for each element | The discoveries sway the gate, so they must be possible before it. The targets need Gleba's and Aquilo's elements |
| A5 | Each of the 21 discoveries is a recipe with a target and a beam, close to the reaction that first made the element: bismuth and helium for astatine, californium and calcium for oganesson | One general recipe with a chosen element | Real chemistry, and each one asks for something else |
| A6 | Amounts: targets 5 to 10 of common heavy elements, 20 gold, 50 lead, 1 to 5 of the rare actinides (10 plutonium, americium or curium for the heaviest). Beams 200 of a gas, 5 boron or 20 of another solid | Larger amounts | A discovery should cost time and power, not weeks of californium |
| A7 | Times 120 s (astatine, francium) to 600 s (tennessine, oganesson), rising with the atomic number. One run is 108 to 540 GJ | Equal times; hours | Heavier elements take longer. All 21 take under two hours on one accelerator |
| A8 | Iron and lead for hassium and meitnerium are ordinary iron and lead plates | Special isotopes | No isotope work for a one-time run |
| A9 | A discovery always works the first time | A chance | Waiting ten minutes for nothing is no fun |
| A10 | The run gives no item. A hidden technology `ds-discovered-<element>` keeps the fact, and the gate reads it | A hidden proof item that triggers the technology, which was the first idea | Nothing stays in the machine and has to be taken out |
| A11 | After a discovery its recipe closes for the force, and everyone gets a message with the place on the map | Leave it open | Nobody pays for the same thing twice |
| A12 | The finished run is noticed within a second | At once | The game reports no event for a finished craft |
| A13 | Icons of the discoveries: an atom with the symbol | The element's own item icon | These elements have no item |
| A14 | The table opens with a button in the shortcut bar and with Ctrl + Shift + T | A button of its own at the top left | The bar is where players look, and M can move or hide it |
| A15 | The window has 9 rows and 18 columns with a tile for all 118 elements. Lanthanides and actinides stand in the last two rows with no gap row | A gap row, a picture | Usual layout |
| A16 | Tiles show the symbol only. Green means made, grey not made. Families are named in the tooltip and have no colour | A colour for each family | Made or not is the first thing to see. **Settled on December 25** on Claude's judgement, as M asked (S9): kept |
| A17 | The tooltip shows number, symbol, name, family, source, what it does at home, its job, whether it is a full chain, byproduct or name only, and its state | Only source, home and job | All of it is in the element list already |
| A18 | A click opens the element in the Factoriopedia. The 21 elements known in name only have no page | A page of its own | The game already shows recipes and uses there |
| A19 | A tile lights up from the production statistics of all surfaces, at the latest ten seconds after the element is made | At the moment of making | A cheap check that also counts what was made before the update |
| A20 | Other forms count too: molten iron and copper, lithium plates, tungsten carbide, holmium solution, isotopes of uranium, plutonium and promethium. Radon counts once radium was made | Only the element's own item | Radium turns into radon by itself, and the game does not count that |
| A21 | What counts is what a force made, not what it holds or was given | Holding it | Statistics are per force and last |
| A22 | There is no reward for a full table | An achievement | Not asked for. **Settled on December 25** on Claude's judgement, as M asked (S9), and kept without a reward until all 118 can be made in 0.3 |
| A23 | Not tested: the look of the window, clicks and the key on a real screen |  | No screen here. The window was built on a stand-in player |
| A24 | The 21 reactions: At bismuth + helium, Fr gold + oxygen, Fm curium + hydrogen, Md einsteinium + helium, No curium + carbon, Lr californium + boron, Rf plutonium + neon, Db americium + neon, Sg californium + oxygen, Bh bismuth + chromium, Hs lead + iron, Mt bismuth + iron, Ds lead + nickel, Rg bismuth + nickel, Cn lead + zinc, Nh bismuth + zinc, Fl plutonium + calcium, Mc americium + calcium, Lv curium + calcium, Ts berkelium + calcium, Og californium + calcium | Other pairs | Close to the first real reaction. All of them are listed here |
| A25 | A click on an element known in name only does nothing | A page for it | It has no item to show |
| A26 | Below the table a line counts "x of 118 elements made". An open window is drawn again every ten seconds. Forces without players are not checked | | No strong reason; it came out this way while building |
| A27 | Uranium counts as uranium-238, promethium as the asteroid chunk | Uranium ore | One prototype stands for each element |
| A28 | When two forces merge, the elements both have made are added together | Keep one list | No strong reason; it came out this way while building |
| A29 | The same button or key closes the table again | Only the close button | Usual in the game |

## J. Joining the parts

| No. | Picked | Alternatives | Why |
| --- | --- | --- | --- |
| J1 | Zirconium refining also needs olivine processing | Magnesium from somewhere else | Its recipe uses magnesium, and the technology did not lead to it. An agent found this |
| J2 | Relay stations of better quality still take up only 200 MW | Let quality raise it | Quality multiplies the draw of this kind of building in the engine. The gate's agent found that, and beams were already safe |
| J3 | The long copper test takes anode slime away from its line, and until 0.2.6 residue | Leave it failing | The line stopped because of the byproducts that 0.2 adds. That is meant: byproducts need an outlet or a dump |
| J4 | `tools/numbers.py` became `tools/list_numbers.py` | Move it | The old name hid a part of Python that the icon tool needs |
| J5 | The mod's folder has one file per part under `shared`, `prototypes`, `scripts` and `locale` | One large file each | Six people can work at once, and each part can be read alone |
| J6 | Can be replaced in place: jaw crusher by bronze crusher (also in the upgrade planner), medium pole by galvanised pole, accumulator by sodium accumulator, underground pipe by galvanised pipe, relay by rubidium relay and beam transmitter by caesium transmitter (both also in the planner), and the three cell generators by each other. The niobium transmitter and niobium feeder cannot replace the lower ones in place | Rebuild by hand | See also V14, B36 and W14 |
| J7 | The ordinary sampling kit no longer recycles into wood and iron. The recycler gives the kit itself back one time in four | Leave as in 0.1.1 | Its recipe always said so, but the code overrode it in 0.1 |
| J8 | Two more ore sets on Nauvis (cassiterite and brine) raise the game's count of regular ore sets from 9 to 11. So the same map seed puts the old ores in other places than 0.1.1, and in an old save this holds for land not yet explored, so a patch cut by the border can end there | A separate placement for the new ores | Follows from the vanilla ore generator. No strong reason; it came out this way while building |
| J9 | On map presets such as Rail World, cassiterite and brine take the preset's copper settings | Default settings | As galena and bauxite in 0.1 |
| J10 | The 0.1 elements (aluminium, lead, silver, gold, gallium, magnesium, silicon), the platinum group metals, promethium-147 and all old dump recipes moved from "Intermediate products" to the new Elements tab | Leave them where players know them | One place for all elements |
| J11 | The medium pole and the galvanised pole are in the game's own group of poles, so each can be placed over a small pole | A group of their own, as in the first build, where a medium pole no longer fitted over a small one | Found by the last review |
| J12 | Other heavy items, also by the game's own sum: thulium sampling kit 1 t (as the ordinary kit), irradiation chamber 938 kg, niobium gate feeder 746, feeder 392, cargo port 379, igniter 363, one einsteinium 357, niobium transformer 337, lithium generator 250, relay station 217, ultra-high transformer 212 | Set weights | No strong reason; it came out this way while building |
| J13 | "Not recycled" means the recycler gives the item itself back one time in four and destroys it otherwise. This holds for mud, tracer, thulium kit, lining and igniter | Refuse them | The recycler does this with everything that has no recipe to go back to |
| J14 | Every other new building and item follows the game's usual quality rules. At the best quality a lead generator gives 5 MW, a radioisotope generator 2.5 MW and a superalloy turbine 43.7 MW. Drilling mud also gets stronger. Relay stations, transmitters, feeders and receivers keep their numbers at every quality | Block it for all; allow it for all | What moves between grids is planned in fixed amounts. The rest is the game's rule |
| J15 | Beam transmitters of all kinds, the beam receiver and the zirconium lining weigh 1 t, a full rocket each | The sum of their parts: 1.3 to 5.3 t, which no rocket lifts | A new planet needs a receiver first, and the lining has to reach the shattered planet |
| J16 | Advanced circuits, electric engine units, processing units and low density structures now recycle into a quarter of the cheapest recipe, not of the ordinary one. A processing unit gives 2.5 green circuits instead of 5 and no gold, a low density structure 2.5 copper instead of 5 and no aluminium, an advanced circuit 0.25 plastic, 0.5 green circuits and 0.75 cable, an electric engine unit a sixth of an engine and a third of a circuit | Forbid productivity on the cheaper recipes | With +300% productivity, recycling gave back more than went in. **Settled on December 25** on Claude's judgement, as M asked (S9): kept, although it makes recycling for quality poorer than in the plain game |
| J17 | The two recipes that make double, supercapacitors with tantalum and quantum processors with europium, take no productivity modules | Halve their recycling | Same reason. The electromagnetic plant's own +50% still works |
| J18 | Catalyst recipes take productivity modules, but the catalyst itself never multiplies | No modules at all | The catalyst cannot be bred either way |
| J19 | In an old save, recipes that 0.2 adds to a technology already researched are open at once | Research again | Otherwise they could never be reached |
| J20 | A machine stopped for several reasons at once (voltage, cold, heat) shows only the latest one | List all | One status line and one icon per machine |
| J21 | The patches of hematite, bauxite, brine, galena and cassiterite look for their kind of ground first, and lie elsewhere only where a stretch of 1,024 tiles has none. On the test map 82% to 100% of the ore is on its ground | Cut away what lies on other ground, as before; drop the ground beyond 450 tiles, as the playthrough thread tried | Cutting left some maps without an ore: on 16 maps, galena was missing within 700 tiles on 2, cassiterite on 4 and brine on 2. Now none is missing, and the farthest first patch is 555 tiles away. The texts about dry and high ground stay true |
| J22 | Fewer ore per area to make up for the patches that are no longer cut: hematite 4 to 3.2, galena 3 to 1.8, bauxite 5 to 4.2, cassiterite 3 to 1.5, brine 8.2 to 6.5 with 2.5 instead of 1.8 fields per square km | Leave the numbers, which would double galena and more than triple cassiterite | Within 700 tiles there is now about as much hematite (+2%) and bauxite (0%) as before, 22% more galena, 28% more brine and 74% more cassiterite, which was the scarcest |
| J23 | Land already explored in an old save keeps its ore. New land follows the new rule, so a patch at the border can end there | Only in new games | Same as J8 |
| J24 | Concrete needs ore washing, prospecting needs the electric mining drill, and isotopes need processing units. Prices stay | Other recipes for them | Each opened a recipe whose parts could not be made yet. For concrete it was a real gap, found by the automated playthrough |
| J25 | Piercing rounds from brass still open with military 2, before zinc is known | Move the recipe to tin and zinc | It would then open without military 2, or tin and zinc would need it. The base game does the same with the car and its engine |
| J26 | The long way to the rocket silo is left as it is: 3:34 to 4:06 in the automated playthrough, against 2:25 to 2:28 in plain Space Age | Cheaper technologies | This is the design of the mod, and M's to judge after the playthroughs |

## T. Technical limits

| No. | Limit | What was done |
| --- | --- | --- |
| T1 | Scripts cost time on large bases | Work is spread over ticks, as in 0.1. No large base was measured |
| T2 | No test with a real player, screen or multiplayer client is possible here | Windows and crossings are tested through scripts only |
