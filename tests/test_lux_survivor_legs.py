"""Static regression contracts for Lux/Shadowysn Survivor Legs camera patch.

Checks source integration only, not actual first-person rendering or animation.
Run with: pytest -q tests/test_lux_survivor_legs.py
"""
from pathlib import Path

BASE = Path(__file__).resolve().parents[1] / "workshop" / "Lux's Survivor Legs script"
SCRIPT = BASE / "scripts" / "vscripts"


def text(path):
    return path.read_text(encoding="utf-8")


def test_original_entrypoint_preserved():
    assert 'IncludeScript( "vscript_survivor_legs", getroottable() );' in text(
        SCRIPT / "director_base_addon.nut"
    )


def test_coach_has_safe_stand_crouch_and_look_down_offsets():
    code = text(SCRIPT / "vscript_survivor_legs.nut")
    for setting in (
        "CoachCameraSafeZ = -36.0",
        "CoachCrouchSafeZ = -40.0",
        "CoachLookDownSafeZ = -42.0",
        "CoachLookDownPitch = 45.0",
    ):
        assert setting in code

    assert 'character == 2' in code
    assert "tData.CoachCameraSafeZ == -30.0" in code
    assert "Settings.CoachCameraSafeZ = -36.0;" in code
    assert "owner.EyeAngles().x >= Settings.CoachLookDownPitch" in code
    assert 'm_Local.m_bDucked' in code
    assert 'm_Local.m_bDucking' in code


def test_rochelle_and_zoey_are_offset_slightly_up():
    code = text(SCRIPT / "vscript_survivor_legs.nut")
    assert "LegsOffsetZ = -20.0" in code
    assert "FemaleTorsoOffsetZ = -15.0" in code
    assert "FemaleCrouchSafeZ = -22.0" in code
    assert "character == 1 || character == 5" in code
    assert "crouched ? Settings.FemaleCrouchSafeZ : Settings.FemaleTorsoOffsetZ" in code


def test_resynchronises_after_skip_model_swap_and_crouch():
    main = text(SCRIPT / "vscript_survivor_legs.nut")
    think = text(SCRIPT / "entlegs_scr.nut")
    assert "function GetViewSafeLegsOffset(owner)" in main
    assert "function OffsetLegs(target)" in main
    assert main.count("OffsetLegs(parentTarget);") >= 2
    assert 'survivorlegs.GetViewSafeLegsOffset(LegsOwner)' in think
    assert 'survivorlegs.OffsetLegs(parentForOffset);' in think
    assert "lastViewOffsetZ != safeZ" in think


def test_orphaned_leg_parent_cleanup_and_no_real_camera_teleport():
    main = text(SCRIPT / "vscript_survivor_legs.nut")
    assert "clScope.legHack <- null;" not in main
    assert main.count("clScope.SLegsHack <- null;") >= 2
    # Only the surrogate info_target is moved, not the player/camera.
    offset = main.split("function OffsetLegs(target)", 1)[1].split(
        "function PerformTeleport(", 1
    )[0]
    assert 'self.SetLocalOrigin(Vector(' in offset
    assert 'self.SetLocalAngles(QAngle(' in offset
    assert "SetViewOffset" not in offset
    assert "SetEyePosition" not in offset


def test_ems_setting_serialisation_still_includes_new_fields():
    main = text(SCRIPT / "vscript_survivor_legs.nut")
    for name in (
        "CoachCameraSafeZ",
        "CoachCrouchSafeZ",
        "CoachLookDownSafeZ",
        "CoachLookDownPitch",
        "FemaleTorsoOffsetZ",
        "FemaleCrouchSafeZ",
    ):
        assert (name + " =") in main
    assert "foreach (key, val in Settings)" in main
    assert 'StringToFile(settings_path, sData)' in main
