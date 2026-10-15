// ============================================================================
// Crazy Boomer - Type Database
// Version 3.1.0
// 75 Boomer-specific types. Names/abilities belong only to CrazyBoomer.
// Future CrazySI modules must define their own names and mechanics.
// ============================================================================

if (!("CrazyBoomer" in getroottable()))
    throw "CrazyBoomer main must load before crazy_boomer_types";

::CrazyBoomer.DefineType <- function(id, name, tier, hp, speed, scale, color, vomit, aura, death, power, desc)
{
    ::CrazyBoomer.Types[id] <-
    {
        id = id,
        name = name,
        tier = tier,
        hp = hp,
        speed = speed,
        scale = scale,
        color = color,
        vomit = vomit,
        aura = aura,
        death = death,
        power = power,
        desc = desc
    };
};

// ============================= COMMON 1-15 ==============================
::CrazyBoomer.DefineType(1,  "Acid Gut",       "Common",  70, 1.05, 1.00, [120,255,70,255],  "acid",   "none",    "none",    1.00, "Bile causes corrosive damage over time.");
::CrazyBoomer.DefineType(2,  "Sticky Gut",     "Common",  75, 1.00, 1.00, [190,255,80,255],  "slow",   "none",    "none",    1.00, "Bile heavily slows the victim.");
::CrazyBoomer.DefineType(3,  "Leech Gut",      "Common",  85, 1.00, 1.00, [180,40,70,255],   "leech",  "none",    "none",    1.00, "Biling survivors restores Boomer health.");
::CrazyBoomer.DefineType(4,  "Panic Gut",      "Common",  70, 1.02, 1.00, [255,170,50,255],  "panic",  "none",    "none",    1.00, "Successful bile can trigger a panic event.");
::CrazyBoomer.DefineType(5,  "Hopper Gut",     "Common",  70, 1.12, 0.96, [80,255,120,255],  "none",   "hop",     "none",    1.00, "Periodically performs violent hops.");
::CrazyBoomer.DefineType(6,  "Sprint Gut",     "Common",  70, 1.18, 0.96, [255,110,80,255],  "boost",  "none",    "none",    1.00, "Vomit grants a short speed burst.");
::CrazyBoomer.DefineType(7,  "Thick Gut",      "Common", 170, 0.90, 1.13, [110,120,130,255], "none",   "none",    "none",    1.00, "High health and heavier body.");
::CrazyBoomer.DefineType(8,  "Regen Gut",      "Common", 110, 0.98, 1.04, [80,220,150,255],  "none",   "regen",   "none",    1.00, "Regenerates health while alive.");
::CrazyBoomer.DefineType(9,  "Phantom Gut",    "Common",  75, 1.12, 0.98, [170,120,255,110], "none",   "phase",   "none",    1.00, "Periodically fades and accelerates.");
::CrazyBoomer.DefineType(10, "Repulsor Gut",   "Common",  90, 1.00, 1.03, [70,180,255,255],  "none",   "push",    "none",    1.00, "Emits a short knockback pulse.");
::CrazyBoomer.DefineType(11, "Gravity Gut",    "Common",  90, 0.98, 1.05, [115,75,180,255],  "none",   "pull",    "none",    1.00, "Pulls nearby survivors toward itself.");
::CrazyBoomer.DefineType(12, "Shock Gut",      "Common",  80, 1.05, 1.00, [70,170,255,255],  "shock",  "none",    "none",    1.00, "Bile hits shock and launch the victim.");
::CrazyBoomer.DefineType(13, "Burning Gut",    "Common",  85, 1.02, 1.00, [255,80,25,255],   "burn",   "none",    "none",    1.00, "Bile inflicts burning damage ticks.");
::CrazyBoomer.DefineType(14, "Toxic Gut",      "Common",  85, 1.00, 1.00, [80,210,40,255],   "poison", "none",    "none",    1.00, "Bile inflicts a longer poison effect.");
::CrazyBoomer.DefineType(15, "Bile Rain",      "Common",  75, 1.04, 1.00, [210,255,80,255],  "area",   "none",    "none",    1.00, "A bile hit splashes secondary effects nearby.");

