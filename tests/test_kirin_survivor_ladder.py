"""Static contract checks for Kirin Survivor Ladder.

These tests validate layout and mode scoping only. In-game traversal and
collision still require L4D2 host/client testing.
"""
from pathlib import Path

BASE = Path(__file__).resolve().parents[1] / "workshop" / "Kirin Survivor Ladder"


def test_mutation_registered_as_coop():
    mode = (BASE / "modes" / "kirin_nowalls.txt").read_text(encoding="utf-8")
    script = (BASE / "scripts" / "vscripts" / "kirin_nowalls.nut").read_text(
        encoding="utf-8"
    )
    assert '"kirin_nowalls"' in mode
    assert '"base"               "coop"' in mode
    assert "ActiveChallenge = 1" in script
    assert "AllowTakeDamage" in script
    assert "(damageTable.DamageType & 32)" in script


def test_coop_ladder_entrypoint_and_visual_fallback():
    base = (BASE / "scripts" / "vscripts" / "director_base_addon.nut").read_text(
        encoding="utf-8"
    )
    ladder = (
        BASE / "scripts" / "vscripts" / "kirin_survivor_infected_ladders.nut"
    ).read_text(encoding="utf-8")
    material = (BASE / "materials" / "tools" / "climb_versus.vmt").read_text(
        encoding="utf-8"
    )
    assert 'IncludeScript("kirin_survivor_infected_ladders")' in base
    assert 'ladder.__KeyValueFromInt("team", 0)' in ladder
    assert '"env_sprite"' in ladder
    assert "GetCenter()" in ladder
    assert '"%compileTeam" "0"' in material


def test_no_walls_destruction_is_mutation_only():
    ladder = (
        BASE / "scripts" / "vscripts" / "kirin_survivor_infected_ladders.nut"
    ).read_text(encoding="utf-8")
    assert 'mode == "coop" || mode == "realism" || mode == "kirin_nowalls"' in ladder
    assert 'return this.Mode() == "kirin_nowalls";' in ladder
    assert "if (!this.IsNoWallsMutation())" in ladder
    assert '"trigger_hurt"' in ladder
    assert '"trigger_push"' in ladder
    assert '"BreakableType", 0' in ladder
    assert "this.ApplyBreakableWalls();" in ladder


def test_original_map_lump_patches_preserved():
    files = list((BASE / "maps").glob("*.lmp"))
    assert len(files) >= 150, "Official map patch files should remain intact"
