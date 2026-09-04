# Super Tanks — Complete Guide

> Markdown adaptation of the Steam Community guide **“Super Tanks - Complete Guide”** by ₦Ɇ₲₳₦ and collaborators.  
> Mod creator: **Everice**  
> Game: **Left 4 Dead 2**  
> Source: https://steamcommunity.com/sharedfiles/filedetails/?id=3426565363  
> Original guide posted: 13 February 2025  
> Original guide updated: 19 November 2025

---

## Overview

- The mod is built around **VSLib**.
- It is intended for **local-host** and **dedicated-server** play.
- It can work on custom campaigns, but very complex maps may have stability or visual issues.
- Particle/texture add-ons are optional, though some tank effects may be missing without them.
- Tank-heavy custom maps can become unstable if too many special tanks spawn.
- Four tank classes are used, ordered from weaker to stronger:
  1. Common
  2. Variant
  3. Overlord
  4. Hidden
- Stronger classes take priority over weaker classes during spawn selection.

---

# Configuration

## File location

After launching the game and hosting a local session once, the mod creates its configuration files under:

```text
Steam\steamapps\common\Left 4 Dead 2\left4dead2\ems\evericemod\super_tanks
```

Configuration changes may take around **10 seconds** to be picked up by the script.

---

## `general_setting.txt`

Main global settings.

| Setting | Purpose |
|---|---|
| `Disable_All_Powers` | Globally enables/disables tank powers. |
| `Godmode` | Gives player godmode against most damage sources. |
| `Godmode_Bots` | Gives bots godmode against most damage sources. |
| `Hidden_Tank_Chance` | Percentage chance for a Hidden-class tank. |
| `Hidden_Tank_Enable` | Enables/disables Hidden-class tanks. |
| `Hidden_Tank_Health` | Base health used for Hidden tanks. |
| `Hidden_Tank_Health_Multiply` | Extra health multiplier for Hidden tanks. |
| `Hidden_Tank_Limit` | Maximum Hidden tanks active at once. |
| `Hidden_Tank_Variant_Chance` | Chance for a Hidden variant. |
| `No_Hidden_Tank_After_Restart_Times` | Prevents Hidden tanks for a number of chapter restarts. |
| `Overlord_Tank_Limit` | Maximum Overlord tanks active at once. |
| `Tank_Health_Bar` | Shows/hides the tank health bar. |
| `Tank_Rewards_Type` | Controls the health-item reward dropped after a tank dies. |
| `Tank_Spawn_Notify` | Controls the amount of spawn information printed in chat. |
| `Tank_Spawner` | Can spawn a tank near the saferoom if none has been encountered. |
| `Spawn_Custom_Tanks_Only` | Restricts spawning to custom tanks. |
| `Number_Custom_Tank_File` | Number of custom tank files read from the custom-tank folder. |
| `Spawn_Both_Tanks` | Allows both built-in and custom tanks. |
| `Spawn_Mod_Tanks_Only` | Restricts spawning to built-in mod tanks. |

### `Tank_Rewards_Type`

| Value | Result |
|---:|---|
| `0` | Disabled |
| `1` | Medkits / Defibrillators |
| `2` | Pills / Adrenaline / Defibrillators |
| `3` | Random set |

### `Tank_Spawn_Notify`

| Value | Chat output |
|---:|---|
| `0` | Nothing |
| `1` | Tank name |
| `2` | Tank name + class |
| `3` | Tank name + class + fire status |

---

## `tank_setting.txt`

Base settings used by the built-in super tanks.

| Setting | Purpose |
|---|---|
| `Base_Damage` | Damage as a percentage of normal Tank damage. |
| `Base_Health` | Base Tank health. |
| `Difficulty_Appearance` | Limits spawning to selected difficulties. |
| `Enable` | Enables/disables a tank. |
| `Finale_Only` | Restricts the tank to finales. |
| `Fire_Immune` | Controls fire immunity. |
| `Health_Multiply` | Multiplies the tank's health. |
| `Overlord_Chance` | Percentage chance to use the Overlord version. |
| `Overlord_Base_Health` | Base health for Overlord versions. |
| `Variant_Chance` | Percentage chance to use the Variant version. |
| `Variant_Fire_Immune` | Controls fire immunity for the Variant version. |

### Difficulty values

| Value | Difficulty |
|---:|---|
| `1` | Easy |
| `2` | Normal |
| `3` | Advanced |
| `4` | Expert |
| `5` | All difficulties |

Multiple difficulties can be combined with `|`, for example:

```text
1|2|3
3|4
```

---

## `tank_power_setting.txt`

Contains the detailed settings for each tank power. The guide generally recommends the defaults unless you specifically want to rebalance an ability.