// =============================== RARE 16-30 ==============================
::CrazyBoomer.DefineType(16, "Acid Burst",     "Rare",   100, 1.02, 1.04, [110,255,50,255],  "acid",   "none",    "acid",    1.15, "Corrosive bile plus a toxic death burst.");
::CrazyBoomer.DefineType(17, "Fire Burst",     "Rare",   105, 1.02, 1.04, [255,70,20,255],   "burn",   "none",    "fire",    1.15, "Burning bile and fiery death blast.");
::CrazyBoomer.DefineType(18, "Shock Burst",    "Rare",   110, 1.04, 1.04, [60,150,255,255],  "shock",  "none",    "shock",   1.15, "Electric bile and a death shockwave.");
::CrazyBoomer.DefineType(19, "Gravity Burst",  "Rare",   115, 0.98, 1.08, [105,60,170,255],  "pull",   "none",    "gravity", 1.15, "Bile pulls targets; death creates a gravity burst.");
::CrazyBoomer.DefineType(20, "Panic Burst",    "Rare",   105, 1.02, 1.04, [255,145,30,255],  "panic",  "none",    "panic",   1.15, "Bile and death can call the horde.");
::CrazyBoomer.DefineType(21, "Toxic Aura",     "Rare",   120, 0.98, 1.08, [70,190,35,255],   "poison", "toxic",   "none",    1.20, "Poisons survivors who stay too close.");
::CrazyBoomer.DefineType(22, "Frost Aura",     "Rare",   115, 0.98, 1.07, [100,220,255,255], "slow",   "frost",   "none",    1.20, "Nearby survivors are repeatedly slowed.");
::CrazyBoomer.DefineType(23, "Static Aura",    "Rare",   120, 1.00, 1.06, [75,145,255,255],  "shock",  "shock",   "none",    1.20, "Electric pulses punish nearby survivors.");
::CrazyBoomer.DefineType(24, "Vampire Gut",    "Rare",   135, 1.00, 1.05, [150,25,50,255],   "leech",  "regen",   "none",    1.25, "Combines life steal and regeneration.");
::CrazyBoomer.DefineType(25, "Berserker Gut",  "Rare",   120, 1.08, 1.02, [255,30,150,255],  "boost",  "berserk", "none",    1.25, "Cycles into frenzied speed and jumping.");
::CrazyBoomer.DefineType(26, "Ghost Gut",      "Rare",    95, 1.18, 0.96, [185,150,255,75],  "boost",  "phase",   "none",    1.25, "Fast translucent phase bursts.");
::CrazyBoomer.DefineType(27, "Juggernaut Gut", "Rare",   260, 0.78, 1.28, [95,100,110,255],  "shock",  "push",    "blast",   1.30, "Huge body with repulsion and a heavy death blast.");
::CrazyBoomer.DefineType(28, "Snare Bile",     "Rare",   115, 1.02, 1.02, [175,230,60,255],  "slow",   "pull",    "none",    1.30, "Slows biled targets while gravity drags them back.");
::CrazyBoomer.DefineType(29, "Plague Gut",     "Rare",   125, 1.00, 1.05, [70,165,20,255],   "poison", "toxic",   "toxic",   1.30, "Poison bile, poison aura and toxic death cloud.");
::CrazyBoomer.DefineType(30, "Bile Reactor",   "Rare",   135, 1.00, 1.07, [80,245,170,255],  "boost",  "reactor", "blast",   1.35, "Builds charge and releases periodic reactor pulses.");

