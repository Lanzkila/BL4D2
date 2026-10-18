"""Validate the Modular Hellwitch nested menu and original plugin command IDs."""
from pathlib import Path
import unittest

ROOT = Path(__file__).resolve().parents[1]
INC = ROOT / "sourcemod/scripting/include/kirin_menu/menus_admin_infected.inc"
NAMES = [
    "Ember", "Frost", "Storm", "Plague", "Blood", "Shadow",
    "Berserker", "Siren", "Grave", "Void", "Queen", "Soul",
]


class HellwitchModularMenuTests(unittest.TestCase):
    @classmethod
    def setUpClass(cls):
        cls.menu = INC.read_text(encoding="utf-8")
        cls.block = cls.menu.split("void Menu_Hellwitch(int client)", 1)[1].split("void Menu_Spawn(int client)", 1)[0]

    def test_main_menu_uses_submenus_not_single_greater_button(self):
        self.assertIn('menu.AddItem("hellwitch", "Hellwitch");', self.menu)
        self.assertIn('Menu_Hellwitch(client);', self.menu)
        self.assertIn('menu.AddItem("spawn", "Spawn Witch Types (14)"', self.block)
        self.assertIn('menu.AddItem("settings", "Witch Settings"', self.block)
        self.assertIn('menu.AddItem("check", "Check Integration")', self.block)
        self.assertIn('menu.AddItem("hell", "Hell Witch (Original)"', self.block)
        self.assertIn('menu.AddItem("greater", "Greater Hell Witch"', self.block)
        self.assertNotIn('menu.AddItem("greater_witch"', self.menu)

    def test_all_twelve_hellwitch_variants_have_correct_ids(self):
        for i, name in enumerate(NAMES, 1):
            with self.subTest(name=name):
                self.assertIn(f'menu.AddItem("{i}", "{name} Witch"', self.block)

    def test_original_hellwitch_command_and_settings(self):
        self.assertIn('FakeClientCommand(client, "sm_hellwitch %s", info);', self.block)
        self.assertIn('FakeClientCommand(client, "sm_greaterwitch");', self.block)
        for cvar in ("hwr_witch_variants", "hwr_witch_variant_chance", "hwr_witch_variant_announce"):
            self.assertIn(cvar, self.block)
        self.assertIn("Menu_HellwitchChance(client);", self.block)
        self.assertIn("DisplayMenuRemembered(client, menu);", self.block)


if __name__ == "__main__":
    unittest.main()
