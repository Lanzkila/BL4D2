"""Regression checks: survivor body visibility must use original Lux think loop."""
from pathlib import Path

ROOT = Path(__file__).resolve().parents[1] / "workshop" / "Lux's Survivor Legs script"
VS = ROOT / "scripts" / "vscripts"


def test_shared_loader_same_with_ladder():
    code = (VS / "director_base_addon.nut").read_text()
    assert 'IncludeScript("vscript_survivor_legs", getroottable());' in code
    assert 'IncludeScript("kirin_survivor_infected_ladders", getroottable());' in code
    other = (ROOT.parent / "Kirin Survivor Ladder" / "scripts" / "vscripts" / "director_base_addon.nut").read_text()
    assert code == other


def test_original_lux_think_loop_restored():
    code = (VS / "entlegs_scr.nut").read_text()
    assert "function LegsThink()" in code
    assert "survivorlegs.ShouldHideLegs(LegsOwner)" in code
    assert "survivorlegs.CheckAnimation(LegsOwner)" in code
    assert "GetViewSafeLegsOffset" not in code
    assert "lastViewOffsetZ" not in code


def test_conservative_offsets():
    code = (VS / "vscript_survivor_legs.nut").read_text()
    assert "CoachCameraSafeZ = -32.0" in code
    assert "FemaleTorsoOffsetZ = -20.0" in code
    assert "LegsOffsetZ = -20.0" in code
    assert "ownerModel[29] == 'c'" in code
    assert "ownerModel[29] == 'd'" in code
    assert "ownerModel[29] == 'w'" in code
    assert "ownerModel[29] == 'n'" in code
    assert "GetViewSafeLegsOffset" not in code
    assert "tData.CoachCameraSafeZ == -36.0" in code
    assert "tData.FemaleTorsoOffsetZ == -15.0" in code
    assert "tData.FemaleTorsoOffsetZ == -18.0" in code
    assert "Settings.FemaleTorsoOffsetZ = -20.0;" in code
    assert "function OffsetLegs(target)" in code


def test_compatibility_and_metadata():
    code = (VS / "vscript_survivor_legs.nut").read_text()
    addon = (ROOT / "addoninfo.txt").read_text()
    assert "clScope.legHack <- null" not in code
    assert 'addonversion "1.3"' in addon