// ================================ SR 31-40 ===============================
::CrazyBoomer.DefineType(31, "Corrosive King", "SR",     180, 1.02, 1.10, [90,255,30,255],   "acid",   "toxic",   "acid",    1.50, "High-grade corrosive bile and toxic pressure.");
::CrazyBoomer.DefineType(32, "Inferno Gut",    "SR",     190, 1.02, 1.10, [255,55,15,255],   "burn",   "toxic",   "fire",    1.50, "Heat aura, burning bile and an inferno death burst.");
::CrazyBoomer.DefineType(33, "Tempest Gut",    "SR",     185, 1.08, 1.08, [45,120,255,255],  "shock",  "shock",   "shock",   1.50, "Repeated electric knockback from bile, aura and death.");
::CrazyBoomer.DefineType(34, "Singularity Gut","SR",     195, 0.96, 1.12, [90,35,150,255],   "pull",   "pull",    "gravity", 1.55, "Constant gravity control around the Boomer.");
::CrazyBoomer.DefineType(35, "Black Plague",   "SR",     200, 1.00, 1.10, [45,90,25,255],    "combo",  "toxic",   "toxic",   1.55, "Bile applies poison, slow and disruption.");
::CrazyBoomer.DefineType(36, "Overload Gut",   "SR",     190, 1.05, 1.08, [255,80,210,255],  "boost",  "reactor", "shock",   1.55, "Charges into stronger pulses before exploding.");
::CrazyBoomer.DefineType(37, "Pulse Gut",      "SR",     185, 1.04, 1.06, [80,210,255,255],  "shock",  "pulse",   "shock",   1.55, "Alternates repulsion and gravity pulses.");
::CrazyBoomer.DefineType(38, "Meteor Gut",     "SR",     200, 1.04, 1.10, [255,115,20,255],  "burn",   "meteor",  "blast",   1.60, "Performs explosive leaps with impact-like pulses.");
::CrazyBoomer.DefineType(39, "Blood Bile",     "SR",     220, 1.06, 1.08, [180,20,35,255],   "leech",  "berserk", "blast",   1.60, "Life steal feeds a violent berserk cycle.");
::CrazyBoomer.DefineType(40, "Mirror Gut",     "SR",     190, 1.04, 1.06, [210,210,255,180], "mirror", "mirror",  "blast",   1.60, "Copies a random bile and aura ability each spawn.");

// =============================== SSR 41-50 ===============================
::CrazyBoomer.DefineType(41, "Doom Bile",      "SSR",    260, 1.06, 1.12, [95,140,20,255],   "combo",  "frost",   "toxic",   1.80, "Devastating bile combines slow, poison and impact.");
::CrazyBoomer.DefineType(42, "Cataclysm Gut",  "SSR",    300, 1.02, 1.18, [255,90,30,255],   "panic",  "reactor", "mega",    1.90, "Reactor pulses culminate in a catastrophic death blast.");
::CrazyBoomer.DefineType(43, "Phantom Lord",   "SSR",    240, 1.24, 1.02, [160,100,255,65],  "boost",  "phase",   "shock",   1.85, "High-speed phasing with a shock death burst.");
::CrazyBoomer.DefineType(44, "Gravity Lord",   "SSR",    300, 0.98, 1.18, [75,30,140,255],   "pull",   "pull",    "mega",    1.95, "Powerful gravity field and catastrophic collapse.");
::CrazyBoomer.DefineType(45, "Toxic Lord",     "SSR",    290, 1.00, 1.15, [55,155,15,255],   "poison", "toxic",   "mega",    1.95, "Extreme toxin damage at every range.");
::CrazyBoomer.DefineType(46, "Thunder Lord",   "SSR",    280, 1.08, 1.12, [35,100,255,255],  "shock",  "shock",   "mega",    2.00, "Heavy electric pulses and lethal knockback.");
::CrazyBoomer.DefineType(47, "Inferno Lord",   "SSR",    290, 1.06, 1.14, [255,40,5,255],    "burn",   "toxic",   "mega",    2.00, "Extreme burning bile with a catastrophic fire burst.");
::CrazyBoomer.DefineType(48, "Apocalypse Gut", "SSR",    320, 1.05, 1.18, [255,120,0,255],   "panic",  "pulse",   "mega",    2.10, "Panic, alternating force pulses and massive death damage.");
::CrazyBoomer.DefineType(49, "Abyss Gut",      "SSR",    320, 1.02, 1.18, [30,20,55,255],    "combo",  "pull",    "void",    2.10, "Dark bile and a violent collapsing void on death.");
::CrazyBoomer.DefineType(50, "Omega Boomer",   "SSR",    380, 1.12, 1.22, [255,215,55,255],  "combo",  "combo",   "mega",    2.20, "Top SSR hybrid with multiple active abilities.");

