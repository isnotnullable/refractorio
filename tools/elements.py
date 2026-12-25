"""The periodic table as the mod uses it. gen_elements.py turns this into Lua, locale and icons.

Columns: number, symbol, name, level (full, by, name), home, prototype, source, job
prototype: item or fluid name; "=" means the default ds-<name>; "~" before a name means a fluid; "" means nothing to hold.
"""
T = """
1|H|Hydrogen|full|core planets, asteroids|~=|Water split in the electrolyser|Iron made without coal, and ammonia
2|He|Helium|full|Aquilo|~=|Air on Aquilo|Superconducting lines, tier 3 cold storage, reactor and radar
3|Li|Lithium|full|Aquilo|lithium|Lithium brine on Aquilo|Fluoroketone, quantum processors, tier 3 power cells
4|Be|Beryllium|by|Nauvis|=|Granite concentrate|Tier 3 radiator
5|B|Boron|by|Nauvis|=|Bittern|Boron carbide wall
6|C|Carbon|full|core planets, asteroids, shattered planet|carbon|Coal, carbonic asteroids and icy crust|As in the base game
7|N|Nitrogen|full|Gleba, Aquilo|~=|Air on Gleba|Ultra-high voltage lines, tier 2 cold storage, fertiliser
8|O|Oxygen|full|core planets, asteroids|~=|Air, or water split in the electrolyser|Faster steel, thruster oxidiser
9|F|Fluorine|full|Aquilo|~fluorine|Fluorine vents on Aquilo|Fluoroketone, faster uranium enrichment, tier 3 laser turret
10|Ne|Neon|by|air|~=|Rare gas|More processing units per batch
11|Na|Sodium|full|Nauvis|=|Salt from brine|Aluminium with less waste, sodium accumulator
12|Mg|Magnesium|full|asteroids, shattered planet|=|Olivine|Light structures, relict science, refining titanium and zirconium, tier 3 radiator
13|Al|Aluminium|full|Nauvis|ds-aluminium-plate|Bauxite|High voltage lines, airframes, radiators
14|Si|Silicon|full|Nauvis|=|Quartz in ordinary stone, and olivine|Tier 2 solar panel, advanced chips
15|P|Phosphorus|full|Gleba|=|Spoilage on Gleba|Fertiliser, tier 2 solar panel, flamethrower ammunition
16|S|Sulfur|full|core planets, asteroids, shattered planet|sulfur|Oil, copper ore and carbonic asteroids|Sulfuric acid and explosives, as in the base game
17|Cl|Chlorine|full|Nauvis|~=|Salt from brine|Cheaper plastic, refining titanium, zirconium and silicon
18|Ar|Argon|by|air|~=|Air|Tier 2 thruster with less titanium
19|K|Potassium|by|Nauvis|=|Bittern|Explosives made without coal
20|Ca|Calcium|full|Vulcanus|=|Calcite|Cleans iron slag, stronger concrete, reduces titanium
21|Sc|Scandium|by|Vulcanus|=|Comes with titanium|Tier 3 robots
22|Ti|Titanium|full|Vulcanus|=|Heavy mineral sand|High-power lines, beams, the gate, tier 2 thruster and radiator
23|V|Vanadium|by|Nauvis|=|Iron slag|Tier 3 mining drill
24|Cr|Chromium|full|Vulcanus|=|Chromite|Extra-high voltage lines, superalloy, tier 2 chemical plant
25|Mn|Manganese|by|Nauvis|=|Iron slag|More steel from the same iron
26|Fe|Iron|full|core planets, asteroids, shattered planet|iron-plate|Magnetite, hematite and nickel-iron|Everything, as in the base game
27|Co|Cobalt|full|Fulgora|=|Scrap|Superalloy, tier 3 power cell, mining drill and thruster, tier 2 radar
28|Ni|Nickel|full|asteroids, shattered planet|=|Metallic asteroids and nickel-iron|Tier 2 chemical plant and power cell, tier 3 thruster, superalloy
29|Cu|Copper|full|core planets, asteroids, shattered planet|copper-plate|Chalcopyrite and nickel-iron|Everything, as in the base game
30|Zn|Zinc|full|Nauvis|=|Galena|Galvanised poles and pipes, brass ammunition
31|Ga|Gallium|by|Nauvis, asteroids|=|Bauxite and leached stone|Tier 3 solar panel
32|Ge|Germanium|by|Nauvis|=|Flue dust|Gun turret with an infrared sight
33|As|Arsenic|by|Nauvis|=|Anode slime|Tier 3 solar panel
34|Se|Selenium|by|Nauvis|=|Anode slime|More nutrients from the same bioflux
35|Br|Bromine|by|Nauvis|=|Bittern|Stronger poison capsules
36|Kr|Krypton|by|air|~=|Rare gas|Insulated heat pipe
37|Rb|Rubidium|by|Nauvis|=|Granite concentrate|Platform relay that loses less
38|Sr|Strontium|by|Nauvis|=|Bittern|More zinc from the same galena
39|Y|Yttrium|by|Fulgora|=|Heavy rare earths|Tier 2 laser turret
40|Zr|Zirconium|full|dimension (version 0.3)|=|Zircon, a rare trace in centrifuged ore|From version 0.3 on: tier 4 reactor, lining for the gate bank
41|Nb|Niobium|full|dimension (version 0.3)|=|Columbite, a rare trace in centrifuged ore|From version 0.3 on: niobium lines and transmitters, tier 4 thruster
42|Mo|Molybdenum|by|Nauvis|=|Anode slime|More lubricant from the same heavy oil
43|Tc|Technetium|by|spent fuel|=|Fission products|Heat exchanger that carries more heat
44|Ru|Ruthenium|by|asteroids, shattered planet|=|Platinum group metals|Catalyst that makes ammonia, lasts about 100 runs
45|Rh|Rhodium|by|asteroids, shattered planet|=|Platinum group metals|Tier 3 chemical plant
46|Pd|Palladium|by|asteroids, shattered planet|=|Platinum group metals|Catalyst that gets more from cracking oil, lasts about 100 runs
47|Ag|Silver|full|Nauvis|=|Galena|Substations, transformers, relay stations and basic modules
48|Cd|Cadmium|by|Nauvis|=|Flue dust|Tier 2 power cell without lanthanum
49|In|Indium|by|Nauvis|=|Flue dust|Superconducting lines with less helium
50|Sn|Tin|full|Nauvis|ds-tin-plate|Cassiterite|Cheaper advanced circuits, bronze bearings
51|Sb|Antimony|by|Nauvis|=|Flue dust|Tier 1 power cell with less lead
52|Te|Tellurium|by|Nauvis|=|Anode slime|Generator that runs on radioactive heat
53|I|Iodine|by|Nauvis|=|Bittern|Medical kit
54|Xe|Xenon|by|air|~=|Rare gas|Ion thruster
55|Cs|Caesium|by|Nauvis|=|Granite concentrate|Power beam that loses less
56|Ba|Barium|by|Nauvis|=|Flue dust|Drilling mud that speeds up the deep drill
57|La|Lanthanum|by|Fulgora|=|Light rare earths|Tier 2 power cell
58|Ce|Cerium|by|Fulgora|=|Light rare earths|Cheaper quality modules
59|Pr|Praseodymium|by|Fulgora|=|Light rare earths|Tier 2 robots with less neodymium
60|Nd|Neodymium|full|Fulgora|=|Light rare earths from scrap|Tier 2 robots, more electric engines
61|Pm|Promethium|full|the way to the shattered planet|promethium-asteroid-chunk|Asteroids on the way to the shattered planet, a trickle in spent fuel|Final science
62|Sm|Samarium|by|Fulgora|=|Light rare earths|Tier 2 prospector radar
63|Eu|Europium|by|Fulgora|=|Light rare earths|More quantum processors per batch
64|Gd|Gadolinium|by|Fulgora|=|Heavy rare earths|Tier 2 cold storage
65|Tb|Terbium|by|Fulgora|=|Heavy rare earths|Faster stack inserter
66|Dy|Dysprosium|by|Fulgora|=|Heavy rare earths|Tier 3 robots
67|Ho|Holmium|full|Fulgora|holmium-plate|Xenotime from scrap|Superconductors, ultra-high voltage lines, tier 2 laser turret
68|Er|Erbium|by|Fulgora|=|Heavy rare earths|Tier 3 laser turret
69|Tm|Thulium|by|Fulgora|=|Heavy rare earths|Sampling kit that reads a wider area
70|Yb|Ytterbium|by|Fulgora|=|Heavy rare earths|Tier 3 laser turret
71|Lu|Lutetium|by|Fulgora|=|Heavy rare earths|Faster lab
72|Hf|Hafnium|by|dimension (version 0.3)|=|Comes with zirconium|From version 0.3 on: tier 4 thruster
73|Ta|Tantalum|by|dimension (version 0.3)|=|Comes with niobium|From version 0.3 on: more supercapacitors per batch
74|W|Tungsten|full|Vulcanus|tungsten-plate|Scheelite|As in the base game, and tier 2 mining drill
75|Re|Rhenium|by|Nauvis|=|Anode slime, very little|Tier 3 thruster
76|Os|Osmium|by|asteroids, shattered planet|=|Platinum group metals|Osmium armour-piercing rounds
77|Ir|Iridium|by|asteroids, shattered planet|=|Platinum group metals|Crucible that gives more silicon per batch, lasts about 100 runs
78|Pt|Platinum|full|asteroids, shattered planet|=|Platinum group metals and platinum ore|Tier 3 chemical plant, processing units, relict science, the gate and its repair
79|Au|Gold|full|Nauvis|=|Copper ore and anode slime|Processing units and above
80|Hg|Mercury|by|Nauvis|=|Flue dust|Extra gold from anode slime, with more pollution
81|Tl|Thallium|by|Nauvis|=|Flue dust|Tier 3 prospector radar
82|Pb|Lead|full|Nauvis|ds-lead-plate|Galena|Batteries, advanced circuits, reactor shielding, tier 1 power cell
83|Bi|Bismuth|by|Nauvis|=|Flue dust|Irradiated to make polonium
84|Po|Polonium|by|irradiation|=|Irradiated bismuth|Small heater for cold platforms
85|At|Astatine|name|accelerator (version 0.3)||Accelerator, bismuth target|Can sway a dimension
86|Rn|Radon|by|decay|=|Decaying radium|Tracer that finds deep uranium
87|Fr|Francium|name|accelerator (version 0.3)||Accelerator, gold target|Can sway a dimension
88|Ra|Radium|by|uranium|=|Uranium tailings|Decays into radon
89|Ac|Actinium|by|uranium|=|Uranium tailings|Better yield from the irradiation chamber
90|Th|Thorium|full|dimension (version 0.3)|=|Thorite, a rare trace in centrifuged ore|From version 0.3 on: tier 4 reactor and its fuel
91|Pa|Protactinium|by|irradiation (version 0.3)|=|Irradiated thorium|From version 0.3 on: decays into uranium-233, the seed of thorium fuel
92|U|Uranium|full|Nauvis|uranium-238|Uraninite|Reactor fuel, as in the base game
93|Np|Neptunium|by|spent fuel|=|Minor actinides, and americium as it decays|Irradiated to make plutonium-238
94|Pu|Plutonium|full|dimension (version 0.3)|=|Plutonium ore, a trace in spent fuel, and curium as it decays|Mixed uranium and plutonium fuel. From version 0.3 on: gate igniter, accelerator target
95|Am|Americium|by|spent fuel|=|Minor actinides|Long-lasting fuel for the tellurium generator
96|Cm|Curium|by|spent fuel|=|Minor actinides, and californium as it decays|Irradiated to make berkelium, californium and einsteinium
97|Bk|Berkelium|by|irradiation|=|Irradiated curium, and einsteinium as it decays|From version 0.3 on: accelerator target for tennessine
98|Cf|Californium|by|irradiation|=|Irradiated curium, and berkelium as it decays|From version 0.3 on: accelerator target for lawrencium, seaborgium and oganesson
99|Es|Einsteinium|by|irradiation|=|Irradiated curium, a few grains|From version 0.3 on: accelerator target for mendelevium
100|Fm|Fermium|name|accelerator (version 0.3)||Accelerator, curium target with hydrogen|Can sway a dimension
101|Md|Mendelevium|name|accelerator (version 0.3)||Accelerator, einsteinium target|Can sway a dimension
102|No|Nobelium|name|accelerator (version 0.3)||Accelerator, curium target|Can sway a dimension
103|Lr|Lawrencium|name|accelerator (version 0.3)||Accelerator, californium target|Can sway a dimension
104|Rf|Rutherfordium|name|accelerator (version 0.3)||Accelerator, plutonium target|Can sway a dimension
105|Db|Dubnium|name|accelerator (version 0.3)||Accelerator, americium target|Can sway a dimension
106|Sg|Seaborgium|name|accelerator (version 0.3)||Accelerator, californium target|Can sway a dimension
107|Bh|Bohrium|name|accelerator (version 0.3)||Accelerator, bismuth target|Can sway a dimension
108|Hs|Hassium|name|accelerator (version 0.3)||Accelerator, lead target|Can sway a dimension
109|Mt|Meitnerium|name|accelerator (version 0.3)||Accelerator, bismuth target|Can sway a dimension
110|Ds|Darmstadtium|name|accelerator (version 0.3)||Accelerator, lead target|Can sway a dimension
111|Rg|Roentgenium|name|accelerator (version 0.3)||Accelerator, bismuth target|Can sway a dimension
112|Cn|Copernicium|name|accelerator (version 0.3)||Accelerator, lead target|Can sway a dimension
113|Nh|Nihonium|name|accelerator (version 0.3)||Accelerator, bismuth target|Can sway a dimension
114|Fl|Flerovium|name|accelerator (version 0.3)||Accelerator, plutonium target|Can sway a dimension
115|Mc|Moscovium|name|accelerator (version 0.3)||Accelerator, americium target|Can sway a dimension
116|Lv|Livermorium|name|accelerator (version 0.3)||Accelerator, curium target|Can sway a dimension
117|Ts|Tennessine|name|accelerator (version 0.3)||Accelerator, berkelium target|Can sway a dimension
118|Og|Oganesson|name|accelerator (version 0.3)||Accelerator, californium target|Can sway a dimension
"""
ELEMENTS = []
for line in T.strip().splitlines():
    z, sym, name, level, home, proto, source, job = line.split("|")
    key = name.lower()
    fluid = proto.startswith("~")
    proto = proto.lstrip("~")
    if proto == "=": proto = "ds-" + key
    ELEMENTS.append(dict(z=int(z), sym=sym, name=name, key=key, level=level, home=home, proto=proto, fluid=fluid, source=source, job=job))

