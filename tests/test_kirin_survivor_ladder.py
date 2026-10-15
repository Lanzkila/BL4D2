"""Static regression checks for independent ladder/EMS and map compatibility."""
from pathlib import Path

ROOT = Path(__file__).resolve().parents[1] / "workshop" / "Kirin Survivor Ladder"
VS = ROOT / "scripts" / "vscripts"


def test_dual_addon_loader_compatible():
    code = (VS / "director_base_addon.nut").read_text()
    assert 'IncludeScript("kirin_survivor_infected_ladders", getroottable());' in code
    assert 'IncludeScript("vscript_survivor_legs", getroottable());' in code


def test_ladder_not_blocked_by_ems():
    code = (VS / "kirin_survivor_infected_ladders.nut").read_text()
    assert "function ApplyLadders()" in code
    assert 'ladder.__KeyValueFromInt("team", 0)' in code
    assert "this.ApplyLadders();" in code
    assert 'try { IncludeScript("ems/kirin_survivor_ladder/wall_ems", getroottable()); }' in code
    assert "if (\"KirinWallEMS\" in getroottable())" in code
    assert "Enabled " in code


def test_wall_health_is_safe_in_standard_coop():
    config = (ROOT / "ems" / "kirin_survivor_ladder.cfg").read_text()
    ems = (VS / "ems" / "kirin_survivor_ladder" / "wall_ems.nut").read_text()
    assert "ksl_wall_coop 0" in config
    assert "ksl_wall_realism 0" in config
    assert "ksl_wall_mutation 1" in config
    assert "ksl_wall_coop = 0" in ems
    assert "ksl_wall_realism = 0" in ems
    assert "Migrated v1.2 defaults" in ems
    assert 'if (team == 2 || team == 3)' in ems
    assert '"SetHealth", hp.tostring()' in ems


def test_map_brush_lumps_retained():
    patches = list((ROOT / "maps").glob("*.lmp"))
    assert len(patches) >= 150
    for path in patches:
        if path.name == ".gitkeep":
            continue
        data = path.read_bytes()
        assert len(data) >= 20, path
        # LMP patch header: uint32 header length, lump id 18 (BSP brushes).
        import struct
        assert struct.unpack_from("<II", data) == (20, 18), path


def test_mutation_remains_available():
    assert '"kirin_nowalls"' in (ROOT / "modes" / "kirin_nowalls.txt").read_text()
    assert "AllowTakeDamage" in (VS / "kirin_nowalls.nut").read_text()


def test_laser_world_position_not_map_origin():
    main = (VS / "kirin_survivor_infected_ladders.nut").read_text()
    assert 'NetProps.GetPropVector(ladder, "m_vecSpecifiedSurroundingMaxs")' in main
    assert '"m_climbableNormal"' in main
    assert 'NetProps.GetPropVector(ladder, "m_vecMins")' in main
    assert '"env_beam"' in main
    assert '"info_target"' in main
    assert 'LightningStart = startName' in main
    assert 'LightningEnd = endName' in main
    assert '"sprites/laserbeam.vmt"' in main
    assert 'damage = 0' in main
    assert 'this.LaserMarkers[key] <- beam' in main
    assert 'if (oldBeam != null && oldBeam.IsValid())' in main
    assert 'SpawnEntityFromTable("env_sprite"' not in main


def test_laser_ems_defaults_and_template():
    cfg = (ROOT / "ems" / "kirin_survivor_ladder.cfg").read_text()
    ems = (VS / "ems" / "kirin_survivor_ladder" / "wall_ems.nut").read_text()
    for name, value in (
        ("ksl_ladder_show", 1), ("ksl_laser_width", 8),
        ("ksl_laser_height", 160), ("ksl_laser_offset", 8),
        ("ksl_laser_red", 0), ("ksl_laser_green", 255),
        ("ksl_laser_blue", 255),
    ):
        assert f"{name} {value}" in cfg
        assert f"{name} = {value}" in ems
    assert "ksl_laser_height" in ems
    assert "ksl_laser_offset" in ems
