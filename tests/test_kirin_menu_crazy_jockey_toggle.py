"""Modular Crazy Jockey menu delegates ON/OFF to the real VPK backend."""
from pathlib import Path
import unittest

ROOT = Path(__file__).resolve().parents[1]
INC = ROOT / "sourcemod/scripting/include/kirin_menu"
VPK_SCRIPT = ROOT / "workshop/Crazy Special/Jockey/scripts/vscripts/crazy_jockey_toggle.nut"

class ModularCrazyJockeyToggleTests(unittest.TestCase):
    @classmethod
    def setUpClass(cls):
        cls.menu = (INC / "menus_display_movement_props.inc").read_text(encoding="utf-8")
        cls.helpers = (INC / "helpers_integrations.inc").read_text(encoding="utf-8")
        cls.vpk = VPK_SCRIPT.read_text(encoding="utf-8")

    def test_crazy_jockey_menu_offers_real_on_off(self):
        menu = self.menu.split("void Menu_CrazyJockeys(int client)", 1)[1].split("void Menu_CrazyJockeySpawn(int client)", 1)[0]
        self.assertIn('menu.AddItem("cj_toggle", toggleLabel, toggleReady ? ITEMDRAW_DEFAULT : ITEMDRAW_DISABLED);', menu)
        self.assertIn("CrazyJockey_GetToggleEnabled(client, crazyEnabled)", menu)
        self.assertIn("CrazyJockey_ToggleEnabled(client);", menu)
        self.assertIn('crazyEnabled ? "ON" : "OFF"', menu)

    def test_vpk_owned_state_and_cleanup_are_not_reimplemented(self):
        self.assertIn("::CrazyJockeyToggle.Enabled", self.helpers)
        self.assertIn("::CrazyJockeyToggle.Toggle();", self.helpers)
        self.assertIn("RSCP_QueryScript(", self.helpers)
        self.assertNotIn("CreateConVar(", self.helpers.split("bool CrazyJockey_GetToggleEnabled(",1)[1].split("void CrazyJockey_PrintIntegrationStatus(",1)[0])
        self.assertIn("::CrazyJockeyToggle.Save();", self.vpk)
        self.assertIn("::CrazyJockeyToggle.Cleanup(::CrazyJockeys)", self.vpk)
        self.assertIn("::CrazyJockeyToggle.Cleanup(::CrazyJokVIS)", self.vpk)

if __name__ == "__main__":
    unittest.main()
