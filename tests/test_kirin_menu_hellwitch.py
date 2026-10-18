"""Check that Hellwitch offers all plugin-backed variants and real settings."""
from pathlib import Path
import unittest

ROOT = Path(__file__).resolve().parents[1]
SOURCE_PATH = ROOT / "sourcemod/scripting/include/kirin_menu/menus_admin_infected.inc"
NAMES = [
    ("hell", "Hell Witch (Original)"),
    ("1", "Ember Witch"), ("2", "Frost Witch"), ("3", "Storm Witch"),
    ("4", "Plague Witch"), ("5", "Blood Witch"), ("6", "Shadow Witch"),
    ("7", "Berserker Witch"), ("8", "Siren Witch"), ("9", "Grave Witch"),
    ("10", "Void Witch"), ("11", "Queen Witch"), ("12", "Soul Witch"),
    ("greater", "Greater Hell Witch"),
]

class HellwitchMenuTests(unittest.TestCase):
    @classmethod
    def setUpClass(cls):
        cls.source = SOURCE_PATH.read_text(encoding="utf-8")

    def test_infected_menu_has_hellwitch_main_page(self):
        self.assertIn('menu.AddItem("hellwitch", "Hellwitch");', self.source)
        self.assertIn('Menu_Hellwitch(client);', self.source)
        self.assertNotIn('menu.AddItem("greater_witch"', self.source)
        self.assertIn('menu.AddItem("spawn", "Spawn Witch Types (14)"', self.source)
        self.assertIn('menu.AddItem("settings", "Witch Settings"', self.source)

    def test_spawn_submenu_matches_all_fourteen_backends(self):
        spawn = self.source.split("void Menu_HellwitchSpawn(int client)", 1)[1].split("public int Handler_HellwitchSpawn(", 1)[0]
        for key, name in NAMES:
            with self.subTest(key=key):
                self.assertIn(f'menu.AddItem("{key}", "{name}"', spawn)
        handler = self.source.split("public int Handler_HellwitchSpawn(", 1)[1].split("void Menu_HellwitchSettings(", 1)[0]
        self.assertIn('FakeClientCommand(client, "sm_hellwitch %s", info);', handler)
        self.assertIn('FakeClientCommand(client, "sm_greaterwitch");', handler)
        self.assertIn('KirinExternal_CommandReady("sm_hellwitch")', handler)
        self.assertIn('KirinExternal_CommandReady("sm_greaterwitch")', handler)

    def test_settings_use_hellwitch_original_cvars(self):
        settings = self.source.split("void Menu_HellwitchSettings(int client)", 1)[1].split("public int Handler_HellwitchChance(", 1)[0]
        for key in ("hwr_witch_variants", "hwr_witch_variant_chance",
                    "hwr_witch_variant_announce"):
            self.assertIn(f'FindConVar("{key}")', self.source)
        self.assertIn('cvar.SetInt(cvar.IntValue == 0 ? 1 : 0);', settings)
        self.assertIn('chance.SetInt(StringToInt(info));', settings)
        self.assertNotIn("CreateConVar(", settings)

if __name__ == "__main__":
    unittest.main()
