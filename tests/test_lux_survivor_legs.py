"""Confirm the Workshop addon is byte-for-byte restored from 2865107042(3).vpk.

Do not modify source files directly during reconstruction; add experimental
patches as separate opt-in variants in future commits instead.
"""
from pathlib import Path
from hashlib import sha256

ROOT = Path(__file__).resolve().parents[1] / "workshop" / "Lux's Survivor Legs script"

ORIGINAL = {
    "addonimage.jpg": "8e6893c2becd721d2f36afd69d9ea90144094a0a3d66ec76f4ab9ac3c987223c",
    "addoninfo.txt": "b8c05781316f158a7159764022b369984cb4bf0290ac65d51f98b31c63273b13",
    "scripts/vscripts/director_base_addon.nut": "dedf193cebc9ea9752de2bce08d7ac57d986fa50c90d45577a3d037265967526",
    "scripts/vscripts/entlegs_scr.nut": "44e9f7f11cd052f801f7168a67c4f5ba4842ed2792e65e8482ebf40ef95493e3",
    "scripts/vscripts/legacy_lux_anims.txt": "c626eb9707b99991059c737e7ff450dda61f5863b48e2caab49c197d343146bd",
    "scripts/vscripts/vscript_survivor_legs.nut": "d7812b0c100dad372ff5b0377d6d9031e0691f18efca64f95b3d659cde96c511",
}

def test_every_workshop_source_matches_uploaded_original():
    for path, digest in ORIGINAL.items():
        body = (ROOT / path).read_bytes()
        assert sha256(body).hexdigest() == digest, path

def test_original_single_offset_has_no_camera_overrides():
    src = (ROOT / "scripts/vscripts/vscript_survivor_legs.nut").read_text()
    assert "LegsOffsetZ = -20.0" in src
    assert "CoachCameraSafeZ" not in src
    assert "FemaleTorsoOffsetZ" not in src
    offset = src.split("function OffsetLegs(target)", 1)[1].split("function PerformTeleport(", 1)[0]
    assert "+Settings.LegsOffsetZ+" in offset

def test_unmodified_workshop_bootstrap():
    src = (ROOT / "scripts/vscripts/director_base_addon.nut").read_text()
    assert src == 'IncludeScript( "vscript_survivor_legs", getroottable() );'

def test_original_animation_control():
    src = (ROOT / "scripts/vscripts/entlegs_scr.nut").read_text()
    assert "function LegsThink()" in src
    assert "survivorlegs.ShouldHideLegs(LegsOwner)" in src
    assert "survivorlegs.CheckAnimation(LegsOwner)" in src