---

## `custom_tanks` folder

Custom tank definitions are stored here.

Important rules:

- Keep individual custom-tank files below roughly **12 KB**.
- Increase `Number_Custom_Tank_File` when splitting tanks across multiple files.
- Every tank block must use a unique block name.
- Avoid spaces in identifiers; underscores can be used instead.
- Use a valid tank class:
  - `common`
  - `variant`
  - `overlord`

### Custom tank fields

| Field | Purpose |
|---|---|
| `Tank_Name` | Display name. Use underscores instead of spaces. |
| `Enable` | Enables/disables the custom tank. |
| `Tank_Class` | `common`, `variant`, or `overlord`. |
| `Base_Health` | Base health. |
| `Base_Damage` | Base damage percentage. |
| `Glow_Color` | RGB glow color. |
| `Skin_Color` | RGB skin tint. |
| `Skin_Alpha` | Transparency from `0` to `255`. |
| `Glow_Type` | Determines whether glow is visible through entities/walls. |
| `Glow_Flashing` | Enables a fast pulsing glow. |
| `Fire_Immune` | Fire immunity. |
| `Variant_Fire_Immune` | Variant fire immunity. |
| `Powers` | Comma-separated ability list. |
| `Difficulty_Appearance` | Difficulty restriction. |
| `Finale_Only` | Finale-only restriction. |

### Glow types

| Value | Behaviour |
|---:|---|
| `0` | Glow disabled |
| `1` | No through-wall visibility |
| `2` | Visible through entities, not solid walls |
| `3` | Visible through everything |

### Available powers

```text
Acid
Admin
Alchemist
Binder
Black_Hole
Bloodlust
Boomer
Death
Earthquake
Enrage
Explosive
Fire
Freezing
Illusion
Immortal
Injury
Lightning
Mech
Meteor
Necromancer
Phantom
Poison
Police
Reflect
Shield
Spawner
Steelweaver
Swift
Thief
Trickster
Wind
```

A power may also specify a class suffix, for example:

```text
Acid_Common
Swift_Variant
Fire_Overlord
```

Using too many powers on one custom tank can make the game unstable.

---

# Recommended Settings

The original guide recommends keeping most defaults and only changing values that you specifically understand.

Important notes:

- Some tanks intentionally lack certain settings.
- Some tanks do not yet have an Overlord version.
- Keep `Overlord_Chance = 0` for tanks that currently lack an Overlord implementation.
- Power settings can usually remain at their defaults.

---

# Common Super Tanks

Common tanks are the standard special Tank class and are generally the easiest of the four classes.

## Shield Tank
Uses a protective shield. Damage the shield first; it can regenerate after being broken.

## Swift Tank
Extremely fast movement. Ranged attacks are safer.

## Illusion Tank
Can gain sudden high-speed movement while taking damage and may dodge shots during that movement.

## Black Hole Tank
Creates a gravity effect that pulls nearby entities toward its center.

## Boomer Tank
Produces repeated Boomer-like explosions while being damaged and can cover survivors in bile.

## Lightning Tank
Uses close-range electrical attacks and can apply lightning effects on hit.

## Death Tank
Very slow but extremely lethal. Its melee damage scales into near-immediate death on higher difficulties.

## Fire Tank
Burns nearby entities and is naturally resistant to fire.

## Spawner Tank
Periodically summons special infected and can direct nearby infected toward survivors.

## Injury Tank
Converts nearby survivors' permanent health into temporary health.

## Explosive Tank
Creates explosions around itself and adds an explosive effect to attacks.

## Earthquake Tank
Creates damaging earthquake effects around itself.

## Bloodlust Tank
Heals while dealing damage, regenerates over time, and becomes faster as its health falls.

## Alchemist Tank
Uses random elemental/status attacks such as fire, wind, poison, disarm, and freezing effects.

## Meteor Tank
Calls down meteor attacks around survivors.

## Reflector Tank
Periodically activates a reflection effect that returns incoming damage.

## Immortal Tank
Cannot be killed normally and instead expires after a time limit; successful hits can extend that time.

## Acid Tank
Creates damaging acid around itself.

## Freezing Tank
Slows nearby survivors.

## Necromancer Tank
Empowers infected around it. Killed infected may transform, and affected special infected can gain extra durability.

## Mech Tank
Uses lasers, aerial attacks, turrets, and high-force melee knockback.

## Trickster Tank
Can interfere with survivor weapons and periodically gain speed or healing.

## Admin Tank
Uses harmful admin-style effects against survivors.

## Phantom Tank
Difficult to see and can apply a persistent bleeding-type effect.

## Enrage Tank
Gets faster and more damaging as its health decreases.

