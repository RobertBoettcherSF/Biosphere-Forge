# Biosphere Forge: Design Document. The title Biosphere Forge has been chosen.

Status: draft 1, for Robert's review. Nothing in this document has been built.

This is a design for an original planet-simulation game in Plain Ada, compiled
to WebAssembly and played in a browser. Its *gameplay* follows a well-known
1990 planet simulator. Everything below describes mechanics, quantities and
relationships in our own words, with our own names for every system, tool,
life class and scenario. No names, text, art, sound or data from the original
product go into the repository (see section 0).

How to read the tables: a number marked **[M]** comes from the reference
manual (a quantity stated there). A number or rule marked **[D]** is our own
design choice, to be tuned. A number marked **[B]** must be measured by
black-box observation (section 15) before we fix it.

---

## 0. Ground rules

1. **Copyright first.** We implement ideas and behaviour, not expression. No
   original names, graphics, text, music, icons or layout. The reference
   material stays outside the repository and is never quoted or redistributed.
   Screenshots and footage of the reference stay internal.
2. **Generic names everywhere**, in code, UI, docs and comments. English only.
3. **Licence.** Public repository, MIT licence, containing only what is needed
   to run, set up like the Megacorp-Simulator repo (section 14).
4. **Workflow.** Before each build step a numbered list of planned changes is
   posted for Robert; building starts after his "Go". One item at a time.
5. **Quality.** Zero GNAT warnings, fixed in code and never suppressed. Tests
   wherever they produce a useful report.

---

## 1. Overview: goal and loop

The player is an invisible caretaker of a whole planet. The planet runs by
itself: rock moves, air and water circulate, climate settles, life appears and
evolves, and one species may build a civilisation. The player cannot command
the inhabitants. The player shapes conditions: moving land, nudging global
parameters, seeding life, dropping engines that rewrite the atmosphere, and
triggering disasters, all paid for from a limited pool of **caretaker energy**.

Goals depend on the start mode:

| Mode | Goal |
|---|---|
| Open sandbox (random planet, any time scale) | None fixed. Explore, experiment, keep life going. |
| Early-life scenarios | Get a species to civilisation, or past the industrial revolution. |
| Hostile-planet scenarios (Mars, Venus, ice, desert) | Reach 25,000 total life points and 1,000 civilised population **[M]** inside the time limit (200 years for Mars, 500 for the other three **[M]**). |
| Present-day Earth scenario | Solve pollution, war, famine, warming and energy shortage, then complete a migration project to another planet **[M]**. |
| Future Earth scenario | Open-ended improvement of an advanced civilisation on a damaged Earth. |

Core loop (one real-time cycle):

1. Look at map layers and graphs to read the planet's state.
2. Decide on an intervention: a map tool, a parameter change, or a trigger.
3. Pay its energy cost; see the effect after some ticks.
4. Watch feedbacks (temperature, rain, biomes, populations, pollution).
5. Move up through four time scales as milestones are met, or fail
   (mass extinction, civilisation collapse, planet overheating, time limit).

The planet also has a finite life: stellar input rises steadily and the planet
is considered doomed at about 10 billion years of age **[M]**.

---

## 2. Time scales and simulation clock

Four time scales set how much planet time passes per tick and which systems
dominate.

| Time scale | Starts | Ends / next-scale trigger | Dominant systems |
|---|---|---|---|
| Geologic | Newly formed, molten planet | Multi-cellular life confirmed | Crust, volcanism, meteors, ocean formation, first microbes |
| Evolution | Diverse multi-cellular life | A species reaches intelligence and starts a civilisation | Climate, biomes, speciation, extinctions |
| Civilisation | First civilisation appears | Industrial revolution | City growth, wars, early pollution, tool ages |
| Technology | Industrial revolution | Migration to another planet, or collapse | Energy mix, pollution, science, terraforming |

Rules:

- The clock is a single global age (years). Each time scale defines years per
  tick. Picking a scale in a sandbox start sets the initial state and tick
  length; scenarios fix both.
- Moving to a later scale is allowed only when the trigger above is met.
  Slower systems (plate motion, erosion) still run but are barely visible at
  fast scales.
- A speed control offers pause plus several run speeds (how many levels:
  open question **[B]**). Pause allows inspection and commands at no sim cost.

Tick-length proposal **[D]** (to be calibrated against the black-box tests):

| Scale | Years per tick | Approx. ticks to cross the scale |
|---|---|---|
| Geologic | 10,000,000 | a few hundred |
| Evolution | 1,000,000 | several hundred to a few thousand |
| Civilisation | 100 (shrinking toward 10 when the industrial age nears) | a few hundred |
| Technology | 1 | 200 to 500 for scenario time limits |

Reference timeline facts **[M]**: planet age 4.5 billion years at present
Earth; oceans appear about 600 million years after formation; first microbes
about 3.5 billion years ago; the other real-Earth dates for each life class are
in section 6 and are used only for labels and scenario start ages.

---

## 3. Map and views

### 3.1 State

A single wrapping grid describes the planet surface (see section 13 for
fields). The same grid backs three presentations:

| View | Purpose |
|---|---|
| Overview map | Whole planet flat map with a rectangle marking the area shown in the detail view. Shows the selected map layer. |
| Detail view | Zoomed area of the grid; the only place map tools are applied. Scrolls when the cursor reaches an edge. A small inset overview can be toggled to show location. |
| Globe view | The same planet drawn as a rotating sphere; the player can steer the rotation. Read-only. |

A status strip is visible in every view: planet age, cost of the currently
selected action, energy left, and a warning line (for example "oxygen low").

### 3.2 Map layers

Each layer recolours the overview (and detail) from existing cell fields.

| Layer | Shows |
|---|---|
| Elevation and depth | Land height shading and sea depth shading |
| Crust motion | Arrows for the molten-layer flow driving plate drift; opposite arrows side by side mark plate boundaries |
| Events | Active disasters and notable happenings |
| Sea temperature | Ocean surface temperature |
| Sea currents | Direction of surface currents |
| Rainfall | Precipitation |
| Air temperature | Surface air temperature |
| Plants | Biome distribution |
| Animals | Distribution per life class |
| Air currents | Prevailing wind direction |
| Civilisation | Cities by tool age plus the placement of engines |