// =============================== SSS 51-55 ===============================
::CrazyBoomer.DefineType(51, "Leviathan SSS",  "SSS",    650, 0.92, 1.42, [35,120,175,255],  "pull",   "combo",   "mega",    2.55, "Massive regenerating gravity boss with brutal pulses.");
::CrazyBoomer.DefineType(52, "Plagueborn SSS", "SSS",    580, 1.04, 1.28, [60,130,10,255],   "combo",  "toxic",   "mega",    2.60, "Boss plague aura with extreme bile damage over time.");
::CrazyBoomer.DefineType(53, "Stormcore SSS",  "SSS",    560, 1.16, 1.24, [25,80,255,255],   "shock",  "meteor",  "mega",    2.65, "Lightning boss that leaps and releases repeated shockwaves.");
::CrazyBoomer.DefineType(54, "Hellbelly SSS",  "SSS",    620, 1.08, 1.30, [255,25,0,255],    "burn",   "combo",   "mega",    2.70, "Infernal boss with burning bile, aura damage and huge blast.");
::CrazyBoomer.DefineType(55, "Void Emperor SSS","SSS",   700, 1.12, 1.34, [60,0,95,210],     "combo",  "combo",   "void",    2.85, "Final boss: phase, gravity, toxin, regeneration and void collapse.");

// ============================ VARIANT 56-65 =============================
::CrazyBoomer.DefineType(56, "Chain Bile",       "Variant", 210, 1.08, 1.08, [70,160,255,255],  "chainshock", "none",        "shock",   1.65, "Bile arcs electricity into nearby survivors.");
::CrazyBoomer.DefineType(57, "Echo Bile",        "Variant", 205, 1.06, 1.06, [170,110,255,220], "echo",       "pulse",       "none",    1.65, "A successful bile hit echoes damage twice after impact.");
::CrazyBoomer.DefineType(58, "Blood Siphon",     "Variant", 235, 1.02, 1.10, [175,20,45,255],   "leech",      "drain",       "toxic",   1.70, "Drains nearby survivors to restore its own health.");
::CrazyBoomer.DefineType(59, "Blink Gut",        "Variant", 190, 1.16, 0.98, [150,90,255,150],  "pull",       "warp",        "blast",   1.70, "Periodically blinks toward a living survivor.");
::CrazyBoomer.DefineType(60, "Kamikaze Gut",     "Variant", 250, 1.18, 1.08, [255,65,20,255],   "boost",      "countdown",   "mega",    1.80, "Builds speed and pressure before a catastrophic death burst.");
::CrazyBoomer.DefineType(61, "Parasite Bile",    "Variant", 220, 1.04, 1.06, [85,180,20,255],   "parasite",   "toxic",       "toxic",   1.75, "Bile infects a survivor with an escalating parasite DOT.");
::CrazyBoomer.DefineType(62, "Quake Gut",        "Variant", 260, 0.98, 1.16, [125,95,70,255],   "shock",      "quake",       "gravity", 1.80, "Ground-shock pulses launch survivors upward.");
::CrazyBoomer.DefineType(63, "Cyclone Gut",      "Variant", 230, 1.08, 1.08, [80,210,230,255],  "pull",       "cyclone",     "shock",   1.80, "Alternates violent suction and repulsion waves.");
::CrazyBoomer.DefineType(64, "Gravecaller",      "Variant", 240, 1.02, 1.10, [85,95,70,255],    "panic",      "necro",       "panic",   1.85, "Calls hordes while spreading a corpse-plague aura.");
::CrazyBoomer.DefineType(65, "Corruptor Gut",    "Variant", 245, 1.06, 1.10, [145,40,175,255],  "corrupt",    "toxic",       "void",    1.90, "Corrupt bile mixes poison, slow and unstable force.");

