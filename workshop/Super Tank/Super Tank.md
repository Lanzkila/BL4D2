## Configuration Files and Mod Settings (Part 1)

<details>
<summary><strong>General Information</strong></summary>


- In order to create the location of these files on your computer, you need to start the game and create a session on local server once. Then the location where these files are will be as follows.
  **Steam \ steamapps \ common \ Left 4 Dead 2 \ left4dead2 \ ems \ evericemod \ super\_tanks**

- **For old users of this mod:** You can remove old super tanks folder **(supertanks** that is in ems folder as it's no longer use.

- The settings have **10 seconds delay** before load into the script to take effect. Which means, if you change any setting, it will take around 10 seconds before script applies the changes you made in setting files.

- These settings can also be changed **during the game**. But these settings can only be changed in their specific files and cannot be changed in **console**.

- The explanation of each of these settings can be found in this section of the guide.

- The detailed descriptions for every super tank can be found in the other sections of the guide. But every single one of them was descripted with their default values. Which means, if you see numeric values such as; %70, 15, 15.2, or a sentence that defines a numeric existence, this means all of those values can be changed.

- **Recommended settings** for 2 files were also added.

- There are 4 classes of super tanks from the weakest to the strongest **(Common - Variant - Overlord - Hidden)**

- A stronger class has priority over a weaker class while spawning one.

</details>

<details>
<summary><strong>general_setting.txt</strong></summary>

  - This file contains **general settings**.


    \#You can add your comments above here by starting a line with the sign '#'  Disable\_All\_Powers = 0 Godmode = 0 Godmode\_Bots = 0 Hidden\_Tank\_Chance = 1 Hidden\_Tank\_Enable = 1 Hidden\_Tank\_Health = 4000 Hidden\_Tank\_Health\_Multiply = 0 Hidden\_Tank\_Limit = 1 Hidden\_Tank\_Variant\_Chance = 30 No\_Hidden\_Tank\_After\_Restart\_Times = 2 Overlord\_Tank\_Limit = 2 Tank\_Health\_Bar = 0 Tank\_Rewards\_Type = 0 Tank\_Spawn\_Notify = 2 Tank\_Spawner = 0 Spawn\_Custom\_Tanks\_Only = false Number\_Custom\_Tank\_File = 1 Spawn\_Both\_Tanks = false Spawn\_Mod\_Tanks\_Only = true



    - **Disable\_All\_Powers:** Set it 1 to disable tank powers. Set it 0 to enable.


    - **Godmode:** Set it 1 to immune to all damage from most of damage sources. Set it 0 to disable this feature.


    - **Godmode\_Bots:** Set it 1 to immune to all damage from most of damage sources. Set it 0 to disable this feature.


    - **Hidden\_Tank\_Chance:** Chance to spawn hidden class tank in percent (10 -> %10).


    - **Hidden\_Tank\_Enable:** Set it 1 to enable hidden class tank. Set it 0 to disable.


    - **Hidden\_Tank\_Health:** Set health for hidden class tanks. Leave it at 4000 to use default game value.


    - **Hidden\_Tank\_Health\_Multiply:** Hidden Tanks' health multiplies by this value (Hidden\_Tank\_Health x Hidden\_Tank\_Health\_Multiply). Example: 4000 x 0.1 = 4400.


    - **Hidden\_Tank\_Limit:** Value of how many hidden class tanks can be spawned at a time. Keep in mind that this class is the hardest class. Also spawning too many could crash the game.


    - **Hidden\_Tank\_Variant\_Chance:** Variant chance for hidden tank class in percent (30 -> %30).


    - **No\_Hidden\_Tank\_After\_Restart\_Times:** Prevent hidden class tank from spawning after restarting a chapter.


    - **Overlord\_Tank\_Limit:** Value of how many overlord class tanks can be spawned at a time. Keep in mind that spawning too many overlord class tanks could crash the game.


    - **Tank\_Health\_Bar:** Set it 1 to show tank's health bar when attacking it. Set it 0 to hide the health bar.


    - **Tank\_Rewards\_Type:** Value of which health item pack will be droped when tank is dead.

      - 0 = Disable

      - 1 = Med Kits/Defibs

      - 2 = Pills/Adrenalines/Defibs

      - 3 = Random Set


    - **Tank\_Spawn\_Notify:** Set it one of the values below to configure which informations will appear on chat when a super tank spawns.

      - 0 = Show nothing.

      - 1 = Show only tank's name.

      - 2 = Show tank's name + tank's class.

      - 3 = Show tank's name + tank's class + tank's fire status.


    - **Tank\_Spawner:** Set it 1 to enable tank spawn around the saferoom if haven't encountered any tank. Set it to 0 to disable.


    - **Spawn\_Custom\_Tanks\_Only:** Set it to 'true' to enable only custom tanks. Set it to 'false' to disable this feature.


    - **Number\_Custom\_Tank\_File:** Set it a numeric value to define how many custom tank files (txt files) there should be under the 'custom\_tanks' folder.


    - **Spawn\_Both\_Tanks:** Set it to 'true' to enable both mod and custom tanks. Set it to 'false' to disable this feature.


    - **Spawn\_Mod\_Tanks\_Only:** Set it to 'true' to enable only mod tanks. Set it to 'false' to disable this feature.

</details>

<details>
<summary><strong>tank_setting.txt</strong></summary>

  - This file contains **base (common) settings**.

  - Every super tank has the same settings inside their block '{ }'. But some super tanks don't have specific settings on purpose.


    \#You can add your comments above here by starting a line with the sign '#'  Base\_Damage = 100 Base\_Health = 4000 Difficulty\_Appearance = 5 Enable = true Finale\_Only = false Fire\_Immune = false Health\_Multiply = 0 Overlord\_Chance = 5 Overlord\_Base\_Health = 4000 Variant\_Chance = 30 Variant\_Fire\_Immune = false



    - **Base\_Damage:** Tank's damage in percent. This means tank will do a certain percent of the original damage (40 -> %40).


    - **Base\_Health:** Tank's health. Set it 4000 to use the original health.


    - **Difficulty\_Appearance:** Allow tank to be spawned on specific difficulties.

      - 5 = All Difficulties

      - 4 = Expert

      - 3 = Advanced

      - 2 = Normal

      - 1 = Easy

      - 1|2|3 = Easy, Normal, Advanced

      - 3|4 = Advanced, Expert


    - **Enable:** Enable or disable tank from spawning. Set it 'true' and 'false' only.


    - **Finale\_Only:** Allow tank only to be spawned on a campaign's finale. Set it 'true' and 'false' only.


    - **Fire\_Immune:** Enable or disable fire immunity on tank. Set it 'true' and 'false' only.


    - **Health\_Multiply:** Multiplies tank's health (1.0 -> %100 more hp)


    - **Overlord\_Chance:** Chance to spawn overlord class tank in percent (10 -> %10).


    - **Overlord\_Base\_Health:** Set health for overlord class tanks. Leave it at 4000 to use default game value.


    - **Variant\_Chance:** Chance to spawn variant class tank in percent (30 -> %30).


    - **Variant\_Fire\_Immune:** Enable or disable fire immunity on tank's variant. Set it 'true' and 'false' only.

</details>

---

## Configuration Files and Mod Settings (Part 2)

<details>
<summary><strong>tank_power_setting.txt</strong></summary>

  - This file contains **power settings** of super tanks.

  - Every power has different settings inside their block '{ }'.

  - There are so many power settings in this file. But default settings are good to use. If you want to make any changes in specific settings the title of a setting is good enough to explain what it is used for.

</details>

<details>
<summary><strong>custom_tanks (Folder)</strong></summary>

  - This folder contains **custom tank files.**

  - You can add, remove and edit your custom tanks using these files.

  - You need to make sure the file size doesn't reach **12kb** or the file will not load.

  - It is recommended to use another custom tank file if the size reaches 12kb. You can change the number of custom tank files by editing **'Number\_Custom\_Tank\_File'** value inside **general\_settings.txt**.

  - This is how one of these files must be. Every tank block must be named differently. If you have 3 custom tanks, then the block names for all 3 tanks can be like this: **Tank\_001, Tank\_002, Tank\_003**. It is not important how you name it. But you need to make sure there are no empty space characters between words such as **'Tank 1' or 'Tank 001'**. And every custom tank must have the values below.



    \#You can add your comments above here by starting a line with the sign '#'  Tank\_001 = { 	Tank\_Name = Custom\_Tank 	Enable = true 	Tank\_Class = common 	Base\_Health = 4000 	Base\_Damage = 100 	Glow\_Color = r255,g255,b255 	Skin\_Color = r255,g255,b255         Skin\_Alpha = 255 	Glow\_Type = 3 	Glow\_Flashing = false 	Fire\_Immune = false 	Variant\_Fire\_Immune = false 	Powers = Fire,Acid 	Difficulty\_Appearance = 5 	Finale\_Only = false }



    - **Tank\_Name:** Set a name for your custom super tank. Do not use an empty space character while setting it. (**Custom Tank** is wrong. **Custom\_Tank** is correct.) The script will replace "\_" with space automatically.


    - **Enable:** Enable or disable tank from spawning. Set it 'true' and 'false' only.


    - **Tank\_Class:** Set a class for your custom super tank.

      - common = Common abilities for the powers of your custom super tank.

      - variant = Variant abilities for the powers of your custom super tank.

      - overlord = Overlord abilities for the powers of your custom super tank.


    - **Base\_Health:** Tank's health. Set it 4000 to use the original health.


    - **Base\_Damage:** Tank's damage in percent. This means tank will do a certain percent of the original damage (40 -> %40).


    - **Glow\_Color:** Define a color in RGB format to set in which color your custom super tank will be highlighted. Example: (r140,g75,b211)


    - **Skin\_Color:** Define a color in RGB format to set in which color your custom super tank's skin color will be. Example: (r50,g205,b47)


    - **Skin\_Alpha:** Set your custom super tank's transparency. It can be minimum 0 and maximum 255. (0 -> Full Transparency, 255 -> No Transparency)


    - **Glow\_Type:** Define how glow will be like.

      - 0 = Disable glow effect.

      - 1 = See through nothing.

      - 2 = See through only entities (survivors, infected, special infected) but not objects or walls.

      - 3 = See through everything.


    - **Glow\_Flashing:** Enable or disable glow flashing (fast pulsing). Set it 'true' and 'false' only.


    - **Fire\_Immune:** Enable or disable fire immunity on tank. Set it 'true' and 'false' only. If you set 'Tank\_Class' to 'overlord', your super tank will be immune to fire no matter whether this setting is true or false.


    - **Variant\_Fire\_Immune:** Enable or disable fire immunity on tank's variant. Set it 'true' and 'false' only. If you set 'Tank\_Class' to 'overlord', your super tank will be immune to fire no matter whether this setting is true or false.


    - **Powers:** You can set which powers your custom super tanks will have. You need to be specific while making this. You can use those powers as many as you like using comma(,) to separate each power like in these examples below.


      - Powers: Acid,Swift,Fire **(All powers will be based on 'Tank\_Class'.)**

      - Powers: Acid\_Common,Swift\_Variant,Fire\_Overlord **(All powers will be based on each power class that you specify after a power's name like in this example.)**

      - Powers: Acid,Swift\_Variant,Fire **(Only 'Swift' power will be it's variant power. The other powers that you specify will be based on 'Tank\_Class' if you don't specify a power class for those powers.)**

      **Be careful** using too many powers in one tank may crash the game.
      **Available Powers:** Acid, Admin, Alchemist, Binder, Black\_Hole, Bloodlust, Boomer, Death, Earthquake, Enrage, Explosive, Fire, Freezing, Illusion, Immortal, Injury, Lightning, Mech, Meteor, Necromancer, Phantom, Poison, Police, Reflect, Shield, Spawner, Steelweaver, Swift, Thief, Trickster, Wind.


    - **Difficulty\_Appearance:** Allow tank to be spawned on specific difficulties.

      - 5 = All Difficulties

      - 4 = Expert

      - 3 = Advanced

      - 2 = Normal

      - 1 = Easy

      - 1|2|3 = Easy, Normal, Advanced

      - 3|4 = Advanced, Expert


    - **Finale\_Only:** Allow tank only to be spawned on a campaign's finale. Set it 'true' and 'false' only.

</details>

---

## Recommended Mod Settings

<details>
<summary><strong>General Information</strong></summary>


- I personally think these are the best settings for veteran players who look forward for a challenge and the full super tanks experience.

- These are my settings for each mod file.

- Before you customize your settings, it is recommended to visit the first two sections of this guide to get a full information of how the mod works.

</details>

<details>
<summary><strong>general_setting.txt</strong></summary>


  \#You can add your comments above here by starting a line with the sign '#'  Disable\_All\_Powers = 0 Godmode = 0 Godmode\_Bots = 0 Hidden\_Tank\_Chance = 1 Hidden\_Tank\_Enable = 1 Hidden\_Tank\_Health = 4000 Hidden\_Tank\_Health\_Multiply = 0.0 Hidden\_Tank\_Limit = 1 Hidden\_Tank\_Variant\_Chance = 30 No\_Hidden\_Tank\_After\_Restart\_Times = 2 Overlord\_Tank\_Limit = 2 Tank\_Health\_Bar = 0 Tank\_Rewards\_Type = 0 Tank\_Spawn\_Notify = 2 Tank\_Spawner = 0 Spawn\_Custom\_Tanks\_Only = false Number\_Custom\_Tank\_File = 1 Spawn\_Both\_Tanks = false Spawn\_Mod\_Tanks\_Only = true

</details>

<details>
<summary><strong>tank_setting.txt</strong></summary>

  - Since there are so many tanks in this file, i'll only share a copy of one. I personally use same values for all tanks in this file.

  - Before you change these settings, there are a few very important things you should know. I never touched these settings: ''Base\_Health'', ''Difficulty\_Appearance'', ''Enable'', ''Finale\_Only'', ''Fire\_Immune'', ''Health\_Multiply'', ''Overlord\_Base\_Health'', ''Variant\_Fire\_Immune''. These settings can be used as their default values. When you copy-paste, only take reference the other settings instead of these.

  - But be very careful. Some tanks don't have specific settings. For example, ''Death Tank'' does not have ''Base\_Damage'' setting. Or ''Fire Tank'' does not have ''Fire\_Immune'' setting. Before you copy-paste, make sure you don't make that mistake.

  - Another warning: Some tanks don't have their overlord versions yet. So their ''Overlord\_Chance'' settings are set to 0. It is best to keep it 0 for those tanks to prevent bugs.
  * \#You can add your comments above here by starting a line with the sign '#'  Base\_Damage = 100 Base\_Health = 4000 Difficulty\_Appearance = 5 Enable = true Finale\_Only = false Fire\_Immune = false Health\_Multiply = 0 Overlord\_Chance = 5 Overlord\_Base\_Health = 4000 Variant\_Chance = 30 Variant\_Fire\_Immune = false

</details>

<details>
<summary><strong>tank_power_setting.txt</strong></summary>

  - Power settings can be used as their default values. There is no need for a change. This is totally optional. But it is up to you. You can change every single value.

</details>

## Common Super Tanks (Part 1)

> Common class super tanks are standard super tanks.
>
> They are usually easy to deal with.

<details>
<summary><strong>Shield Tank</strong></summary>

* Protects itself with a shield against incoming attacks.

* Shoot the shield to break it.

* Once the shield is broken, the tank becomes vulnerable to damage, but it will generate a new shield after 10 seconds.

* Close-range shotgun attacks are recommended.

</details>

<details>
<summary><strong>Swift Tank</strong></summary>

* Moves very quickly.

* Molotov and ranged attacks are recommended.

</details>

<details>
<summary><strong>Illusion Tank</strong></summary>

* Has a chance to move very quickly when taking damage.

* During this illusion movement, it can dodge bullets.

* To minimize damage, it is recommended that everyone attack from different heights if possible. If not, it is recommended that everyone should engage in melee combat at the same time.

</details>

<details>
<summary><strong>Black Hole Tank</strong></summary>

* Creates a black hole on it's location at intervals, pulling everyone including special infected and itself toward the center of the black hole.

* It is very dangerous depending on where it appears.

* It is recommended to attack from a distance whenever possible.

</details>

<details>
<summary><strong>Boomer Tank</strong></summary>

* Explodes upon taking damage, just like a Boomer. But continues to do so until it's dead.

* If it damages a survivor, it covers them in vomit.

* To avoid vomit effects, molotov and ranged attacks are recommended.

</details>

<details>
<summary><strong>Lightning Tank</strong></summary>

* Can launch small lightning attacks on anyone nearby.

* Also applies this effect when hitting a target.

* Any type of attack is recommended, as long as you don’t get too close.

</details>

<details>
<summary><strong>Death Tank</strong></summary>

* The slowest moving tank of all, but as it's name tells, it brings certain death.

* On Easy difficulty, it incapacitates survivors in two hits.

* On Normal difficulty, it incapacitates in one hit.

* On Advanced and Expert difficulties, it kills in a single blow.

* It is easy to kill, but depending on when or where it appears. It can be extremely dangerous.

* If there is a large horde of zombies and this tank appears, it could mean the end for the entire team.

* It is recommended to always attack from a distance.

</details>

<details>
<summary><strong>Fire Tank</strong></summary>

* Burns everything and everyone in it's vicinity.

* It is resistant to fire and takes no damage from it.

* Any type of attack is recommended as long as you don’t get too close.

</details>

<details>
<summary><strong>Spawner Tank</strong></summary>

* Randomly spawns special infected at certain intervals.

* Directs nearby zombies toward a random survivor.

* Any attack is recommended as long as you don’t fight alone.

</details>

<details>
<summary><strong>Injury Tank</strong></summary>

* Turns the health of everyone nearby into temporary health, spreading a disease.

* When it lands a direct hit, the damage taken is also converted into temporary health.

* It is recommended to attack from a certain distance using any weapon.

</details>

<details>
<summary><strong>Explosive Tank</strong></summary>

* Causes moderate explosions in it's surroundings.

* It's attacks apply a minor explosive effect to targets.

* Any attack is recommended.

</details>

<details>
<summary><strong>Earthquake Tank</strong></summary>

* Causes an earthquake, dealing damage to everyone nearby.

* Any attack is recommended.

</details>

<details>
<summary><strong>Bloodlust Tank</strong></summary>

* Heals a portion of it's health when dealing damage.

* It passively restores a certain amount of health at intervals.

* The lower it's health, the more enraged it becomes, increasing it's speed.

* Molotovs and ranged attacks are recommended.

</details>

<details>
<summary><strong>Alchemist Tank</strong></summary>

* Can randomly apply special elemental attacks, such as fire, wind, poison, weapon disarm, or freezing effects.

* Molotovs, high-ground attacks, or shotguns are recommended.

</details>

<details>
<summary><strong>Meteor Tank</strong></summary>

* Calls down meteor showers on survivors at intervals.

* It is recommended never to stop moving while attacking.

</details>

<details>
<summary><strong>Reflector Tank</strong></summary>

* Uses a reflective shield at intervals that bounces back incoming damage to attackers.

* Any attack is recommended when the reflective shield is inactive.

</details>

<details>
<summary><strong>Immortal Tank</strong></summary>

* Cannot be damaged.

* It dies automatically after a set amount of time.

* The time it takes to die depends on its current health capacity.

* Each hit it lands extends it's lifespan by 3 seconds.

* It is recommended to keep running away.

</details>

<details>
<summary><strong>Acid Tank</strong></summary>

* Creates acid to damage nearby survivors.

* Any type of attack is recommended as long as you don’t get too close.

</details>

<details>
<summary><strong>Freezing Tank</strong></summary>

* Slows down nearby survivors.

* Ranged attacks are recommended.

</details>

---

## Common Super Tanks (Part 2)

<details>
<summary><strong>Necromancer Tank</strong></summary>

* Affects all infected within a certain radius.

* If the infected under it's effect are killed, they may turn into witches with half the normal health and 30% of their default damage.

* If a large horde is present, killing zombies can result in a dangerous number of witches.

* Special infected affected by this tank gain 50% extra health.

* If you die while downed by this tank, you respawn as a random special infected.

* If no horde is present, it acts like a normal tank.

* If a large horde is nearby, it is recommended to throw a bile bomb far away and isolate the tank before engaging.

* If nobody has a bile bomb, it is recommended to stay away from killed zombies and focus on the tank or the fight may spiral out of control.

</details>

<details>
<summary><strong>Mech Tank</strong></summary>

* Uses aerial attacks.

* Fires laser beams at everything nearby.

* Periodically creates a laser turret that deals damage to a target within medium range.

* Punches with extreme force, launching targets far away, possibly causing instant death.

* Molotovs and ranged attacks are recommended.

</details>

<details>
<summary><strong>Trickster Tank</strong></summary>

* When taking damage, it can randomly swap the attacker's primary weapon (along with it's ammo) with another weapon. **(Editor Note: What an absolute piece of sh*t)**

* Periodically gains temporary speed or heals itself for a random amount between 0.3% and 25% of its max health or fails to do either.

* Molotovs and melee attacks are recommended.

</details>

<details>
<summary><strong>Admin Tank</strong></summary>

* Acts like an admin, using illegal administrator commands to harm survivors.

* Any attack is recommended as long as you don’t fight alone.

</details>

<details>
<summary><strong>Phantom Tank</strong></summary>

* It is hard to see this tank.

* Causes permanent bleeding on targets, dealing 1 damage every 1.5 seconds.

* Bleeding continues until the target has 1 HP left.

* Bleeding can only be stopped with a medkit.

* Molotovs and medium-range attacks are recommended.

</details>

<details>
<summary><strong>Enrage Tank</strong></summary>

* The damage it deals and it's speed increase as it's health drops in 20% intervals.

* Molotov and ranged attacks are recommended.

</details>

<details>
<summary><strong>Wind Tank</strong></summary>

* Creates two wind orbs that push survivors away upon contact.

* Disperses molotov flames in different directions.

* Ranged attacks are recommended.

</details>

<details>
<summary><strong>Steelweaver Tank</strong></summary>

* Surrounds itself with rotating swords, damaging anything nearby.

* Periodically throws a group of blades in the direction it’s facing.

* Any attack except melee is recommended.

</details>

<details>
<summary><strong>Thief Tank</strong></summary>

* Steals a random item (except secondary weapons) when punching a target. Stolen items cannot be recovered.

* Throws a rock that knocks an item out of the target’s inventory, but these items can be picked back up.

* Since it can steal items by punching, it is recommended to stay at a distance when attacking.

</details>

<details>
<summary><strong>Binder Tank</strong></summary>

* Marks the nearest survivor within a certain radius.

* While marked, the survivor takes damage whenever the tank is hit.

* If a survivor is marked, the tank takes no damage.

* If the marked survivor is downed or killed, the mark disappears and transfers to another nearby survivor.

* Since damage to the tank is greatly reduced while someone is marked, it is recommended to attack from a distance.

</details>

<details>
<summary><strong>Poison Tank</strong></summary>

* Poisons targets upon impact, causing 1 HP loss per second for 5 seconds.

* If a poisoned target is hit again, the poison’s duration increases by 5 seconds, up to a maximum of 15 seconds.

* Nearby survivors also take 1 HP damage per second for 4 seconds if near a poisoned ally, but the poison does not spread further.

* It is recommended to attack this tank without making physical contact.

</details>

<details>
<summary><strong>Police Tank</strong></summary>

* Spawns 4 to 6 armored infected upon appearing.

* At 50% health, throws a flashbang grenade, blinding survivors for 5 seconds.

* Downed survivors are "arrested" and become trapped in place.

* A downed survivor cannot be rescued until the tank or the survivor dies.

* Any attack is recommended.

</details>

## Variant Super Tanks (Part 1)

> Default spawn chance for variant super tanks is %30.
>
> These are tougher enemies than common super tanks.

<details>
<summary><strong>Fortress Tank</strong></summary>

* Reduces all damage taken by 70%, except for fire damage.

* Molotovs and medium-range attacks are recommended.

* **Subtype:** Shield Tank (Common).

</details>

<details>
<summary><strong>Shift Tank</strong></summary>

* Teleports to different survivors at intervals.

* Rocks thrown by this tank hit it's target instantly.

* Staying in constant motion while attacking is recommended.

* **Subtype:** Swift Tank (Common).

</details>

<details>
<summary><strong>Singularity Tank</strong></summary>

* Pulls all nearby survivors and special infected towards itself.

* Ranged attacks are recommended. If that’s not possible, it is recommended everyone should attack in melee at the same time.

* **Subtype:** Black Hole Tank (Common).

</details>

<details>
<summary><strong>Corrupted Tank</strong></summary>

* Vomits a long-range bile attack at intervals, making survivors and special infected a target for zombies.

* Punches and rock throws also cause vomit effects.

* Molotovs and high-ground attacks are recommended.

* **Subtype:** Boomer Tank (Common).

</details>

<details>
<summary><strong>Thunderstorm Tank</strong></summary>

* Launches powerful electric attacks.

* Strikes a large area with lightning.

* Molotovs and medium-range attacks are recommended.

* **Subtype:** Lightning Tank (Common).

</details>

<details>
<summary><strong>Void Tank</strong></summary>

* Kills instantly, regardless of difficulty level.

* Slightly faster than Death Tank.

* Survivors killed by this tank cannot be revived; their bodies disappear into the void.

* Molotov and long-range attacks are recommended.

* **Subtype:** Death Tank (Common).

</details>

<details>
<summary><strong>Hellfire Tank</strong></summary>

* It is immune to fire.

* Burns everything in it's surroundings.

* Periodically regenerates health using fire energy.

* Ranged attacks are recommended.

* **Subtype:** Fire Tank (Common).

</details>

<details>
<summary><strong>General Tank</strong></summary>

* Periodically spawns large groups of special infected and directs them towards survivors.

* Molotovs and long-range attacks are recommended.

* **Subtype:** Spawner Tank (Common).

</details>

<details>
<summary><strong>Nuke Tank</strong></summary>

* Punches and rock throws cause explosions on impact.

* Triggers massive explosions in it's surroundings, capable of instantly killing nearby survivors. So never get close to the tank.

* Shooting this tank may cause it to create an enormous explosion.

* Molotovs and ranged attacks are recommended.

* **Subtype:** Explosive Tank (Common).

</details>

<details>
<summary><strong>Doomsday Tank</strong></summary>

* Creates meteor storms.

* Covers large areas with meteor impacts.

* Rocks thrown by this tank bring giant meteors from the sky.

* The closer you are to the impact site, the more damage you take.

* Molotovs and very long-range attacks are recommended.

* **Subtype:** Meteor Tank (Common).

</details>

<details>
<summary><strong>Rupture Tank</strong></summary>

* Constantly sends 3 tremor waves that move unpredictably. These waves deal small damage and stumble survivors.

* It's earthquake attack also stumble survivors.

* Molotovs and high-ground or long-range attacks are recommended.

* **Subtype:** Earthquake Tank (Common).

</details>

<details>
<summary><strong>Elementalist Tank</strong></summary>

* Uses elemental attacks including: fire nova, lightning nova, wind blast, water blasts that disarm weapons.

### Elemental Attacks

* **Fire Nova:** Sends out fire balls in 360°. This fire applies burn status ailment to survivors that come in contact.

* **Lightning Nova:** Sends out lightning in 360°. These lightnings apply shock status to survivors in contact.

* **Wind Blast:** Sends out wind in 360°. Wind blast will increase both burn and shock stacks.

### Element Reactions

* **Explosion:** When survivors have either fire or shock stack then get opposite status ailment (except wind). For example: If survivors have shock and get burn status, this will trigger explosion reaction.

* **Burning:** If burn stack reaches a certain value, survivors will get burn damage overtime until burn stack is out.

* **Shock:** If shock stack reaches a certain value, survivors will get shocked. Shocked survivors will randomly stop moving or move very hard or drop the holding item. This reaction is continuous until shock stack reaches to 0.

* Molotovs and long-ranged attacks are recommended.

* **Subtype:** Alchemist Tank (Common).

</details>

<details>
<summary><strong>Infectious Tank</strong></summary>

* Creates a massive infection cloud.

* Damages survivors within the cloud and turns their health into temporary health, spreading disease.

* Molotovs and ranged attacks are recommended.

* **Subtype:** Injury Tank (Common).

</details>

<details>
<summary><strong>Bloodhunger Tank</strong></summary>

* Regenerates 1% of it's health per second.

* Absorbs health from nearby survivors and special infected, draining 1% of their health per second.

* Moves noticeably faster than usual.

* Molotovs, high-ground attacks, and extreme long-range attacks are recommended.

* **Subtype:** Bloodlust Tank (Common).

</details>

<details>
<summary><strong>Samsara Tank</strong></summary>

* Has multiple health bars (randomly between 1 and 3).

* When it's current health bar reaches critical levels, it becomes temporarily invincible before switching to it's next health bar.

* Each new health bar increases it's melee damage by 15%.

* Any attack is recommended.

* **Subtype:** Immortal Tank (Common).

</details>

<details>
<summary><strong>Hydrofrost Tank</strong></summary>

* Slows down nearby survivors.

* Extinguishes all fire effects instantly.

* Throws a rock that creates a freezing zone on impact.

* Unleashes waves of cold water, knocking survivors backward.

* Survivors who stay too close are launched into the air.

* Ranged and high-ground attacks are recommended.

* **Subtype:** Freezing Tank (Common).

</details>

<details>
<summary><strong>Corrosive Tank</strong></summary>

* Creates large acid pools in it's surroundings.

* Survivors affected by it's acid become temporarily slowed.

* Molotovs and long-range attacks are recommended.

* **Subtype:** Acid Tank (Common).

</details>

<details>
<summary><strong>Delusion Tank</strong></summary>

* Sends it's illusion to other survivors.

* Periodically spawns multiple illusions in it's surroundings.

* Moves too fast to escape.

* It is recommended that everyone should engage in melee combat at the same time.

* **Subtype:** Illusion Tank (Common).

</details>

<details>
<summary><strong>Disarm Tank</strong></summary>

* Has a very high chance of knocking primary weapons out of survivors’ hands when shot.

* Takes 60% less damage from primary weapons.

* Takes 80% more damage from secondary weapons.

* Melee or pistols are recommended for attacking.

* **Subtype:** Reflector Tank (Common).

</details>

---

## Variant Super Tanks (Part 2)

<details>
<summary><strong>Legion Tank</strong></summary>

* Uses laser and anti-aircraft attacks.

* Fires orbital strikes where it's rock lands.

* Launches heavy aerial bombardments.

* Extinguishes itself when burning.

* It is recommended to keep moving and attack from the farthest possible distance.

* **Subtype:** Mech Tank (Common).

</details>

<details>
<summary><strong>Jester Tank</strong></summary>

* Summons a group of clown zombies.

* Randomly swaps the attacker’s primary weapon (along with it's ammo) with another weapon.

* When it jumps high it drops all nearby survivors’ items (except secondary weapons).

* Plays dead to launch surprise attacks.

* Molotovs and melee attacks are recommended.

* **Subtype:** Trickster Tank (Common).

</details>

<details>
<summary><strong>Shaman Tank</strong></summary>

* Periodically summons large hordes of zombies.

* Curses nearby zombies, granting them special properties.

* Different effects trigger when cursed zombies are killed, such as: explosion, fire burst, poison cloud, acid pool, transforming into a special infected.

* It is recommended to use a bile bomb to redirect zombies far away before engaging.

* **Subtype:** Necromancer Tank (Common).

</details>

<details>
<summary><strong>Abusive Tank</strong></summary>

* Uses even more dangerous admin commands than Admin Tank.

* If another tank is present, it is recommended kill this tank first and never fight it alone.

* **Subtype:** Admin Tank (Common).

</details>

<details>
<summary><strong>Wraith Tank</strong></summary>

* Almost invisible.

* Becomes briefly visible after it lands an attack.

* Immune to fire.

* Causes survivors to enter black-and-white vision upon impact.

* It is recommended to attack from a distance or high ground.

* **Subtype:** Phantom Tank (Common).

</details>

<details>
<summary><strong>Berserker Tank</strong></summary>

* Moves extremely fast but slows down as it's health decreases.

* Becomes more resistant to damage over time.

* Deals more damage the longer the fight lasts.

* Fast and continuous attacks are recommended.

* **Subtype:** Enrage Tank (Common).

</details>

<details>
<summary><strong>Tempest Tank</strong></summary>

* Creates four wind orbs that push survivors away upon contact.

* Releases four more wind orbs that inflict minor damage on contact.

* Nearby survivors may be pushed away by strong winds.

* Moves slightly faster than usual.

* Ranged attacks are recommended.

* **Subtype:** Wind Tank (Common).

</details>

<details>
<summary><strong>Steelforge Tank</strong></summary>

* Constantly throws swords and blades in the direction it is facing.

* Where it's rock lands, a rain of blades follows.

* It is recommended not to get too close and attack from a distance.

* **Subtype:** Steelweaver Tank (Common).

</details>

<details>
<summary><strong>Purloiner Tank</strong></summary>

* Steals all items from a survivor except their secondary weapon upon punching them. Stolen items cannot be recovered.

* Throws a rock that knocks all items out of the target’s inventory, but these items can be picked back up.

* Since it steals all items on impact, it is recommended to attack from a distance.

* **Subtype:** Thief Tank (Common).

</details>

<details>
<summary><strong>Linker Tank</strong></summary>

* Marks all nearby survivors.

* All marked survivors can see each other.

* Reduces incoming damage based on the number of marked survivors.

* If a marked survivor is downed or killed, their mark disappears.

* If any marked survivor takes damage, the damage is split among all marked survivor, up to 75% of the original damage.

* If many survivors are marked, the tank takes significantly less damage.

* It is recommended to attack from a distance.

* **Subtype:** Binder Tank (Common).

</details>

<details>
<summary><strong>Venomous Tank</strong></summary>

* Creates two rotating poison orbs.

* Contact with an orb inflicts poison, causing 2 HP loss per second for 7 seconds.

* Tank attacks apply poison, causing 1 HP loss every 0.3 seconds for 4 seconds.

* It is recommended to avoid touching the tank or it's orbs. Attack from a distance.

* **Subtype:** Poison Tank (Common).

</details>

<details>
<summary><strong>SWAT Tank</strong></summary>

* Spawns 4 to 6 armored infected upon appearing.

* Targets a random survivor with it's armored infected.

* Downed survivors are "arrested" and trapped in place.

* A downed survivor cannot be rescued until either the tank or the survivor dies.

* At 75% health, spawns 4 to 6 more armored infected.

* At 50% health, throws a flashbang grenade, blinding survivor for 5 seconds.

* At 25% health, spawns more armored infected and throws another flashbang.

* Long-range attacks are recommended.

* **Subtype:** Police Tank (Common).

</details>

## Overlord Super Tanks (Part 1)

> Default spawn chance for overlord super tanks is %10.
>
> These are the toughest types of every specific super tank.
>
> All overlords super tanks are immune to fire damage and this cannot be changed.

<details>
<summary><strong>Inferno Tank</strong></summary>

* Absorbs fire-based attacks, regenerating 0.3% of it's max HP per second when on fire.

* It is recommended to attack from a distance. This will be a massive fire show.

* **Subtypes:** Fire Tank (Common), Hellfire Tank (Variant).

</details>

<details>
<summary><strong>Thunderwrath Tank</strong></summary>

* Unleashes powerful lightning strikes across a wide area.

* Nearby survivors suffer electrical shock attacks.

* Rocks thrown by this tank create an electric field on impact.

* It is recommended to attack from a distance.

* **Subtypes:** Lightning Tank (Common), Thunderstorm Tank (Variant).

</details>

<details>
<summary><strong>Voidwalker Tank</strong></summary>

* Randomly teleports to different survivors at intervals.

* Leaves an electric shock effect upon teleporting.

* Has a 50% chance of teleporting again shortly after the first teleport.

* Has a 40% chance of teleporting after landing an attack.

* Does not throw rocks.

* Gathering in one spot and attacking simultaneously with melee weapons is recommended.

* **Subtypes:** Swift Tank (Common), Shift Tank (Variant).

</details>

<details>
<summary><strong>Soulrender Tank</strong></summary>

* Surrounded by two death orbs.

* Touching an orb causes black-and-white vision and turns all health into temporary health.

* Slowly pulls in nearby survivors, making escape difficult.

* Attacks also inflict black-and-white vision.

* Deals damage equal to 50% of a survivor’s max health, meaning it can kill in two hits without downing survivors.

* It is recommended to attack from a very high ground or a very long-range.

* **Subtypes:** Death Tank (Common), Void Tank (Variant).

</details>

<details>
<summary><strong>Cataclysm Tank</strong></summary>

* Creates four vomit explosion waves at different angles.

* Punches and rock throws apply vomit effects.

* Summons more durable Boomers at intervals.

* Since vomit explosions form in a cross pattern, it is recommended to avoid standing directly in front or beside the tank.

* Do not attack from too far or too close. It is recommended to stay at a mid-range distance and avoid explosions.

* **Subtypes:** Boomer Tank (Common), Corrupted Tank (Variant).

</details>

<details>
<summary><strong>Aegisbreaker Tank</strong></summary>

* Has an extremely durable shield.

* Ignores all damage until the shield is broken.

* Once it's broken, it cannot regenerate. But the tank still has 50% damage resistance.

* Grants 90% damage resistance to all special infected around it.

* Close-range rapid fire shotgun attacks are recommended.

* **Subtypes:** Shield Tank (Common), Fortress Tank (Variant).

</details>

<details>
<summary><strong>Eventhorizon Tank</strong></summary>

* Rocks thrown by this tank create a temporary black hole on impact.

* Has a black hole above it that pulls in survivors within range.

* Getting too close can result in being launched backward or into the air.

* Avoid cliffs and black holes while attacking from a distance. If survivors fight it near a cliff, this tank can be extremely dangerous. So it is recommended to stay away from ledges.

* **Subtypes:** Black Hole Tank (Common), Singularity Tank (Variant).

</details>

<details>
<summary><strong>Annihilator Tank</strong></summary>

* Has a chance to trigger a small explosion when damaged.

* Periodically creates three rapid-fire explosions in the direction it is facing.

* Rocks thrown by this tank cause huge explosions, potentially wiping out the entire team.

* It is recommended to attack from very long-range or high ground.

* **Subtypes:** Explosive Tank (Common), Nuke Tank (Variant).

</details>

---

## Overlord Super Tanks (Part 2)

<details>
<summary><strong>Gravecaller Tank</strong></summary>

* Periodically summons large hordes of zombies.

* Infected under its influence glow in different colors:

  * Red-glowing infected may turn into full-power witches upon death.

  * Yellow-glowing infected may turn into special infected upon death.

  * Special infected affected by this tank glow red and may trigger random effects upon death, such as: explosion, fire burst, acid pool.

* It is recommended to use a bile bomb to redirect zombies far away from the tank. If nobody has a bile bomb, one survivor should try luring the infected away while the others focus on the tank.

* It is recommended to avoid fighting this tank while surrounded by infected. This will cause total chaos.

* **Subtypes:** Necromancer Tank (Common), Shaman Tank (Variant).

</details>

<details>
<summary><strong>Armageddon Tank</strong></summary>

* Creates a non-stop, large-scale meteor storm.

* Has a chance to bring a massive meteor, which upon impact creates seven more large meteors.

* Periodically targets random survivors with focused meteor showers.

* It is recommended to attack from the farthest distance possible.

* **Subtypes:** Meteor Tank (Common), Doomsday Tank (Variant).

</details>

<details>
<summary><strong>Eternaldread Tank</strong></summary>

* Each time it takes damage, it's immortality duration extends by 1 second.

* Its immortality cannot exceed 60 seconds, but it resets with every attack it receives.

* It is recommended to avoid attacking it. Just survive until it's time runs out. Or this will be an endless battle.

* **Subtypes:** Immortal Tank (Common), Samsara Tank (Variant).

</details>

<details>
<summary><strong>Frostreaper Tank</strong></summary>

* Freezes all nearby survivors and infected, making them nearly immobile.

* Instantly extinguishes all fire.

* Upon death, releases a powerful water blast, knocking survivors away.

* If encountered up close, it is recommended for everyone to attack without stopping before it reaches you. If it gets too close, everyone should melee attack at once as a last resort.

* **Subtypes:** Freezing Tank (Common), Hydrofrost Tank (Variant).

</details>

<details>
<summary><strong>Broodlord Tank</strong></summary>

* Rapidly spawns 6-12 special infected and 8-11 armored zombies at certain intervals.

* Summons constant zombie hordes.

* Special infected summoned by this tank are fire-resistant.

* It is recommended to focus on killing the tank as fast as possible. However, maintain distance.

* It is also recommended to throw bile bomb if you have one. So the zombies will be redirected toward the tank.

* **Subtypes:** Spawner Tank (Common), General Tank (Variant).

</details>

<details>
<summary><strong>Atherion Tank</strong></summary>

* Has 30% damage resistance.

* It's punches send survivors flying across long distances.

* Uses multiple aerial and orbital attacks.

* Shoots a blue laser at a random survivor, causing a wide explosion.

* Fires a purple laser that deals continuous damage on contact.

* Unleashes a red laser that damages everything nearby and causes a small explosion.

* Rocks thrown by this tank explode into multiple toxic missiles.

* Missiles release poison clouds upon impact, causing slow health loss.

* It is recommended to avoid lasers and explosions at all costs. Attack from the farthest distance possible.

* **Subtypes:** Mech Tank (Common), Legion Tank (Variant).

</details>

<details>
<summary><strong>Mirrorbane Tank</strong></summary>

* Has a reflective shield that returns damage back to the attacker, dealing 2 HP per hit.

* To break its shield, use secondary weapons.

* Regenerates its reflective shield 10 seconds after it is broken.

* While the tank chases a survivor, others should break its shield using melee weapons or pistols(much better) from behind.

* **Subtypes:** Reflector Tank (Common), Disarm Tank (Variant).

</details>

---

## Hidden Super Tanks

> Default spawn chance for hidden super tanks is %1.
>
> Another %30 rate is also calculated if it's a variant hidden.
>
> These are the toughest super tanks in the entire mod.
>
> Since the chance of victory against these tanks is extremely low (especially on some custom maps and if you play on a higher difficulty than normal), any form of attack is not recommended.
>
> Run for your life if you have an opportunity.
>
> If these tanks appear in the finale of a map, good luck.

<details>
<summary><strong>Authority Tank</strong></summary>

* This tank has so many abilities of most of the explained common and variant super tanks and uses these powers very quickly.

</details>

<details>
<summary><strong>Arcana Tank (Variant)</strong></summary>

* The variant of Authority Tank.

* This tank has so many abilities of most of the explained overlord super tanks and uses these powers at certain moments. Which means, this tank changes it's current form to a new form at certain intervals and uses different attack patterns. The tank repeats this throughout the battle. However, some of it's forms are more dangerous than others. For example, if a survivor is very close to this tank and the tank suddenly changes to it's "Death" form, instant death occurs in case of getting damaged.

* This tank can use it's powers more effective than overlords.

</details>

---

## Custom Super Tank Suggestions

> Here are some custom super tanks i configured myself.
>
> You can use these custom super tanks as you wish. You can also edit their values as well.
>
> Personally, i did not want these custom super tanks to glow in any color. So i disabled them. But you can change as you like.
>
> I did not combine more than 3 powers for a single tank. Which means i wanted to create meaningful concept super tanks. But be really careful. These are already overpowered for so many players out there.
>
> I might add new custom super tanks later under this section.

<details>
<summary><strong>Sorcerer Tank</strong></summary>

```text
Sorcerer_Tank = {
    Tank_Name = Sorcerer_Tank
    Enable = true
    Tank_Class = common
    Base_Health = 4000
    Base_Damage = 100
    Glow_Color = r255,g255,b255
    Skin_Color = r30,g176,b6
    Skin_Alpha = 255
    Glow_Type = 0
    Glow_Flashing = false
    Fire_Immune = true
    Variant_Fire_Immune = true
    Powers = Alchemist_Variant,Necromancer,Binder
    Difficulty_Appearance = 5
    Finale_Only = false
}
```

</details>

<details>
<summary><strong>Blaze Tank</strong></summary>

```text
Blaze_Tank = {
    Tank_Name = Blaze_Tank
    Enable = true
    Tank_Class = variant
    Base_Health = 4000
    Base_Damage = 100
    Glow_Color = r255,g255,b255
    Skin_Color = r255,g71,b26
    Skin_Alpha = 255
    Glow_Type = 0
    Glow_Flashing = false
    Fire_Immune = true
    Variant_Fire_Immune = true
    Powers = Illusion_Common,Fire,Meteor
    Difficulty_Appearance = 5
    Finale_Only = false
}
```

</details>

<details>
<summary><strong>Destroyer Tank</strong></summary>

```text
Destroyer_Tank = {
    Tank_Name = Destroyer_Tank
    Enable = true
    Tank_Class = variant
    Base_Health = 4000
    Base_Damage = 100
    Glow_Color = r255,g255,b255
    Skin_Color = r26,g198,b255
    Skin_Alpha = 255
    Glow_Type = 0
    Glow_Flashing = false
    Fire_Immune = true
    Variant_Fire_Immune = true
    Powers = Earthquake,Explosive,Lightning
    Difficulty_Appearance = 5
    Finale_Only = false
}
```

</details>

<details>
<summary><strong>Spectre Tank</strong></summary>

```text
Spectre_Tank = {
    Tank_Name = Spectre_Tank
    Enable = true
    Tank_Class = common
    Base_Health = 4000
    Base_Damage = 100
    Glow_Color = r255,g255,b255
    Skin_Color = r255,g255,b255
    Skin_Alpha = 255
    Glow_Type = 0
    Glow_Flashing = false
    Fire_Immune = true
    Variant_Fire_Immune = true
    Powers = Phantom,Shield,Wind_Variant
    Difficulty_Appearance = 5
    Finale_Only = false
}
```

</details>

<details>
<summary><strong>Abyssal Tank</strong></summary>

```text
Abyssal_Tank = {
    Tank_Name = Abyssal_Tank
    Enable = true
    Tank_Class = common
    Base_Health = 4000
    Base_Damage = 100
    Glow_Color = r255,g255,b255
    Skin_Color = r40,g40,b40
    Skin_Alpha = 255
    Glow_Type = 0
    Glow_Flashing = false
    Fire_Immune = true
    Variant_Fire_Immune = true
    Powers = Death_Variant,Black_Hole,Reflector
    Difficulty_Appearance = 5
    Finale_Only = false
}
```

</details>
