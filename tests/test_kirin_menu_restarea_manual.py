"""Guard the Kirin Better manual Rest Area prop integration."""
from pathlib import Path
import unittest

ROOT = Path(__file__).resolve().parents[1]
VPK = ROOT / "workshop/Kirin Better/scripts/vscripts/restarea.nut"
INC = ROOT / "sourcemod/scripting/include/kirin_menu"
MENU = INC / "menus_safezone_world.inc"
HELPERS = INC / "helpers_integrations.inc"


class ManualRestAreaTests(unittest.TestCase):
    @classmethod
    def setUpClass(cls):
        cls.vpk = VPK.read_text(encoding="utf-8")
        cls.menu = MENU.read_text(encoding="utf-8")
        cls.helpers = HELPERS.read_text(encoding="utf-8")

    def test_original_automatic_rest_area_paths_remain(self):
        self.assertIn("function SpawnRaphaelSanctuary2()", self.vpk)
        self.assertIn('GetClassname().find("info_landmar")', self.vpk)
        self.assertIn('GetPropString(owneditem, "m_ModelName").find("medicalcabin")', self.vpk)
        self.assertIn("dir.medical_cabinet_sanctuary != 0", self.vpk)
        self.assertIn('GetClassname().find("trigger_final")', self.vpk)
        self.assertIn('AddThinkToEnt(owneditem, "SanctuaryThink")', self.vpk)

    def test_manual_anchor_uses_original_sanctuary_think_and_tracks_prop(self):
        manual = self.vpk.split("function ManualRestAreaToggle(entityIndex)", 1)[1].split(
            "function OnGameEvent_player_hurt(event)", 1
        )[0]
        active_spawn = self.vpk.split("function SpawnRaphaelSanctuary2()", 1)[1].split(
            "function ManualRestAreaPrune()", 1
        )[0]
        self.assertIn('SpawnEntityFromTable("info_landmark"', manual)
        self.assertIn('["kirin_manual_restarea_target"] <- target', manual)
        self.assertIn('dir.SpawnRaphaelSanctuary2()', manual)
        self.assertIn('"kirin_manual_restarea_target" in self.GetScriptScope()', active_spawn)
        self.assertIn("self.SetOrigin(manualTarget.GetOrigin())", active_spawn)
        self.assertIn('DoEntFire("!self", "SetParent", "!activator", 0.0, target, anchor)', manual)
        self.assertIn("manualTarget.IsValid()", active_spawn)

    def test_toggle_off_and_clear_all_remove_only_manual_anchors(self):
        manual_toggle = self.vpk.split("function ManualRestAreaToggle(entityIndex)", 1)[1].split(
            "function ManualRestAreaClearAll()", 1
        )[0]
        clear_all = self.vpk.split("function ManualRestAreaClearAll()", 1)[1].split(
            "function OnGameEvent_player_hurt(event)", 1
        )[0]
        self.assertIn('"kirin_manual_restarea_anchor" in targetScope', manual_toggle)
        self.assertIn('return "off"', manual_toggle)
        self.assertIn("dir.manual_restarea_anchors.remove(i)", manual_toggle)
        self.assertIn("dir.manual_restarea_anchors = []", clear_all)
        self.assertIn('DoEntFire("!self", "Kill"', clear_all)

    def test_spawn_cleanup_preserves_manual_rest_area_anchor_thinkers(self):
        spawn_cleanup = self.vpk.split("function SpawnRaphaelSanctuary2()", 1)[1].split(
            "function ManualRestAreaPrune()", 1
        )[0]
        self.assertIn('"kirin_manual_restarea_manual" in checkScope', spawn_cleanup)
        self.assertIn("if (!preserveManualAnchor)", spawn_cleanup)
        self.assertIn("AddThinkToEnt(checklandmark, null)", spawn_cleanup)

    def test_menu_toggle_uses_crosshair_target_and_vscript_bridge(self):
        self.assertIn('menu.AddItem("manual_restarea", "Manual Rest Area (Aim Prop)");', self.menu)
        self.assertIn('menu.AddItem("toggle_aim", "Toggle Aimed Prop ON/OFF");', self.menu)
        self.assertIn('menu.AddItem("clear_all", "Clear All Manual Areas");', self.menu)
        self.assertIn("KirinRestArea_ToggleAimedProp(client);", self.menu)
        self.assertIn("KirinRestArea_ClearManual(client);", self.menu)
        self.assertIn("GetClientAimTarget(client, false)", self.helpers)
        self.assertIn("ManualRestAreaToggle(%d)", self.helpers)
        self.assertIn("ManualRestAreaClearAll()", self.helpers)
        self.assertIn("RSCP_QueryScript(client, code, result, sizeof(result))", self.helpers)


if __name__ == "__main__":
    unittest.main()
