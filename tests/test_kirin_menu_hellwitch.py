"""Hellwitch menu exposes 100 expanded types and original/GREATER separately."""
from pathlib import Path
import unittest

ROOT = Path(__file__).resolve().parents[1]
S = (ROOT / "sourcemod/scripting/include/kirin_menu/menus_admin_infected.inc").read_text(encoding="utf-8")

class HellwitchMenuTests(unittest.TestCase):
    def test_main_menu_is_nested(self):
        self.assertIn('menu.AddItem("hellwitch", "Hellwitch");', S)
        self.assertIn('menu.AddItem("spawn", "Spawn Witch Types (102)"', S)
        self.assertIn('menu.AddItem("settings", "Witch Settings"', S)
        self.assertIn('menu.AddItem("check", "Check Integration")', S)
        self.assertNotIn('menu.AddItem("greater_witch"', S)

    def test_classic_and_88_new_variants_have_groups(self):
        self.assertIn('menu.AddItem("classic", "Classic 12 Variants"', S)
        for i, family in enumerate(["Cinder","Glacier","Volt","Blight","Leech","Wraith","Fury","Banshee"]):
            with self.subTest(family=family):
                self.assertIn(f'menu.AddItem("{i}", "{family} Witches (11 types)"', S)
        self.assertIn('int first = (family == -1) ? 1 : 13 + family * 11;', S)
        self.assertIn('int last = (family == -1) ? 12 : first + 10;', S)
        self.assertIn('witchType >= 1 && witchType <= 100', S)
        self.assertIn('FakeClientCommand(client, "sm_hellwitch %d", witchType);', S)

    def test_original_greater_and_two_percent_controls(self):
        self.assertIn('menu.AddItem("hell", "Hell Witch (Original)"', S)
        self.assertIn('menu.AddItem("greater", "Greater Hell Witch (Soul)"', S)
        self.assertIn('FakeClientCommand(client, "sm_hellwitch hell");', S)
        self.assertIn('FakeClientCommand(client, "sm_greaterwitch");', S)
        for key in ("hwr_witch_variants", "hwr_witch_variant_chance",
                    "hwr_witch_special_chance", "hwr_witch_variant_announce"):
            self.assertIn(key, S)
        self.assertIn('Menu_HellwitchNaturalChance(client);', S)
        self.assertIn('DisplayMenuRemembered(client, menu);', S)

    def test_variant_labels_have_no_duplicate_menu_numbers(self):
        begin = S.index("void Hellwitch_VariantLabel(")
        end = S.index("void Menu_HellwitchSpawn(", begin)
        block = S[begin:end]
        self.assertIn('Format(output, maxlen, "%s Witch"', block)
        self.assertIn('Format(output, maxlen, "%s %s Witch"', block)
        self.assertNotIn('"%d. ', block)
        self.assertIn('IntToString(witchType, id, sizeof(id));', S)
        self.assertIn('FakeClientCommand(client, "sm_hellwitch %d", witchType);', S)

    def test_integration_status_submenu_keeps_navigation(self):
        self.assertIn("void Menu_HellwitchIntegration(int client, bool fromSettings)", S)
        self.assertIn("public int Handler_HellwitchIntegration(", S)
        self.assertIn("Menu_HellwitchIntegration(client, false);", S)
        self.assertIn("Menu_HellwitchIntegration(client, true);", S)
        self.assertIn('menu.AddItem(fromSettings ? "refresh_settings" : "refresh_main"', S)
        self.assertIn('"return_settings" : "return_main"', S)
        self.assertIn('Hellwitch_ReturnFromIntegration(client, menu);', S)
        self.assertIn('else if (action == MenuAction_Cancel && KirinMenu_IsParentReturn(item))', S)
        self.assertIn("DisplayMenuRemembered(client, menu);", S)

if __name__ == "__main__":
    unittest.main()

