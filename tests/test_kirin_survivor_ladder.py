"""Static checks for Kirin Survivor Ladder / wall-EMS integration.

Script syntax, damage/filter behaviour, player movement and map collision must
also be validated in the actual L4D2 engine. These are contract tests only.
"""
import re
from pathlib import Path

BASE = Path(__file__).resolve().parents[1] / "workshop" / "Kirin Survivor Ladder"
SCRIPTS = BASE / "scripts" / "vscripts"


def read(path):
    return path.read_text(encoding="utf-8")


def test_mutation_registered_as_coop():
    mode = read(BASE / "modes" / "kirin_nowalls.txt")
    script = read(SCRIPTS / "kirin_nowalls.nut")
    assert '"kirin_nowalls"' in mode
    assert '"base"               "coop"' in mode
    assert "ActiveChallenge = 1" in script
    assert "AllowTakeDamage" in script
    assert "(damageTable.DamageType & 32)" in script
    assert "ksl_nowalls_block_fall_damage" in script


def test_coop_ladder_entrypoint_and_visible_markers():
    base = read(SCRIPTS / "director_base_addon.nut")
    ladder = read(SCRIPTS / "kirin_survivor_infected_ladders.nut")
    material = read(BASE / "materials" / "tools" / "climb_versus.vmt")

    assert 'IncludeScript("kirin_survivor_infected_ladders")' in base
    assert 'IncludeScript("ems/kirin_survivor_ladder/wall_ems")' in ladder
    assert 'ladder.__KeyValueFromInt("team", 0)' in ladder
    assert '"env_sprite"' in ladder and "GetCenter()" in ladder
    assert 'ksl_ladder_show' in ladder
    assert '"%compileTeam" "0"' in material


def test_wall_ems_native_hp_and_team_permissions():
    ems = read(SCRIPTS / "ems" / "kirin_survivor_ladder" / "wall_ems.nut")
    ladder = read(SCRIPTS / "kirin_survivor_infected_ladders.nut")

    assert 'Entities.FindByClassname(wall, "func_breakable")' in ems
    assert '"SetHealth", hp.tostring()' in ems
    assert '"SetDamageFilter", filterName' in ems
    assert '"filter_activator_team"' in ems
    assert '"BreakableType", 0' in ems
    assert "ksl_wall_damage_team" in ems
    assert "ksl_wall_coop" in ems and "ksl_wall_mutation" in ems
    assert "wall.GetContext(" in ems  # no HP reset every player spawn
    assert "::KirinWallEMS.Apply(this.Mode(), force);" in ladder
    assert "::KirinSurvivorLadders.Apply(true);" in ladder


def test_ems_config_template_matches_runtime_defaults():
    cfg = read(BASE / "ems" / "kirin_survivor_ladder.cfg")
    ems = read(SCRIPTS / "ems" / "kirin_survivor_ladder" / "wall_ems.nut")

    cfg_pairs = dict(re.findall(r"(?m)^(ksl_[a-z_]+)\s+(\d+)\s*$", cfg))
    assert cfg_pairs["ksl_wall_enabled"] == "1"
    assert cfg_pairs["ksl_wall_health"] == "1000"
    assert cfg_pairs["ksl_wall_damage_team"] == "0"
    assert cfg_pairs["ksl_wall_coop"] == "1"
    assert cfg_pairs["ksl_wall_realism"] == "1"
    assert cfg_pairs["ksl_wall_mutation"] == "1"
    assert cfg_pairs["ksl_ladder_show"] == "1"
    assert cfg_pairs["ksl_nowalls_block_fall_damage"] == "1"

    source_pairs = dict(re.findall(r"(?m)^\s+(ksl_[a-z_]+)\s*=\s*(\d+),?\s*$", ems))
    assert source_pairs == cfg_pairs
    assert 'FileToString(this.ConfigFile)' in ems
    assert 'StringToFile(this.ConfigFile, this.DefaultText())' in ems
    assert 'this.ParseNumber(tokens[1])' in ems
    assert 'suffix == "k"' in ems and 'suffix == "m"' in ems


def test_nowalls_extra_cleanup_mutation_only():
    ladder = read(SCRIPTS / "kirin_survivor_infected_ladders.nut")
    assert 'mode == "coop" || mode == "realism" || mode == "kirin_nowalls"' in ladder
    assert 'return this.Mode() == "kirin_nowalls";' in ladder
    assert 'if (!this.IsNoWallsMutation())' in ladder
    assert '"trigger_hurt"' in ladder
    assert '"trigger_push"' in ladder
    assert 'ksl_nowalls_remove_triggers' in ladder
    assert 'this.ApplyBreakableWalls(force);' in ladder


def test_original_map_lump_patches_preserved():
    files = list((BASE / "maps").glob("*.lmp"))
    assert len(files) >= 150, "Original official-map clip patches must stay intact"