### 3.3 Controls (our mapping)

| Action | Keyboard / pointer **[D]** |
|---|---|
| Move cursor | Mouse hover, arrow keys, drag to pan |
| Switch overview/detail | Tab or a toolbar button |
| Open tool palette | Right click, or a toolbar button |
| Select / apply | Left click or Enter |
| Cancel | Esc |
| Open menu bar (layers, panels, graphs, save/load, speed, sound, advisor) | Toolbar |
| Debug report | F9 (section 14) |

---

## 4. Geosphere

### 4.1 State

- Per-cell: elevation (negative below sea level), crust type
  (oceanic/continental), crust age, a molten-layer flow vector, volcanic
  activity flag, an erosion accumulator.
- Global: core heat, core size fraction, plate-drift speed, meteor rate, axial
  tilt, volcanism rate, erosion rate, sea level.

### 4.2 Per-tick update

1. **Flow field.** A coarse vector field of molten-layer flow is generated from
   core heat and core size. A larger, cooler core means a thinner molten layer
   and slower flow **[M relationship]**.
2. **Drift.** Land cells are shifted along the flow field in proportion to the
   drift setting. Where flows diverge, new oceanic crust forms; where they
   converge, crust crumples into mountains or is consumed. Boundaries are the
   places where neighbouring arrows oppose each other.
3. **Volcanism.** Random eruptions at a frequency set by the volcanism rate
   and scaled by core heat. Larger core heat means larger eruptions (taller
   peaks, bigger islands). Eruptions are milder on young planets with large
   cores **[M relationship]**. Each eruption raises terrain, injects dust and
   gas into the atmosphere, and in ocean cells can trigger a tidal wave.
4. **Meteors.** Impacts arrive at the meteor rate (high early in a planet's
   life). Land impact: crater plus dust. Ocean impact: water vapour plus wave.
5. **Erosion.** Raised terrain slowly lowers at the erosion rate, depositing in
   neighbouring low cells. Over time this produces shelves, shallows and
   sandbanks **[M relationship]**.
6. **Earthquakes.** Occur at plate boundaries; damage cities there.
7. **Core cooling.** Core size grows at the core-formation rate; the molten
   layer thins accordingly.
8. **Sea level.** Recomputed from total water volume; cells flip land/sea.

### 4.3 What it affects

Climate (altitude cools; land/sea pattern drives rainfall and currents), biome
placement, shallow-water area (which gates marine evolution, section 6),
civilisation (earthquake zones), and the atmosphere (dust, gases).

### 4.4 Player controls

| Control | Effect | Cost |
|---|---|---|
| Parameter panel: volcanism, erosion, core heat, plate drift, core formation, meteor rate, axial tilt | Sliders (section 10.2) | 100 per panel opened, even with no change **[M]** |
| Raise/lower land tool | Change a cell's elevation by a step | 50 **[M]** |
| Trigger volcano / meteor / earthquake (with a chosen direction) | See section 9 | 50 each **[M]** |

Notes: axial tilt controls season strength and matters only at the civilisation
and technology scales. Slow geology parameters are hard to observe unless the
geologic scale is running **[M relationship]**.

---

## 5. Atmosphere, climate and water

### 5.1 State

- Global gas amounts (nitrogen, oxygen, carbon dioxide, methane, water vapour,
  dust) with a trend sign each (rising, falling, steady) and a total pressure.
- Per-cell: air temperature, sea temperature, cloud cover, rainfall, wind
  vector, current vector, humidity, ice cover.
- Global: solar input, cloud reflectivity, surface reflectivity, greenhouse
  strength, cloud formation rate, rain rate, heat-transfer rate.

Reference compositions **[M]**: present Earth is about 79% nitrogen, 21%
oxygen, 0.03% carbon dioxide; a lifeless Earth would hold about 98% carbon
dioxide and almost no oxygen. A healthy oxygen share lies between 15% and 25%.

Reference mean surface temperatures **[M]**: Mars about -53 degrees C,
Venus about 470 degrees C.

### 5.2 Per-tick update (energy-balance model, our own)

1. **Insolation per cell** from solar input, latitude, and axial tilt and
   season phase.
2. **Absorbed heat** = insolation x (1 - albedo), where albedo mixes surface
   reflectivity (ice and snow are brighter, ocean darker, biome-dependent) and
   cloud reflectivity.
3. **Greenhouse retention.** Fraction of heat held in grows with water vapour,
   carbon dioxide, methane, and total pressure. A denser atmosphere also damps
   temperature swings **[M relationship]**.
4. **Temperature relaxation.** Each cell moves toward its local balance
   temperature; neighbouring cells and the ocean exchange heat at the
   heat-transfer rate.
5. **Ocean.** Sea surface temperature follows the air with a lag. Warm ocean
   evaporates more; evaporation fills the vapour pool. A simple gyre pattern
   sets sea currents from land layout and wind.
6. **Clouds and rain.** Vapour becomes cloud at the cloud-formation rate; cloud
   rains out where air rises (windward of mountains, over warm sea) at the rain
   rate; rain feeds rivers and lakes.
7. **Winds.** Large-scale cells from latitude bands, bent by land.
8. **Gas budgets.** Plants absorb CO2 and release O2; bacteria release methane;
   volcanism adds CO2 and dust; burning fuels adds CO2; fires burn off O2; dust
   decays slowly with time; oxygen/CO2 engines transfer between pools.
9. **Ice.** Cells below freezing accumulate ice, which raises albedo
   (positive feedback). Warm cells shed it.

### 5.3 Relationships to preserve (these are testable)

| Change | Expected response |
|---|---|
| More CO2 or vapour or methane | Warmer planet; more evaporation, rain increases then clouds raise albedo |
| Lower cloud reflectivity | More heat reaches the surface, warmer |
| Lower surface reflectivity | More heat absorbed, warmer |
| Solar input to minimum | Sun effectively off; planet freezes |
| Higher heat-transfer rate | Ocean and air equalise; smaller polar-equatorial gap |
| Ice meteor on a dry planet | Adds water; creates oceans |
| Water injected on a very hot planet | Vapour traps heat and makes it hotter, so ice impacts do not cool Venus-like worlds |
| Lots of dust | Less light at the surface; cooling; mass-extinction risk |
| Very high oxygen | Fires |
| Sea temperature high | Storm formation (section 9) |
| Thin atmosphere | Large temperature swings |