## Wind Tank
Creates wind orbs that push survivors and can scatter flames.

## Steelweaver Tank
Surrounds itself with blades and can throw groups of blades forward.

## Thief Tank
Can steal or knock items out of survivor inventories.

## Binder Tank
Links itself to a nearby survivor; attacking the tank while the link is active can hurt the marked survivor instead.

## Poison Tank
Applies stackable poison damage and can cause nearby allies to take secondary poison damage.

## Police Tank
Spawns armored infected, uses a flashbang effect, and can “arrest” incapacitated survivors.

---

# Variant Super Tanks

Default Variant chance is around **30%**. Variant tanks are stronger versions or evolutions of Common tanks.

## Fortress Tank
High damage resistance.  
**Subtype:** Shield Tank

## Shift Tank
Teleports between survivors and has extremely fast rock hits.  
**Subtype:** Swift Tank

## Singularity Tank
Pulls nearby survivors and infected directly toward itself.  
**Subtype:** Black Hole Tank

## Corrupted Tank
Uses ranged bile attacks and applies bile through punches/rocks.  
**Subtype:** Boomer Tank

## Thunderstorm Tank
Uses stronger area lightning attacks.  
**Subtype:** Lightning Tank

## Void Tank
A more lethal Death Tank whose attacks can immediately kill survivors.  
**Subtype:** Death Tank

## Hellfire Tank
Fire-immune, burns the area around it, and can regenerate through fire.  
**Subtype:** Fire Tank

## General Tank
Spawns larger groups of special infected and sends them toward survivors.  
**Subtype:** Spawner Tank

## Nuke Tank
Uses extremely powerful explosive attacks and dangerous large-area detonations.  
**Subtype:** Explosive Tank

## Doomsday Tank
Creates large meteor storms and oversized meteor impacts.  
**Subtype:** Meteor Tank

## Rupture Tank
Creates repeated tremor waves that damage and stagger survivors.  
**Subtype:** Earthquake Tank

## Elementalist Tank
Expanded Alchemist form with elemental novas and reaction mechanics involving fire, lightning, and wind.  
**Subtype:** Alchemist Tank

## Infectious Tank
Creates a large infection cloud that damages survivors and converts health into temporary health.  
**Subtype:** Injury Tank

## Bloodhunger Tank
Regenerates continuously, drains nearby health, and moves faster than normal.  
**Subtype:** Bloodlust Tank

## Samsara Tank
Uses multiple health bars and gains extra damage as it progresses through them.  
**Subtype:** Immortal Tank

## Hydrofrost Tank
Powerful freezing/water-based version that slows, extinguishes fire, knocks survivors back, and creates freezing zones.  
**Subtype:** Freezing Tank

## Corrosive Tank
Creates larger acid pools that can also slow affected survivors.  
**Subtype:** Acid Tank

## Delusion Tank
Creates multiple illusions and moves at extreme speed.  
**Subtype:** Illusion Tank

## Disarm Tank
Strongly counters primary weapons while taking extra damage from secondary weapons.  
**Subtype:** Reflector Tank

## Legion Tank
Expanded Mech form with lasers, orbital strikes, aerial bombardment, and self-extinguishing behaviour.  
**Subtype:** Mech Tank

## Jester Tank
Creates clown infected, disrupts inventories, changes weapons, and can fake death.  
**Subtype:** Trickster Tank

## Shaman Tank
Summons hordes and curses infected so their deaths can trigger dangerous effects.  
**Subtype:** Necromancer Tank

## Abusive Tank
A more dangerous version of Admin Tank with stronger admin-style attacks.  
**Subtype:** Admin Tank

## Wraith Tank
Almost invisible, briefly reveals itself after attacking, ignores fire, and can force black-and-white status.  
**Subtype:** Phantom Tank

## Berserker Tank
Starts extremely fast and becomes progressively tougher and more dangerous as the battle continues.  
**Subtype:** Enrage Tank

## Tempest Tank
Uses multiple wind orbs and stronger area knockback.  
**Subtype:** Wind Tank

## Steelforge Tank
Continuously throws blades and can create blade-rain attacks.  
**Subtype:** Steelweaver Tank

## Purloiner Tank
Can steal nearly an entire survivor inventory or knock all items away with a rock hit.  
**Subtype:** Thief Tank

## Linker Tank
Marks multiple survivors, reduces incoming damage, and can distribute survivor damage across linked targets.  
**Subtype:** Binder Tank

## Venomous Tank
Uses rotating poison orbs plus stronger direct poison attacks.  
**Subtype:** Poison Tank

## SWAT Tank
Stronger Police Tank that repeatedly spawns armored infected and uses flashbangs at health thresholds.  
**Subtype:** Police Tank

