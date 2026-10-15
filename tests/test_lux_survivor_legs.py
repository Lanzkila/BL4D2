"""Regression: restore first-person survivor torso visibility to pre-camera-patch version."""
from pathlib import Path

BASE = Path(__file__).resolve().parents[1] / "workshop" / "Lux's Survivor Legs script"
SCRIPT = BASE / "scripts" / "vscripts"
LADDER = BASE.parent / "Kirin Survivor Ladder" / "scripts" / "vscripts"

def source(name):
    return (SCRIPT / name).read_text(encoding="utf-8")

def test_lux_original_offsets_restored():
    code = source("vscript_survivor_legs.nut")
    assert "LegsOffsetZ = -20.0" in code
    assert "CoachCameraSafeZ = -30.0" in code
    assert "FemaleTorsoOffsetZ" not in code
    assert "GetViewSafeLegsOffset" not in code
    assert "function OffsetLegs(target)" in code
    assert "ownerModel[29] == 'c'" in code
    assert "ownerModel[29] == 'd'" not in code
    assert "ownerModel[29] == 'w'" not in code

def test_original_lux_visibility_and_animation_kept():
    code = source("entlegs_scr.nut")
    assert "function LegsThink()" in code
    assert "survivorlegs.ShouldHideLegs(LegsOwner)" in code
    assert "survivorlegs.CheckAnimation(LegsOwner)" in code
    assert "GetViewSafeLegsOffset" not in code
    assert "lastViewOffsetZ" not in code

def test_old_coach_ems_migrates_to_original_value():
    code = source("vscript_survivor_legs.nut")
    assert 'tData[key] == -32.0 || tData[key] == -36.0' in code
    assert 'Settings[key] = -30.0' in code

def test_shared_bootstrap_loads_both_independently():
    boot = source("director_base_addon.nut")
    assert boot == (LADDER / "director_base_addon.nut").read_text(encoding="utf-8")
    assert 'IncludeScript("vscript_survivor_legs", getroottable());' in boot
    assert 'IncludeScript("kirin_survivor_infected_ladders", getroottable());' in boot

def test_addon_metadata():
    info = (BASE / "addoninfo.txt").read_text(encoding="utf-8")
    assert 'addonversion "1.4"' in info