def position(z):
    """Row and column in the usual 18-column table; the two f rows sit below."""
    if z == 1: return 1, 1
    if z == 2: return 1, 18
    if z <= 10: return 2, z - 2 if z <= 4 else z + 8
    if z <= 18: return 3, z - 10 if z <= 12 else z
    if z <= 36: return 4, z - 18
    if z <= 54: return 5, z - 36
    if z <= 56: return 6, z - 54
    if z <= 71: return 8, z - 54
    if z <= 86: return 6, z - 68
    if z <= 88: return 7, z - 86
    if z <= 103: return 9, z - 86
    return 7, z - 100

def family(z):
    if z in (2, 10, 18, 36, 54, 86, 118): return "noble"
    if z in (1, 6, 7, 8, 15, 16, 34, 9, 17, 35, 53, 85, 117): return "nonmetal"
    if z in (3, 11, 19, 37, 55, 87): return "alkali"
    if z in (4, 12, 20, 38, 56, 88): return "earth"
    if 57 <= z <= 71: return "lanthanide"
    if 89 <= z <= 103: return "actinide"
    if z in (5, 14, 32, 33, 51, 52): return "metalloid"
    if z in (13, 31, 49, 50, 81, 82, 83, 84, 113, 114, 115, 116): return "post"
    return "transition"

COLOURS = dict(noble=(104, 74, 168), nonmetal=(52, 128, 74), alkali=(178, 66, 58), earth=(188, 112, 42), lanthanide=(164, 70, 132),
               actinide=(142, 54, 84), metalloid=(62, 122, 134), post=(78, 100, 140), transition=(66, 88, 164))
assert [e["z"] for e in ELEMENTS] == list(range(1, 119))
assert [sum(e["level"] == l for e in ELEMENTS) for l in ("full", "by", "name")] == [36, 61, 21], [sum(e["level"] == l for e in ELEMENTS) for l in ("full", "by", "name")]
