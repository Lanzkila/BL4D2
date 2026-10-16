"""Ensure Chest View is separate from the byte-for-byte Lux Workshop baseline."""
from pathlib import Path
from hashlib import sha256

ROOT=Path(__file__).resolve().parents[1]
VARIANT=ROOT / "workshop" / "Lux's Survivor Legs Chest View"
ORIGINAL=ROOT / "workshop" / "Lux's Survivor Legs script"

def test_unmodified_original_workshop():
    from importlib.machinery import SourceFileLoader
    from importlib.util import spec_from_loader, module_from_spec
    path=ROOT / "tests" / "test_lux_survivor_legs.py"
    loader=SourceFileLoader("original_manifest",str(path))
    spec=spec_from_loader(loader.name,loader)
    module=module_from_spec(spec)
    loader.exec_module(module)
    for name, expected in module.ORIGINAL.items():
        assert sha256((ORIGINAL/name).read_bytes()).hexdigest()==expected,name

def test_female_chest_only_visual_dummy():
    script=(VARIANT/"scripts/vscripts/vscript_survivor_legs.nut").read_text()
    assert "FemaleChestMode = 1" in script
    assert "FemaleChestOffsetZ = -6.0" in script
    assert "FemaleChestOffsetX = -4.0" in script
    assert "FemaleChestPitch = -85.0" in script
    assert "tData.FemaleChestOffsetZ == -12.0" in script
    assert "Settings.FemaleChestOffsetZ = -6.0;" in script
    assert '"m_survivorCharacter"' in script
    assert "character == 1 || character == 5" in script
    assert "function OffsetLegs(target, owner = null)" in script
    assert "OffsetLegs(target, client);" in script
    assert "OffsetLegs(oldTarget, client);" in script
    assert 'if (z > -2.0) z = -2.0' in script
    assert 'if (z < -24.0) z = -24.0' in script
    assert 'pitch = Settings.FemaleChestPitch' in script
    assert 'x += lateral;' in script
    assert "m_vecViewOffset" in script  # only in a comment explaining no camera movement
    assert 'SetPropVector(owner, "m_vecViewOffset"' not in script

def test_existing_animation_and_loader_preserved():
    for file in ["scripts/vscripts/entlegs_scr.nut","scripts/vscripts/director_base_addon.nut"]:
        assert (VARIANT/file).read_bytes()==(ORIGINAL/file).read_bytes()

def test_variant_is_separate():
    assert (VARIANT/"addonimage.jpg").read_bytes()==(ORIGINAL/"addonimage.jpg").read_bytes()
    assert '1.1-chest' in (VARIANT/"addoninfo.txt").read_text()