### 5.4 Player controls

| Control (atmosphere panel) | Effect |
|---|---|
| Solar input | Incoming heat scale; lowest setting turns the sun off |
| Cloud reflectivity | Heat blocked by clouds |
| Greenhouse strength | Multiplier on heat retention |
| Cloud formation | Vapour to cloud rate |
| Rainfall | Global rainfall scale |
| Surface reflectivity | Land albedo scale |
| Heat transfer | Air-ocean and horizontal mixing rate |

Opening this panel costs 100 **[M]**. The same panel is locked in the four
hostile-planet scenarios (only the civilisation panel is editable there)
**[M]**.

Gas engines are in section 8.

---

## 6. Biosphere and evolution

### 6.1 Plant biomes

Biomes are chosen by temperature, rainfall and altitude. They are placed by
the simulation automatically whenever conditions are met, and the player may
also place them; a placed biome that does not match its climate dies back or
changes.

| Biome | Climate (temperature / rain) | Animal support | Special |
|---|---|---|---|
| Bare rock | any, with no CO2 or no rain | none | Nothing can be planted without CO2 and rain |
| Polar tundra | cold / dry | none | |
| Cold forest (taiga) | cold / moderate to high | all land classes | |
| Desert | moderate to hot / very low | reptiles only | |
| Grassland | moderate / high | land animals thrive | |
| Temperate forest | moderate / high | many classes | |
| Jungle | hot / high | very many classes | Strong oxygen producer |
| Swamp | hot / moderate | second-richest, plus some marine | |
| Ocean | water | marine classes | Strong climate influence; first appears about 600 million years after formation |

Placing a biome costs 50 **[M]**.

### 6.2 Life classes

There are 15 classes: 7 marine and 8 on land **[M]**. 14 can be placed by the
player; the 15th (a mobile carnivorous plant that eats insects) can only arise
by evolution from insects and almost never becomes intelligent **[M]**.
Every class holds 16 species ordered from primitive (1) to advanced (16).
When a class reaches species 16, that species becomes intelligent. Many
classes never reach their 16th species unless the player helps (for example via
the evolution catalyst) **[M]**.

Marine and aquatic-capable classes (placement cost in energy points **[M]**):

| # | Class (generic name) | Real-Earth label for flavour | Cost |
|---|---|---|---|
| 1 | Bacteria-type (cells without nucleus) | about 3.5 billion years ago | 35 |
| 2 | Single-cell with nucleus | about 2 billion years ago | 70 |
| 3 | Radial soft animals | about 700 million years ago | 105 |
| 4 | Jointed-leg shell animals | about 600 million years ago | 140 |
| 5 | Soft-bodied clever swimmers | about 600 million years ago | 175 |
| 6 | Bony fish | about 430 million years ago | 210 |
| 7 | Marine mammals (also survive in jungle rivers) | evolve from land mammals | 245 |

Land classes:

| # | Class | Real-Earth label | Cost |
|---|---|---|---|
| 8 | Three-cord ancient animals (an extinct real-world group, playable here) | | 280 |
| 9 | Insects | about plants-on-land time | 315 |
| 10 | Amphibians | about 410 million years ago | 350 |
| 11 | Reptiles | about 330 million years ago | 385 |
| 12 | Giant reptiles | 260 to 65 million years ago | 420 |
| 13 | Birds | about 220 million years ago | 455 |
| 14 | Mammals | about 220 million years ago; humans about 4 million | 490 |
| 15 | Mobile carnivorous plants | from insects | not placeable |

Note the cost pattern: classes 1 to 14 cost 35 times their position. We keep
that rule.

### 6.3 Class-to-class evolution

When a species mutates, it moves into a new class and never reverts. The
manual states ranges of species indexes. Our table (indexes are within the
source class):

| From | Species range | To |
|---|---|---|
| Bacteria-type | 9 to 16 | Single-cell with nucleus |
| Single-cell with nucleus | 13 to 16 | Radial soft animals |
| Radial soft animals | 1 to 8 | Jointed-leg shell animals |
| Radial soft animals | 9 to 12 | Three-cord ancient animals |
| Jointed-leg shell animals | 1 to 4 | Soft-bodied clever swimmers |
| Jointed-leg shell animals | 5 to 12 | Insects |
| Soft-bodied clever swimmers | 5 to 12 | Bony fish |
| Bony fish | 1 to 8 | Amphibians |
| Bony fish | 9 to 12 | Three-cord ancient animals |
| Amphibians | 1 to 8 | Reptiles |
| Reptiles | 1 to 8 | Giant reptiles |
| Reptiles | 9 to 12 | Mammals |
| Giant reptiles | 1 to 4 | Birds |
| Giant reptiles | 5 to 8 | Mammals |
| Mammals | 5 to 12 | Marine mammals |
| Marine mammals | 13 to 16 | Mammals |
| Insects | co-evolve with carnivorous plants | Mobile carnivorous plants |
| Three-cord ancient animals, Birds, Mobile carnivorous plants | none | (no further class) |

(The "first/next/middle/last N" phrasing in the source is mapped to index ranges
above; the exact mapping for the middle ranges is **[B]** until observed.)

### 6.4 State and per-tick update

State per species slot (15 classes x 16 species): population (global and per
cell), tolerance window, "unlocked" flag, intelligence flag.

Per tick:

1. **Habitat check per cell.** A class lives in a cell only if its terrain
   type and biome support it (table 6.1) and temperature is within its
   tolerance window. The window width is the thermal-tolerance parameter.
2. **Growth.** Population in supportive cells grows by reproduction rate x
   available plant mass; dies off in unsuitable cells. Plant mass itself grows
   from sunlight, rain and CO2 and is the base of all animal population.
   Roughly 99% of the total living mass is plants **[M]**.
