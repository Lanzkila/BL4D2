"""Regression checks for Lux original offset from user-provided 2865107042.vpk."""
from pathlib import Path

BASE = Path(__file__).resolve().parents[1] / "workshop" / "Lux's Survivor Legs script"
VS = BASE / "scripts" / "vscripts"
LADDER = BASE.parent / "Kirin Survivor Ladder" / "scripts" / "vscripts"

def source(name):
    return (VS / name).read_text(encoding="utf-8")

def test_lux_original_all_character_offset():
    code = source("vscript_survivor_legs.nut")
    assert "LegsOffsetZ = -20.0" in code
    assert "CoachCameraSafeZ" not in code
    assert "FemaleTorsoOffsetZ" not in code
    assert "GetViewSafeLegsOffset" not in code
    assert "function OffsetLegs(target)" in code
    offset = code.split("function OffsetLegs(target)", 1)[1].split("function PerformTeleport(", 1)[0]
    assert "+Settings.LegsOffsetZ+" in offset
    assert "ownerModel" not in offset

def test_original_lux_animation_without_dynamic_body_offsets():
    code = source("entlegs_scr.nut")
    assert "function LegsThink()" in code
    assert "survivorlegs.ShouldHideLegs(LegsOwner)" in code
    assert "survivorlegs.CheckAnimation(LegsOwner)" in code
    assert "lastViewOffsetZ" not in code

def test_bootstrap_loads_both_addons():
    boot = source("director_base_addon.nut")
    assert boot == (LADDER / "director_base_addon.nut").read_text(encoding="utf-8")
    assert 'IncludeScript("vscript_survivor_legs", getroottable());' in boot
    assert 'IncludeScript("kirin_survivor_infected_ladders", getroottable());' in boot

def test_addon_metadata():
    assert 'addonversion "1.4"' in (BASE / "addoninfo.txt").read_text(encoding="utf-8")
