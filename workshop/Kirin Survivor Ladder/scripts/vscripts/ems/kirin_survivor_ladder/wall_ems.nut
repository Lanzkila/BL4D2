// Kirin Survivor Ladder EMS - wall health and damage-team config.
// Uses L4D2 FileToString/StringToFile: physical file left4dead2/ems/kirin_survivor_ladder.cfg.
// Only existing func_breakable brush entities are updated: preserve native OnBreak outputs.

if (!("KirinWallEMS" in getroottable()))
{
    ::KirinWallEMS <-
    {
        ConfigFile = "kirin_survivor_ladder.cfg",
        Defaults = {
            ksl_wall_enabled = 1,
            ksl_wall_health = 1000,
            ksl_wall_damage_team = 0,
            ksl_wall_coop = 0,
            ksl_wall_realism = 0,
            ksl_wall_mutation = 1,
            ksl_wall_team_both = 1,
            ksl_ladder_show = 1,
            ksl_laser_width = 8,
            ksl_laser_height = 160,
            ksl_laser_offset = 8,
            ksl_laser_red = 0,
            ksl_laser_green = 255,
            ksl_laser_blue = 255,
            ksl_remove_blockers = 1,
            ksl_nowalls_remove_triggers = 1,
            ksl_nowalls_block_fall_damage = 1,
            ksl_wall_debug = 0
        },
        Settings = null,
        Loaded = false,

        function ParseNumber(raw)
        {
            local value = raw.tolower();
            local length = value.len();
            if (length == 0)
                throw "empty value";

            local multiplier = 1;
            local end = length;
            local suffix = value.slice(length - 1);
            if (suffix == "k")
            {
                multiplier = 1000;
                end = length - 1;
            }
            else if (suffix == "m")
            {
                multiplier = 1000000;
                end = length - 1;
            }

            if (end == 0)
                throw "missing digits";

            local digits = value.slice(0, end);
            foreach (ch in digits)
            {
                if (ch < 48 || ch > 57)
                    throw "only positive integers";
            }

            return digits.tointeger() * multiplier;
        },

        function ClampSetting(key, value)
        {
            if (key == "ksl_wall_health")
            {
                if (value < 1) return 1;
                if (value > 1000000) return 1000000;
                return value;
            }

            if (key == "ksl_wall_damage_team")
            {
                if (value == 0 || value == 2 || value == 3)
                    return value;

                printl("[Kirin Wall EMS] Unknown team value " + value + "; using Both (0).");
                return 0;
            }

            // Render-only laser settings; never change team/damage behavior.
            if (key == "ksl_laser_width")
                return value < 1 ? 1 : (value > 32 ? 32 : value);
            if (key == "ksl_laser_height")
                return value < 48 ? 48 : (value > 1024 ? 1024 : value);
            if (key == "ksl_laser_offset")
                return value < 0 ? 0 : (value > 64 ? 64 : value);
            if (key == "ksl_laser_red" || key == "ksl_laser_green" || key == "ksl_laser_blue")
                return value < 0 ? 0 : (value > 255 ? 255 : value);

            // All other settings are on/off toggles.
            return value == 0 ? 0 : 1;
        },

        function DefaultText()
        {
            // Sama dengan template ems/kirin_survivor_ladder.cfg.
            return "// KIRIN SURVIVOR LADDER - KONFIG EMS\n" +
                "// Fail automatik: left4dead2/ems/kirin_survivor_ladder.cfg\n" +
                "// Edit fail luaran ini, kemudian tukar map / restart round untuk muat semula.\n" +
                "// Nilai: nombor bulat atau nilai k/m untuk HP (jangan guna tanda petik).\n" +
                "\n" +
                "// MASTER: 1=aktif, 0=matikan sistem HP dinding\n" +
                "ksl_wall_enabled 1\n" +
                "\n" +
                "// HP dinding func_breakable. 1000 = perlu 1000 damage untuk pecah.\n" +
                "// Pilihan selamat: 1 hingga 1000000; default 1000. Boleh guna 1k atau 1m.\n" +
                "ksl_wall_health 1000\n" +
                "\n" +
                "// Team dibenarkan buat DAMAGE kepada dinding:\n" +
                "// 0=Both (Team 2 survivor + Team 3 infected; sumber map juga tidak disekat)\n" +
                "// 2=Team 2 sahaja (survivor/bot survivor)\n" +
                "// 3=Team 3 sahaja (special infected / infected player)\n" +
                "ksl_wall_damage_team 0\n" +
                "\n" +
                "// Terap HP pada func_breakable mengikut mode (1=ya, 0=tidak).\n" +
                "// Untuk elak pintu/kaca map tersangkut: Co-op/Realism default OFF.\\n// PERHATIAN: melibatkan SEMUA func_breakable map, termasuk kaca/pintu,\n" +
                "// bukan hanya dinding infected. Matikan pada mode tertentu jika mengganggu map.\n" +
                "ksl_wall_coop 0\n" +
                "ksl_wall_realism 0\n" +
                "ksl_wall_mutation 1\n" +
                "\n" +
                "// Benarkan wall dibuka oleh semua pasukan (BreakableType 0).\n" +
                "// Mod Coop/Realism pun boleh pecahkan dinding yang asal infected-only.\n" +
                "// Sesetengah NAV_MOB_ONLY masih memerlukan patch map berasingan.\n" +
                "ksl_wall_team_both 1\n" +
                "\n" +
                "// TUNJUK LASER pada tangga infected (Team 3) dalam Co-op/Realism/Mutation.\n" +
                "ksl_ladder_show 1\n" +
                "\n" +
                "// Laser kekal bercahaya menegak pada setiap tangga, termasuk custom map.\n" +
                "// Lebar beam 1..32; tinggi fallback 48..1024 jika sempadan tangga tidak sah.\n" +
                "// Jarak laser dari dinding 0..64. Default cyan (0 255 255).\n" +
                "ksl_laser_width 8\n" +
                "ksl_laser_height 160\n" +
                "ksl_laser_offset 8\n" +
                "ksl_laser_red 0\n" +
                "ksl_laser_green 255\n" +
                "ksl_laser_blue 255\n" +
                "\n" +
                "// Buka pengadang fizikal dan player dalam mode penerokaan (1=ya).\n" +
                "ksl_remove_blockers 1\n" +
                "\n" +
                "// KHAS MUTATION KIRIN_NOWALLS: buang trigger_hurt/push (1=ya).\n" +
                "// Mengaktifkan ini boleh mengganggu event map; Coop biasa tidak terkesan.\n" +
                "ksl_nowalls_remove_triggers 1\n" +
                "\n" +
                "// Mutation: 1=tiada fall damage, 0=fall damage asal.\n" +
                "ksl_nowalls_block_fall_damage 1\n" +
                "\n" +
                "// Notifikasi di server console untuk konfigurasi/HP yang digunakan.\n" +
                "ksl_wall_debug 0\n";
        },

        function Load(force = false)
        {
            if (this.Loaded && !force)
                return;

            this.Settings = clone this.Defaults;
            this.Loaded = true;

            local raw = null;
            try
            {
                raw = FileToString(this.ConfigFile);
                if (raw == null || raw.len() == 0)
                {
                    StringToFile(this.ConfigFile, this.DefaultText());
                    raw = this.DefaultText();
                    printl("[Kirin Wall EMS] Generated ems/" + this.ConfigFile);
                }
            }
            catch (err)
            {
                printl("[Kirin Wall EMS] Config read/write failed: " + err);
                raw = this.DefaultText();
            }

            foreach (line in split(raw, "\n"))
            {
                local comment = line.find("//");
                if (comment != null)
                    line = line.slice(0, comment);

                // Also accept key=value and Windows CRLF.
                local tokens = split(line, " \t=\r");
                if (tokens.len() < 2)
                    continue;

                local key = tokens[0].tolower();
                if (!(key in this.Defaults))
                    continue;

                try
                {
                    local number = this.ParseNumber(tokens[1]);
                    this.Settings[key] = this.ClampSetting(key, number);
                }
                catch (err)
                {
                    printl("[Kirin Wall EMS] Invalid number for " + key);
                }
            }

            // Upgrade only the untouched v1.2 auto-generated defaults.
            // Never overwrite configs with custom HP, team, or on/off settings.
            if (raw.find("// KIRIN SURVIVOR LADDER - KONFIG EMS") != null &&
                this.Settings.ksl_wall_enabled == 1 &&
                this.Settings.ksl_wall_health == 1000 &&
                this.Settings.ksl_wall_damage_team == 0 &&
                this.Settings.ksl_wall_coop == 1 &&
                this.Settings.ksl_wall_realism == 1 &&
                this.Settings.ksl_wall_mutation == 1 &&
                this.Settings.ksl_wall_team_both == 1 &&
                this.Settings.ksl_ladder_show == 1 &&
                this.Settings.ksl_laser_width == 8 &&
                this.Settings.ksl_laser_height == 160 &&
                this.Settings.ksl_laser_offset == 8 &&
                this.Settings.ksl_laser_red == 0 &&
                this.Settings.ksl_laser_green == 255 &&
                this.Settings.ksl_laser_blue == 255 &&
                this.Settings.ksl_remove_blockers == 1 &&
                this.Settings.ksl_nowalls_remove_triggers == 1 &&
                this.Settings.ksl_nowalls_block_fall_damage == 1 &&
                this.Settings.ksl_wall_debug == 0)
            {
                this.Settings.ksl_wall_coop = 0;
                this.Settings.ksl_wall_realism = 0;
                try { StringToFile(this.ConfigFile, this.DefaultText()); }
                catch (err) { printl("[Kirin Wall EMS] Could not save migrated config: " + err); }
                printl("[Kirin Wall EMS] Migrated v1.2 defaults: wall HP off in standard Co-op/Realism.");
            }

            printl("[Kirin Wall EMS] Config loaded; wall HP=" + this.Settings.ksl_wall_health +
                " damage team=" + this.Settings.ksl_wall_damage_team + " (0=Both).");
        },

        function Value(key)
        {
            this.Load();
            return this.Settings[key];
        },

        function ShouldApply(mode)
        {
            if (this.Value("ksl_wall_enabled") == 0)
                return false;

            if (mode == "coop")
                return this.Value("ksl_wall_coop") == 1;

            if (mode == "realism")
                return this.Value("ksl_wall_realism") == 1;

            if (mode == "kirin_nowalls")
                return this.Value("ksl_wall_mutation") == 1;

            return false; // Never affect Versus/other mutation modes.
        },

        function EnsureTeamFilter(team)
        {
            if (team == 0)
                return ""; // Both: original Source damage applies to both teams.

            local name = "kirin_wall_damage_team_" + team;
            local existing = Entities.FindByName(null, name);
            if (existing != null && existing.IsValid())
                return name;

            try
            {
                local filter = SpawnEntityFromTable("filter_activator_team",
                {
                    targetname = name,
                    filterteam = team,
                    Negated = 0
                });

                if (filter != null && filter.IsValid())
                    return name;
            }
            catch (err)
            {
                printl("[Kirin Wall EMS] Team filter could not spawn: " + err);
            }

            // Fail closed for team-locked mode rather than allow wrong team.
            return null;
        },

        function Apply(mode, force = false)
        {
            if (!this.ShouldApply(mode))
                return;

            local hp = this.Value("ksl_wall_health");
            local team = this.Value("ksl_wall_damage_team");
            local filterName = this.EnsureTeamFilter(team);

            if (filterName == null)
            {
                printl("[Kirin Wall EMS] Cannot enforce team restriction; wall changes skipped.");
                return;
            }

            local wall = null;
            local changed = 0;
            while ((wall = Entities.FindByClassname(wall, "func_breakable")) != null)
            {
                if (!wall.IsValid())
                    continue;

                // Avoid restoring HP when somebody respawns during an active battle.
                // round_start can force a reset when the new round begins.
                if (!force && wall.GetContext("kirin_wall_hp_set") == "1")
                    continue;

                wall.SetContext("kirin_wall_hp_set", "1", -1);

                // Allow both teams to DAMAGE the wall; team-specific allowance is
                // restricted using the engine's DamageFilter below.
                if (this.Value("ksl_wall_team_both") == 1)
                    wall.__KeyValueFromInt("BreakableType", 0);

                // Native damage health: guns/melee/explosives reduce HP and a
                // normal break preserves the map's native OnBreak outputs.
                DoEntFire("!self", "SetHealth", hp.tostring(), 0.0, null, wall);

                // Both (0) must not set an empty filter name: Source can\n                // interpret a missing filter as an invalid target.\n                if (team == 2 || team == 3)\n                    DoEntFire("!self", "SetDamageFilter", filterName, 0.0, null, wall);
                changed++;
            }

            if (changed > 0 || this.Value("ksl_wall_debug") == 1)
                printl("[Kirin Wall EMS] Walls configured: " + changed +
                    " HP=" + hp + " damage team=" + team);
        }
    };
}