3. **Spread.** Neighbour cell seeding.
4. **Mutation.** Each species has a per-tick chance (mutation rate parameter)
   to produce a variant that jumps to a different species slot or, within the
   allowed ranges of 6.3, to another class.
5. **Advancement.** Species index within a class advances at the advance-rate
   parameter, scaled by population and environment stability.
6. **Intelligence.** On reaching species 16 of a class the species becomes
   intelligent; if it is land-living and can use fire it may found a
   civilisation (section 7). Marine intelligence cannot make fire and
   therefore cannot create a technological civilisation **[M]**; land is needed.
7. **Extinction check.** Mass-extinction pressure builds when any of: dust is
   too high; oxygen share is below about 20%; temperature is too low
   **[M]**. Pressure removes species and populations.
8. **Gas and fuel effects.** Bacteria add methane; plants fix CO2 at the
   absorption rate and release oxygen; dead mass accumulates as fossil fuel
   during the evolution scale (section 7).
9. **Shallow-water limit.** Advanced marine classes need shallow water; with
   too little continental shelf, marine evolution stalls. Fix by raising sea
   floor (land tool or volcano) or lowering coast (land tool or meteor)
   **[M]**.

### 6.5 Player controls

| Control | Effect | Cost |
|---|---|---|
| Biome tool | Put a biome in a cell | 50 |
| Life tool (14 classes) | Seed that class in a cell | 35 to 490, table 6.2 |
| Evolution catalyst (section 8) | 1-in-3 chance a chosen species advances **[M]** | 2500 |
| Biosphere panel (6 sliders) | See below | 100 per open |

| Biosphere slider | Meaning |
|---|---|
| Thermal tolerance | Width of the survivable temperature window |
| Reproduction rate | Speed of population growth (also uses up future fuel reserves) |
| CO2 absorption | How strongly plants draw down carbon dioxide |
| Advance rate | How quickly species step up toward intelligence |
| Mutation rate | Chance of branching into new species or classes |

(Five sliders in the source. Open question 4 asks whether to look for more.)

---

## 7. Civilisation

### 7.1 State

- Cities, each with tool age, population density tier, location, owning
  species, pollution output, and plague/war flags.
- Global: total civilised population, tech level, science progress,
  food stock, quality of life, pollution, war frequency, plague frequency,
  radioactivity map, fossil fuel store, nuclear fuel store.

### 7.2 Tool ages

Seven ages in order **[M]**, with placement cost for the player:

| Age (generic label) | Cost | Notes |
|---|---|---|
| Stone | 500 | Fire and group living; about 1 million years ago |
| Bronze | 1000 | Metals, early farming; from about 3500 BC |
| Iron | 1500 | Iron tools; about 3000 years ago |
| Industrial | 2500 | Machines; environmental damage starts |
| Atomic | 2500 | Atomic energy; the present day |
| Information | 3000 | Computing |
| Nano | 3500 | Transporters, terraforming and space travel |

Each city shows one of three population densities, shown as red, then blue,
then yellow as it grows. Density grows through trade and communication.
The player may only place an age that fits the current era.

### 7.3 Per-tick update (our model)

1. **Food and growth.** City population grows with food. Food production
   follows the "food" allocation and surrounding biome quality.
2. **Energy supply.** Five sources produce energy (7.4). Total supply is split
   by the allocation sliders (7.5).
3. **Science.** Progress accumulates from the science share. When progress
   crosses an age threshold, the city advances. Too little science slows or
   halts progress. Too much science too early destabilises (wars and plagues)
   **[M relationship]**.
4. **Pollution.** Burning fossil fuel and bio energy emits CO2; industrial
   age cities emit local pollution; nuclear is clean until an accident or war.
5. **War.** Probability rises with fuel shortage (fossil and nuclear), fast
   growth beyond local supply, and low ethics share. Wars destroy cities and
   may escalate to nuclear contamination when nuclear stocks are high.
6. **Plague.** More frequent in low-tech cities, reduced by the medicine
   share; spreads to neighbouring cities, including high-tech ones.
7. **Quality of life.** Rises with the art share, falls with long work hours
   (high total energy investment) **[M relationship]**.
8. **Radiation.** Contaminated cells are lethal to life; contamination
   decays over time; a tidal wave on a coast can wash it away.
9. **Fuel stocks.** Fossil fuel accumulates during the evolution scale and is
   consumed during the civilisation scale. The catalyst or the science slider
   can push a civilisation forward faster than fuel is built up, which can
   cause collapse **[M relationship]**.
10. **Migration.** At the nano age and with a project started, the species may
    leave the planet; that ends the technology scale in success.

### 7.4 Energy sources (civilisation panel, part 1)

| Source | Notes **[M]** |
|---|---|
| Biomass energy | Burning wood, animals, plants, and muscle work, incl. recycled fuel. Efficiency rises with tools and science. Emits CO2 (minor). |
| Wind and sun | Sails, windmills, solar heating. Efficiency rises with tech. |
| Water and earth heat | Waterwheels, dams, steam, geothermal. Efficiency rises with tech. |
| Fossil fuel | Coal and oil. Amount set by life mass during evolution. Burning triggers the greenhouse effect. |
| Nuclear | Fission. Radioactivity release on accidents or nuclear war. |

### 7.5 Energy allocation (civilisation panel, part 2)

| Sink | Effect **[M]** |
|---|---|
| Ethics | Reduces the intensity of violent conflict |
| Science | Raises technology advancement speed |
| Food | Raises food production and population |
| Medicine | Fewer and milder plagues |
| Arts and media | Raises quality of life |

### 7.6 Player controls

| Control | Effect | Cost |
|---|---|---|
| Place a city of a given age | Seeds civilisation | 500 to 3500 |
| Civilisation panel: 5 investment sliders and 5 allocation sliders | See above | 100 per open |
| Tidal wave, plague, etc. | Section 9 | 50 each |

Advice for balance rules that should be reproduced: lower fossil and nuclear
investment to reduce war; raise ethics to cut war; raise science to speed
progress; raise food to grow population; raise medicine for fewer plagues;
less fossil and more nuclear for less pollution (and advance quickly into the
atomic age).

---

## 8. Player tools and terraforming ("engines")