---

# Overlord Super Tanks

Default Overlord chance is around **10%**.

Overlords are the strongest normal evolutions of specific tank families and are **always fire-immune**.

## Inferno Tank
Absorbs fire and can regenerate from it.  
**Subtypes:** Fire Tank → Hellfire Tank

## Thunderwrath Tank
Uses large lightning strikes, electrical attacks, and electric fields created by rocks.  
**Subtypes:** Lightning Tank → Thunderstorm Tank

## Voidwalker Tank
Frequently teleports around survivors and leaves electrical effects behind.  
**Subtypes:** Swift Tank → Shift Tank

## Soulrender Tank
Uses death orbs, strong pull effects, black-and-white status, and extremely high percentage-based damage.  
**Subtypes:** Death Tank → Void Tank

## Cataclysm Tank
Uses multiple bile explosions, bile-inflicting attacks, and stronger summoned Boomers.  
**Subtypes:** Boomer Tank → Corrupted Tank

## Aegisbreaker Tank
Uses a very durable shield and grants large defensive bonuses to nearby special infected.  
**Subtypes:** Shield Tank → Fortress Tank

## Eventhorizon Tank
Creates black holes through both its body and thrown rocks; especially dangerous near cliffs.  
**Subtypes:** Black Hole Tank → Singularity Tank

## Annihilator Tank
Uses frequent, large-scale explosions and highly destructive explosive rock attacks.  
**Subtypes:** Explosive Tank → Nuke Tank

## Gravecaller Tank
Summons hordes and empowers infected with death-triggered effects and transformations.  
**Subtypes:** Necromancer Tank → Shaman Tank

## Armageddon Tank
Maintains a near-continuous meteor storm and can create very large chain meteor events.  
**Subtypes:** Meteor Tank → Doomsday Tank

## Eternaldread Tank
Its immortality timer can be extended whenever it takes damage, making unnecessary attacks counterproductive.  
**Subtypes:** Immortal Tank → Samsara Tank

## Frostreaper Tank
Massively slows/freeze-locks nearby entities, extinguishes fire, and releases a strong water blast when killed.  
**Subtypes:** Freezing Tank → Hydrofrost Tank

## Broodlord Tank
Rapidly produces special infected, armored infected, and zombie hordes; summoned special infected are fire-resistant.  
**Subtypes:** Spawner Tank → General Tank

## Atherion Tank
Uses heavy aerial/orbital attacks, several laser types, toxic missiles, and has built-in damage resistance.  
**Subtypes:** Mech Tank → Legion Tank

## Mirrorbane Tank
Uses a reflective shield that returns damage and is best broken with secondary weapons.  
**Subtypes:** Reflector Tank → Disarm Tank

---

# Hidden Super Tanks

Hidden tanks have a very low default spawn chance and are the strongest class in the mod.

## Authority Tank
Combines many abilities from Common and Variant tanks and cycles through them rapidly.

## Arcana Tank
Variant of Authority Tank. It shifts between powerful forms based on Overlord-style abilities and can be dramatically more dangerous depending on its active form.

---

# Custom Super Tank Suggestions

The guide provides several example concept tanks using up to three powers each.

## Sorcerer Tank

- Class: Common
- Skin: Green
- Glow: Disabled
- Fire immune: Yes
- Powers:
  - `Alchemist_Variant`
  - `Necromancer`
  - `Binder`

## Blaze Tank

- Class: Variant
- Skin: Orange/red
- Glow: Disabled
- Fire immune: Yes
- Powers:
  - `Illusion_Common`
  - `Fire`
  - `Meteor`

## Destroyer Tank

- Class: Variant
- Skin: Cyan/blue
- Glow: Disabled
- Fire immune: Yes
- Powers:
  - `Earthquake`
  - `Explosive`
  - `Lightning`

## Spectre Tank

- Class: Common
- Skin: White
- Glow: Disabled
- Fire immune: Yes
- Powers:
  - `Phantom`
  - `Shield`
  - `Wind_Variant`

## Abyssal Tank

- Class: Common
- Skin: Dark gray
- Glow: Disabled
- Fire immune: Yes
- Powers:
  - `Death_Variant`
  - `Black_Hole`
  - `Reflector`

---

# Community / Support

The original guide also points readers to:

- An idea/recommendation page for proposing new tanks and settings.
- A bug-report page for reporting mod problems.

For the current links and latest changes, use the Steam guide linked at the top of this document.

---

## Notes

This Markdown file is a structured, condensed adaptation of the Steam guide rather than a verbatim mirror. It preserves the guide's major configuration concepts, tank hierarchy, tank names, relationships, and custom-tank examples while keeping the document easier to maintain in Markdown.