// ============================ OVERLOAD 66-70 ============================
::CrazyBoomer.DefineType(66, "Chain Reactor",    "Overload", 330, 1.08, 1.16, [40,135,255,255],  "chainshock", "reactor",     "mega",    2.15, "Chain lightning feeds an overloaded pulse reactor.");
::CrazyBoomer.DefineType(67, "Time Eater",       "Overload", 320, 1.04, 1.14, [110,210,255,220], "timestop",   "frost",       "gravity", 2.15, "Bile nearly freezes victims while its aura distorts movement.");
::CrazyBoomer.DefineType(68, "Bile Beacon",      "Overload", 315, 1.06, 1.13, [220,245,70,255],  "beacon",     "pulse",       "panic",   2.20, "Marks a victim as a damaging bile beacon for nearby survivors.");
::CrazyBoomer.DefineType(69, "Siphon Lord",      "Overload", 360, 1.02, 1.18, [145,10,35,255],   "leech",      "drain",       "blast",   2.25, "Aggressive life drain continuously feeds a durable body.");
::CrazyBoomer.DefineType(70, "Rift Walker",      "Overload", 340, 1.18, 1.08, [90,20,155,190],   "corrupt",    "warp",        "void",    2.30, "Blinks through the fight and collapses into a void rift.");

// ============================= HIDDEN 71-75 =============================
::CrazyBoomer.DefineType(71, "Chaos Apostle",    "Hidden", 470, 1.12, 1.20, [255,80,220,220],  "chaos",      "chaos",       "mega",    2.50, "Randomly changes its bile and aura ability every activation.");
::CrazyBoomer.DefineType(72, "Pestilence Crown", "Hidden", 500, 1.06, 1.22, [65,120,5,255],    "parasite",   "necro",       "toxic",   2.55, "Escalating infection, plague aura and repeated panic pressure.");
::CrazyBoomer.DefineType(73, "Thunder Maw",      "Hidden", 480, 1.14, 1.18, [20,90,255,255],   "chainshock", "cyclone",     "shock",   2.60, "Chain lightning inside a rotating storm-force field.");
::CrazyBoomer.DefineType(74, "Event Horizon",    "Hidden", 530, 0.98, 1.28, [35,5,65,230],     "timestop",   "singularity", "void",    2.70, "Slows time and repeatedly collapses survivors toward its core.");
::CrazyBoomer.DefineType(75, "Chaos Emperor",    "Hidden", 600, 1.14, 1.26, [255,205,35,235],  "chaos",      "chaos",       "void",    2.85, "Hidden apex Boomer with randomized bile, aura and void collapse.");

// ================== SUPERTANK-INSPIRED BOOMERS #76-83 ==================
// Original 75 types untouched; no extra Tank entities.
::CrazyBoomer.DefineType(76, "Shield Belly",      "Rare",    145,0.99,1.08,[85,210,255,255],"slow",   "shield",   "blast",1.25,"A breakable protective shell absorbs incoming shots.");
::CrazyBoomer.DefineType(77, "Reflector Gut",     "SR",      205,1.05,1.10,[95,155,245,255],"shock",  "reflect",  "shock",1.55,"Reflects limited shot damage in short windows.");
::CrazyBoomer.DefineType(78, "Alchemist Bile",   "SR",      190,1.04,1.08,[140,220,65,255],"alchemy","toxic",    "fire", 1.60,"Bile casts switch between elemental effects.");
::CrazyBoomer.DefineType(79, "Wither Belly",     "SSR",     310,0.99,1.14,[95,115,45,255], "wither", "drain",    "toxic",1.95,"Withering bile applies poison and heavy slow.");
::CrazyBoomer.DefineType(80, "Bloodlust Belly",  "Variant", 255,1.12,1.10,[195,30,65,255], "leech",  "bloodlust","blast",1.85,"Regenerates and accelerates when injured.");
::CrazyBoomer.DefineType(81, "Meteor Caller",    "Overload",350,1.05,1.17,[255,90,20,255], "burn",   "skyfall",  "fire", 2.30,"Delayed burning strikes near visible survivors.");
::CrazyBoomer.DefineType(82, "Fortress Emperor", "Hidden",  610,0.97,1.27,[100,190,255,255],"combo","fortress", "mega", 2.80,"Shield and reflection phases with a final blast.");
::CrazyBoomer.DefineType(83, "Horde Caller",     "Rare",    145,1.06,1.04,[235,225,60,255],"panic",  "rally",    "panic",1.25,"Calls Director hordes on a shared cooldown.");

::CrazyBoomer.TypesReady <- (::CrazyBoomer.Types.len() == 83);
printl("[Crazy Boomer] Type database ready: " + ::CrazyBoomer.Types.len() + "/83");