Engines are persistent objects on the map. Once placed they keep working until
destroyed (by a disaster or an event), so the player should not stack many
**[M]**. They are the main way to rescue hostile planets.

| Tool | Per-tick effect | Cost **[M]** |
|---|---|---|
| Biome maker | Looks at terrain and climate in its area, produces the biome type that survives there, and switches type if climate shifts | 500 |
| Oxygen engine | Removes CO2 from the air, adds free O2; cools a hot planet; too much O2 causes fires | 500 |
| Nitrogen engine | Adds nitrogen; raises pressure; stabilises gas ratios and temperature | 500 |
| Vapour engine | Adds water vapour; more humidity and rain; too much brings greenhouse heating | 500 |
| CO2 engine | Adds CO2; feeds plants; too much heats the planet | 500 |
| Ice meteor | One-shot: delivers a large water mass to a dry area to make oceans | 500 |
| Evolution catalyst | One-shot: click a species; 1 in 3 chance to advance it. Not usable on every species. Risk: civilisation can outrun fuel and collapse | 2500 |

Other tools and costs **[M]**:

| Tool | Effect | Cost |
|---|---|---|
| Raise / lower land | Alters elevation | 50 |
| Inspect | Opens an info panel on a cell | 5 |
| Open a parameter panel | See sections 4 to 7 | 100 |
| Trigger an event | Section 9 | 50 |

A hidden bonus cache exists in each scenario. It can be in place from the start
or appear after a condition is met, shows as a pink box, and tells the player
what it does when inspected **[M]**. We will define our own bonuses (open
question 9).

---

## 9. Events and disasters

### 9.1 Triggerable events (cost 50 each **[M]**)

| Event | Cause in nature | Effect |
|---|---|---|
| Storm (tropical cyclone) | Warm ocean | Heavy rain, can raise tidal waves, can wreck cities; useful for adding rain |
| Tidal wave | Quake, storm, volcano, meteor | Destroys coastal cities and land life; can clear radiation |
| Meteor | Space | Crater, tidal wave if at sea, dust if on land, vapour if at sea; can cause extinctions; useful to add rain, make lakes, remove unwanted land |
| Volcano | Hot core | Raises terrain, makes islands and mountains, adds dust that blocks sunlight, tidal wave at sea; weaker on young large-core planets |
| Fire | Oxygen too high | Burns land; useful to cut oxygen; destruction |
| Earthquake | Plate boundaries | Choose a release direction to push plates; damages cities near boundaries |
| Plague | Disease, low tech | Destroys towns; spreads to nearby cities; only destructive |

### 9.2 Non-triggerable events (appear on their own)

| Event | Cause **[M]** |
|---|---|
| War | Fuel competition, rapid growth, low ethics share, or no cause at all |
| Pollution alert | Local pollution too high; prevented by non-polluting energy |
| Radiation contamination ("winter") | Many atomic tests or a reactor meltdown; lethal until it decays |
| Migration | The species is advanced enough to leave |

### 9.3 Event model

Every event has: a location, a radius, a start tick, a duration, and per-cell
effects. Natural triggers roll chances each tick from conditions (for example
storms need warm seas). Player triggers skip the roll. The events layer
(3.2) shows active events.

---

## 10. Energy budget and parameter panels

### 10.1 Two energy economies

1. **Civilisation energy** (inside the sim): produced by five sources, split
   by five sinks (section 7).
