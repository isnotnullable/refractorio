"""Everything the 0.2 chemistry handles that is not itself an element: ores, mixes and stages in between.

Columns: name without ds-, shown name, group, icon style, colour, description
group: mineral, crushed, stage, mix, part, fluid. A group decides where the item sits in the crafting menu.
"""
T = """
cassiterite|Cassiterite|mineral|ore|96,72,58|SnO₂. Tin ore, found on high ground on Nauvis.
crushed-cassiterite|Crushed cassiterite|crushed|gravel|96,72,58|
tin-concentrate|Tin concentrate|stage|powder|150,132,112|
zinc-concentrate|Zinc concentrate|stage|powder|126,118,92|
mineral-sand|Heavy mineral sand|mineral|ore|64,56,66|Ilmenite and rutile, left behind when lava weathers. Holds titanium and a little scandium. Found on Vulcanus.
crushed-mineral-sand|Crushed mineral sand|crushed|gravel|64,56,66|
chromite|Chromite|mineral|ore|70,78,74|FeCr₂O₄. Chromium ore, found on Vulcanus.
crushed-chromite|Crushed chromite|crushed|gravel|70,78,74|
columbite|Columbite|mineral|ore|60,62,96|(Fe,Mn)Nb₂O₆. Holds niobium and a little tantalum. Found only in a niobium dimension, from version 0.3 on.
crushed-columbite|Crushed columbite|crushed|gravel|60,62,96|
zircon|Zircon|mineral|ore|190,120,82|ZrSiO₄. Holds zirconium and a little hafnium. Found only in a zirconium dimension, from version 0.3 on.
crushed-zircon|Crushed zircon|crushed|gravel|190,120,82|
thorite|Thorite|mineral|ore|148,96,34|ThSiO₄. Thorium ore. Found only in a thorium dimension, from version 0.3 on.
crushed-thorite|Crushed thorite|crushed|gravel|148,96,34|
plutonium-ore|Plutonium ore|mineral|ore|112,146,92|No such ore survived in our universe. Found only in a plutonium dimension, from version 0.3 on.
crushed-plutonium-ore|Crushed plutonium ore|crushed|gravel|112,146,92|
salt|Salt|stage|powder|232,232,226|NaCl. Split into sodium and chlorine in the electrolyser.
residue|Residue|mix|powder|108,100,94|What is left when ore is centrifuged or a mix is split. A great deal of it gives one unit of a main metal you choose.
iron-slag|Iron slag|mix|ore|84,74,72|A mix from centrifuged iron ore. Holds manganese and vanadium.
anode-slime|Anode slime|mix|powder|112,88,66|A mix from copper. Holds gold, selenium, molybdenum, arsenic, tellurium and very little rhenium.
flue-dust|Flue dust|mix|powder|146,140,128|A mix from galena. Holds barium, antimony, cadmium, bismuth, indium, germanium, mercury and thallium.
granite-concentrate|Granite concentrate|mix|gravel|176,150,142|A mix from cassiterite. Holds beryllium, rubidium and caesium.
light-rare-earths|Light rare earths|mix|powder|196,160,196|A mix from scrap. Holds neodymium, cerium, lanthanum, praseodymium, samarium and very little europium.
heavy-rare-earths|Heavy rare earths|mix|powder|160,196,164|A mix from xenotime. Holds yttrium, gadolinium, dysprosium, erbium, terbium, ytterbium, lutetium and very little thulium.
uranium-tailings|Uranium tailings|mix|powder|128,136,74|A mix from uraninite. Holds radium and actinium.
fission-products|Fission products|mix|powder|176,118,58|A mix from spent fuel. Holds technetium and promethium.
minor-actinides|Minor actinides|mix|powder|128,92,142|A mix from spent fuel. Holds neptunium, americium and curium.
irradiated-curium|Irradiated curium|mix|ingot|190,112,176|A mix from the irradiation chamber. Holds berkelium, californium and a few grains of einsteinium.
uranium-233|Uranium-233|part|ingot|96,196,84|The seed of thorium fuel. Protactinium turns into it by itself.
plutonium-238|Plutonium-238|part|ingot|232,112,62|Glows with its own heat. Made from neptunium in the irradiation chamber.
bronze-bearing|Bronze bearing|part|ring|186,128,62|Copper and tin. Lets early machines turn faster.
fertiliser|Fertiliser|part|powder|150,170,96|Phosphorus and nitrogen. More bioflux from the same fruit.
brine|Brine|fluid|drop|150,190,170|Salt water from deep wells in dry regions of Nauvis.
bittern|Bittern|fluid|drop|176,160,96|The liquid left when salt is taken out of brine. Holds bromine, potassium, strontium, boron and iodine.
rare-gas|Rare gas|fluid|gas|170,140,220|The last hundredth of the air. Holds neon, krypton and xenon.
nickel-iron|Nickel-iron|mineral|ore|150,142,134|Fe,Ni. The bare metal of a planet's core, with a little sulfur and copper. Found on the shattered planet.
crushed-nickel-iron|Crushed nickel-iron|crushed|gravel|150,142,134|
platinum-ore|Platinum ore|mineral|ore|196,200,214|PtAs₂. Holds platinum and the platinum group metals. Found on the shattered planet.
crushed-platinum-ore|Crushed platinum ore|crushed|gravel|196,200,214|
icy-crust|Icy crust|mineral|ore|150,196,224|Frozen water and carbon from the outer crust. Found on the shattered planet.
superalloy|Superalloy|part|ingot|176,150,196|Nickel, chromium and cobalt. Keeps its strength when it glows red.
"""
MATERIALS = []
for line in T.strip().splitlines():
    name, shown, group, style, colour, text = line.split("|")
    MATERIALS.append(dict(name=name, shown=shown, group=group, style=style, colour=tuple(map(int, colour.split(","))), text=text))

# Decay runs on the timer that spoils food: minutes until it is gone, and what is left.
DECAY = {
    "ds-radium": (20, "ds-radon"), "ds-radon": (10, "ds-lead-plate"), "ds-polonium": (15, "ds-lead-plate"),
    "ds-actinium": (60, "ds-lead-plate"), "ds-protactinium": (10, "ds-uranium-233"), "ds-americium": (240, "ds-neptunium"),
    "ds-curium": (120, "ds-plutonium"), "ds-berkelium": (30, "ds-californium"), "ds-californium": (60, "ds-curium"),
    "ds-einsteinium": (10, "ds-berkelium"), "ds-plutonium-238": (240, "uranium-238"),
}