2. **Caretaker energy** (the player's budget, in "energy points"): spent on
   every command, restored as the planet evolves.

Caretaker energy by difficulty **[M]** (with our reading of the source):

| Difficulty | Start | Panels | Other |
|---|---|---|---|
| Unlimited | no limit | moderate, mostly fixed | Not offered in scenarios |
| Easy | 5000 | moderate, fixed | Does not rise with time |
| Normal | 2000 | moderate, fixed | Does not rise with time |
| Hard | 2000 (also its maximum) | random | No automatic evolution; the player must pay for it |

Scenario starts use their own scripted energy level; random and the
albedo-regulation scenario allow free selection. The source gives no
regeneration formula **[B]**; our default is regeneration proportional to total
life points plus civilised population, capped at the start value **[D]**.

### 10.2 Parameter panels

Four panels group the sliders. Opening one costs 100 **[M]**. Each slider
moves a value up or down in steps; moving it left decreases, right increases;
cancel leaves it unchanged.

| Panel | Sliders (generic names) |
|---|---|
| Geosphere | Volcanism, erosion, core heat, plate drift, core formation, meteor rate, axial tilt |
| Atmosphere | Solar input, cloud reflectivity, greenhouse strength, cloud formation, rainfall, surface reflectivity, heat transfer |
| Biosphere | Thermal tolerance, reproduction, CO2 absorption, advance rate, mutation rate |
| Civilisation | 5 investment + 5 allocation |

Panels are locked per scenario (section 11).

---

## 11. Scenarios and start modes

Scenario menu: eight scenarios in a fixed order. Completing one unlocks the
next; progress is saved **[M]**. Random planet and the albedo-regulation
scenario are separate entries.

| # | Scenario (generic name) | Start state | Time scale | Win condition | Notes |
|---|---|---|---|---|---|
| 1 | Water world | All ocean, no land | Evolution | A species builds a civilisation | Make land by volcanoes or by raising sea floor; make shallow shelves; land is needed for fire |
| 2 | Early animal era Earth | Earth about 550 million years ago, early land plants and insects | Evolution | A species makes civilisation, then an industrial revolution | Plate motion follows an Earth-like script for the first ~200 million years; huge temperature swings; any class may evolve intelligence |
| 3 | Present-day Earth | Industrial era, serious pollution | Technology | Finish the migration project | Pollution, war, famine, warming, energy shortage, nuclear risk; the ethics slider reduces war |
| 4 | Mars | Rock, mean -53 degrees C, almost no air, no water, no life | Technology | 25,000 life points and 1,000 population in 200 years | Ice meteors; engines; only civilisation panel editable |
| 5 | Venus | Mean 470 degrees C, dense CO2 | Technology | Same goals in 500 years | Cool it by removing CO2 with oxygen engines; ice meteors make it hotter by adding vapour |
| 6 | Ice planet | Far from the sun, almost all snow | Technology | Same goals in 500 years | Warm it by atmosphere control |
| 7 | Desert planet | Hot, dry, only reptiles | Technology | Same goals in 500 years | Cool first, then ice meteors for oceans |
| 8 | Future Earth | Late-era Earth | Technology | Open-ended | Uses everything learned |
| R | Random planet | Generated; pick difficulty and time scale | any of four | None | Fewer limits |
| A | Albedo-regulation world | Only life: two-colour flowers | Evolution | Keep life alive as the sun brightens | Almost no clouds; dark flowers spread when cold and light flowers when hot; a graph of flower counts; if unregulated oceans boil |

Panel locks **[M]**: in scenarios 4 to 7 only the civilisation panel can
change.

Planet generation for the random start (our design): fractal noise elevation;
sea level to match chosen ocean fraction; core heat and drift random within
ranges; for the geologic scale start molten with no oceans.

---

## 12. Data and graph screens

| Screen | Content |
|---|---|
| Gas mix | Percent share of nitrogen, oxygen, carbon dioxide, methane, water vapour and dust, each with a rising/falling mark |
| Plant mix | Biome shares over time |
| Animal mix | Share per life class |
| Technology mix | Share of civilisations by age |
| History | 15 selectable series, up to 4 shown at once: CO2, O2, methane, sea temperature, air temperature, rainfall, civilised population, total biomass, fossil fuel, nuclear fuel, food, war frequency, plague count, pollution, and one more not yet identified (open question 5) |
| Planet report | Time scale, count of life, most advanced species, most advanced civilisation, civilised population, energy produced and allocated; shows the migration state |
| Advisor | A hint panel which gives scenario help messages |

Notes **[M]**: biomass is about 99% plants; fossil fuel storage rises in the
evolution scale and drops in civilisation; the planet report lets the player
see the effect of civilisation sliders.

Additional views (ours): a small time-series store (ring buffer per series)
exported in the debug report.

---

## 13. Data model sketch

### 13.1 Grid

Proposal **[D]**: 128 columns by 64 rows, equirectangular, wrap in x, clamp
in y, one cell about 2.8 degrees. The reference grid size is not in the
manual and can be matched later if observed **[B]**. All per-cell storage in a
single array of records for easy hashing and debug export.

### 13.2 Per-cell fields

| Field | Type / range **[D]** | Meaning |
|---|---|---|
| Elevation | integer, -128..127 | Land height or sea depth |
| Crust kind | oceanic or continental | |
| Crust age | 0..255 | Ticks-scaled |
| Flow dx, dy | -7..7 | Molten layer motion |
| Air temp | 0.1 degree C units, -800..1500 | |
| Sea temp | same | Valid only for water cells |
| Humidity | 0..255 | |
| Cloud | 0..255 | |
| Rain | 0..255 | |
| Wind dx, dy | -7..7 | |
| Current dx, dy | -7..7 | Water cells |
| Ice | 0..255 | |
| Biome | enum (section 6.1) | |
| Plant mass | 0..65535 | |
| Animals | 14 classes, each 0..255 | Local density |
| Species slot | per class, 1..16 | Dominant species here |
| City | none or record index | |
| Contamination | 0..255 | |
| Event id | 0 or index | Active event here |
| Engine id | 0 or index | |

### 13.3 Global variables

| Group | Variables |
|---|---|
| Clock | Age in years, time scale, years per tick, tick counter, speed |
| Geosphere | Core heat, core size, volcanism, erosion, drift speed, core formation rate, meteor rate, axial tilt, sea level |
| Atmosphere | Gas amounts (N2, O2, CO2, CH4, H2O, dust), pressure, solar input, cloud reflectivity, surface reflectivity, greenhouse, cloud rate, rain rate, heat transfer |
| Biosphere | Thermal tolerance, reproduction, CO2 absorption, advance rate, mutation rate; 15 x 16 species table (alive, population, intelligent) |
| Civilisation | Five investment values, five allocation values, science progress, tech level, food, quality of life, pollution, war count, plague count, fossil stock, nuclear stock, population |
| Player | Energy points, max energy, difficulty, scenario id, panel lock mask |
| Meta | Seed, RNG state, build sha, version |
| History | Ring buffers for the 15 graph series |

### 13.4 Determinism

Integer and fixed-point arithmetic throughout the sim core, with our own
seeded PRNG, so native and WASM builds produce identical state digests for a
fixed seed (as in the model repo's engine-check). Rendering reads the state
but never alters it.

---

## 14. Studio requirements

| Requirement | Design |
|---|---|
| Repository | New public MIT repository (name TBD), laid out like Megacorp-Simulator: root with LICENSE, NOTICE (for the runtime exception text), README, CHANGELOG, `docs/`, a Plain Ada project directory with `.gpr` files, `switches.gpr`, `build.sh`, `wasm/` (build script, runtime shims, check script), `tools/`, and `web/` (index.html, JS modules, data, `.wasm`). |
| Language | Plain Ada 2012 compiled to WASM via the same runtime approach as the model repo. |
| GNAT switches | `-gnat2012 -gnata -gnato -gnatwa -gnatwe -gnaty -g`: warnings are errors. Zero warnings, fixed in code, no pragma-based suppression. |
| Build sha in UI | The build script writes the short git sha and version into a generated Ada spec and into `web/` at build time; the title screen and a corner label show it. |
| Playable link | `https://raw.githack.com/RobertBoettcherSF/<repo>/<sha>/web/index.html`, commit-pinned. Each update message posts the new link. |
| F9 debug report | F9 collects a JSON document and downloads it (or writes it to the virtual store if download is blocked). Contents: version and sha, seed, RNG state, tick, age, time scale, all global variables, every per-cell array (run-length encoded to keep size sane), species table, city list, engines, events, graph ring buffers, energy points, command log (last 200), last 50 warnings, state digest, user agent and viewport. Importing the same JSON in a test harness must reproduce the digest. |
| Tests | Native smoke executable that runs checks and returns non-zero on failure; an engine-check that prints digests for fixed seeds; unit-style checks for each model with a readable report (see section 15 for calibration tests); a WASM check script run under Node. Add tests where the output is informative (response curves, determinism, cost table, evolution table), not for trivial getters. |
| Assets | Our own placeholder art and a generated tileset (as in the model repo). No imported art. |
| Language and labels | English names and labels everywhere, internal too. |
| Screenshots and footage | Stay internal; never committed. |

---

## 15. Black-box testing against the reference

### 15.1 Principles

- We observe the reference as a player would, on screen, and record numbers
  and trends in our own notes. We do not disassemble, decompile, patch, read
  its program files, or extract its assets or tables. Whether to read
  emulator memory counters (rather than the screen only) is an open question
  (question 10); the default is the screen only.
- Recorded raw observations (screenshots, video) stay private on the box and
  in Robert's computer. Only our derived numbers, in our own notation, may
  enter the repository.
- We compare qualitative direction first (sign and order of magnitude),
  then rough time constants. We do not chase exact replication.

### 15.2 Method

1. A written protocol per experiment: starting scenario or random seed,
   steps, units to read, number of repeats.
2. Use fixed, repeatable starts (the scripted scenarios) and the pause
   control; step a fixed number of in-game time units.
3. Read values from the graphs, the history series, the gas mix, the info
   panel, and map colours.
4. Log to a CSV with columns: experiment, run, step, observed variable,
   value, notes.
5. Run the same protocol in our build with a scripted driver (a headless
   command list) and compare against a tolerance band stored with the
   experiment. Because the reference has hidden randomness, use at least
   five repeats and compare ranges.

### 15.3 Experiment catalogue

| Id | Experiment | What we measure | Pass criterion (draft **[D]**) |
|---|---|---|---|
| E1 | CO2 step: add the CO2 engine on a cool planet | Air temperature and plant growth over 100 ticks | Same sign; rise within 0.5x to 2x of the observed size |
| E2 | Oxygen engine on the hot-planet scenario | CO2 share, O2 share, temperature | Falling CO2, rising O2, falling temperature |
| E3 | Solar input sweep (min, mid, max) | Equilibrium temperature | Monotonic; min freezes |
| E4 | Cloud reflectivity and surface reflectivity sweeps | Equilibrium temperature | Both lower temperature when raised |
| E5 | Greenhouse slider sweep | Equilibrium temperature | Monotonic rise |
| E6 | Ice meteor on a dry cold planet vs a hot planet | Vapour, rain, temperature | Cold: oceans appear; hot: temperature rises |
| E7 | Heat-transfer slider | Pole-equator temperature gap | Gap shrinks as the slider rises |
| E8 | Biome grid: place biomes over a temperature by rain grid | Survival after N ticks | Same table as 6.1 |
| E9 | Life class placement costs | Energy after placing each item | Matches table 6.2 exactly |
| E10 | Cost table: panels, tools, events | Energy deltas | Matches section 8 and 9 exactly |
| E11 | Catalyst on one species, 40 trials | Fraction advancing | 1/3 within binomial 95% interval |
| E12 | Mass extinction triggers: dust, low O2, cold | Species count over time | Same triggers fire |
| E13 | Fire: raise O2 above threshold | Time to first fire; effect on O2 | Fires appear; O2 falls |
| E14 | Storm trigger on warm vs cold sea | Success, rain gain | Storms only form over warm water |
| E15 | Earthquake direction | Land shift direction | Land moves per chosen direction |
| E16 | War vs fuel and ethics share | War rate | War rises with low ethics and fuel stress |
| E17 | Science slider vs time to next age | Age advance time | Higher science is faster; too early gives instability |
| E18 | Dynamics of the albedo-regulation scenario | Dark/light flower share and temperature | Temperature stays in a band while the sun brightens |
| E19 | Time limit scenarios | Years to win with a standard script | Goal reachable in time with the scripted approach |
| E20 | Graph series list | The 15 history series | Identify the unknown 15th |

### 15.4 Deliverable

A private "calibration book" (table of observations) and, in the repo, a
`tests/calibration` folder with our own generated expected ranges and a runner
that reports pass/fail per experiment with the numbers in a readable table.

---

## 16. Build list

Each item is small, buildable and testable on its own, in dependency order.
Items do not start before Robert's Go.

| # | Title | Goal | Acceptance check |
|---|---|---|---|
| 1 | Repo skeleton | Create the public MIT repo with the Megacorp-style layout, build scripts, licence and notice, empty Ada project, empty page | `./build.sh` finishes with zero warnings; `bin/` smoke program exits 0; page loads over HTTP |
| 2 | Version and sha stamping | Generate version and sha into Ada and the page | Page and native `--version` show the same sha; changing a commit changes both |
| 3 | WASM build | Compile the Ada core to WASM and call it from JS | `node wasm/check.mjs` passes; page shows a value computed by the module |
| 4 | Grid core and state digest | Cell record, grid array, deterministic PRNG, state digest | `--engine-check` prints identical digests for seed 42 on native and WASM |
| 5 | Empty map render | Draw the grid as a coloured map in the browser from exported state | A 128x64 test pattern shows; resize works; screenshot check by eye |
| 6 | Map layers framework | Layer enum, palette per layer, layer menu | Switching layers recolours the map; all 11 layers selectable (placeholders ok) |
| 7 | Scroll, zoom and detail view | Detail rectangle on overview; scroll; inset | Cursor to edge scrolls; overview rectangle moves with it |
| 8 | Time, speed and tick loop | Clock, time scales, pause and speeds, age display | Age advances N years per tick; pause stops it; unit test of tick lengths |
| 9 | Debug report (F9) | JSON export of full state | F9 downloads valid JSON; re-import reproduces the digest (test) |
| 10 | Energy points and command log | Player budget, cost table, status strip | Cost table test matches section 8 and 9; budget cannot go below zero |
| 11 | Terrain generator | Random heights, sea level, ocean fraction | Same seed gives same map; ocean fraction within 1% of target; elevation layer shows it |
| 12 | Raise/lower land tool | Edit tool with cost | Elevation changes by one step; cost 50 deducted; undo-free |
| 13 | Inspect tool and info panel | Cell details | Panel shows all cell fields; cost 5 |
| 14 | Parameter panel UI | Generic slider panel with open cost and cancel | Opening charges 100; cancel keeps values; values appear in F9 |
| 15 | Geosphere: flow field and drift | Plate motion | Land moves; continents wrap; digest changes predictably; drift layer shows arrows |
| 16 | Geosphere: volcanism, erosion, meteors | Terrain evolution | Event counts follow slider; erosion lowers peaks; volcano adds elevation |
| 17 | Sea level and water volume | Flooding and shallows | Adding water raises sea level and flips cells; conserved volume test |
| 18 | Atmosphere gas pools | Gas amounts, pressure, gas mix graph | Initial compositions match section 5.1; graph shows trends |
| 19 | Energy balance and temperature | Insolation, albedo, greenhouse | E3, E4, E5 sweeps monotonic in the unit test; temperature layer works |
| 20 | Ocean heat, evaporation, currents | Sea temperature, vapour, currents layer | Sea lags air; warm sea raises vapour; currents layer shows loops |
| 21 | Clouds, rain and winds | Rainfall and air-current layers | Rain concentrates near warm sea and windward slopes; rain layer works |
| 22 | Ice and feedback | Snow and ice albedo | Cooling run grows ice and cools further (test) |
| 23 | Atmosphere panel wiring | Sliders drive model | E7 passes; panel lock flag works |
| 24 | Biome model | Auto biome from climate; placement tool | Table 6.1 test over a temperature by rain grid; cost 50 |
| 25 | Plant mass and gas exchange | Plant growth and CO2/O2 | Planted world draws down CO2 and raises O2; plants layer |
| 26 | Life classes and species table | 15 x 16 table, placement tool and costs | Cost test matches table 6.2; placed class appears on the animals layer |
| 27 | Habitat, growth and spread | Populations per cell | Classes live only where allowed; population grows then saturates |
| 28 | Mutation and class changes | Table 6.3 and advance rate | Statistical test shows jumps only inside allowed ranges; no reversal |
| 29 | Extinction pressure | Dust, low O2, cold | Each trigger lowers species counts in a test; recovery possible |
| 30 | Shallow-water limit | Marine stall | Marine evolution stops without shelves, resumes with them |
| 31 | Events engine | Event objects, layer, triggers | Each of seven events works with cost 50; events layer shows them |
| 32 | Disaster effects | Quake, storm, tidal wave, fire, meteor | Effects match 9.1 in scripted tests |
| 33 | Engines | Six engines plus ice meteor | Each changes its variable in the expected direction; persistent until destroyed |
| 34 | Graphs and history | Four mixes and 15-series history | All series populate; ring buffers in F9; four shown at once |
| 35 | Civilisation: cities and ages | Placement, growth, density tiers | Seven costs match; cannot place future ages; colours change |
| 36 | Energy production and allocation | Five sources, five sinks, panel | Slider changes alter report values; panel opens for 100 |
| 37 | Science, food, plague | City dynamics | Higher science is faster to the next age; plague spreads |
| 38 | War, pollution, radiation | Hazards | Unit tests for war probability drivers; radiation decays; pollution event fires |
| 39 | Fossil and nuclear fuel stocks | Storage and use | Stock rises in evolution and falls in civilisation; shortage raises war |
| 40 | Scale transitions | Triggers between four scales | Each trigger checked by scripted run; scale switches tick length |
| 41 | Evolution catalyst | 1 in 3 advance | 3000-trial test within binomial band; cost 2500 |
| 42 | Scenario framework | Loader, locks, goals, time limits, unlock chain | Load all ten; panel lock masks correct; goal check works on scripted end states |
| 43 | Scenario content (batch 1) | Water world, early animal era, random planet | Each starts as described and is winnable by script |
| 44 | Scenario content (batch 2) | Mars, Venus, ice planet, desert planet | Scripted winning runs complete inside 200 or 500 years |
| 45 | Scenario content (batch 3) | Present-day Earth, Future Earth, albedo-regulation world | Scripted runs reach their goals; albedo world holds a stable temperature band |
| 46 | Migration project | End state | Project completes; success screen |
| 47 | Globe view | Rotating sphere | Rotation steerable; same layer as overview |
| 48 | Save and load | Local save slots with versioning | Save then load reproduces the digest; older version migrates |
| 49 | Advisor, difficulty modes and tutorial | Hints, four difficulty modes, first-run tips | Difficulty values per section 10.1; hints appear on trigger conditions |
| 50 | Black-box calibration pass | Run E1 to E20 and tune | Calibration runner shows pass for all experiments or documented deviations |
| 51 | Polish and release | Sound, accessibility, performance, readme | Frame time under budget on a mid phone; README, link and changelog posted |

---

## 17. Open questions for Robert

1. **Title.** Chosen: Biosphere Forge. It is original and does not
   include any original-product names.
2. **Grid size.** Is 128 x 64 fine, or should we aim for a size that matches
   what we observe in the reference?
3. **Scope of first playable.** Which build items make the first public link?
   Suggested: items 1 to 14 for a map toy; items 1 to 30 for the first
   climate-and-life version; scenarios later.
4. **Biosphere panel.** The source gives five sliders. May I check by
   observation whether the reference has more?
5. **History series.** The manual says 15 series but names 14. May I look it up
   by observation?
6. **Difficulty table.** Difficult and Normal both start at 2000. Is that
   right, or should hard be lower (for example 1000)?
7. **Energy regeneration.** The manual gives no formula; accept my default or
   have me measure it?
8. **Scenario unlock chain.** Keep the strict order, or leave all scenarios
   open from the start in a browser game?
9. **Hidden bonus caches.** Do we want them, and what should each one do (our
   own design)?
10. **Observation depth.** May the black-box work read emulator memory
    counters (for example a temperature value) or screen only? Reading values
    from emulator RAM is not disassembly but it comes close to the line.
11. **Reference grid and tick length.** Should we calibrate real-time speed
    (ticks per second per speed level) against the reference or pick our own?
12. **Mobile.** Is a phone-friendly touch layout a requirement for the first
    release?
13. **Sound.** Original music and effects now, or silent until later?
14. **Multi-species civilisation.** The source implies mostly one civilised
    species; should we allow several at once?
15. **Where does the calibration book live?** Private notes on the box, or a
    private repo?
