"""Keep the Atlas Break Ball model in Builder menu, precache and audit."""
from pathlib import Path
import unittest

SOURCE = Path(__file__).resolve().parents[1] / "sourcemod/scripting/Kirin Menu 2.0 - Builder Menu.sp"
MODEL = "models/props_unique/airport/atlas_break_ball.mdl"

class KirinBuilderAtlasTests(unittest.TestCase):
    @classmethod
    def setUpClass(cls):
        cls.source = SOURCE.read_text(encoding="utf-8")

    def test_menu_includes_break_ball_next_to_atlas(self):
        menu = self.source[self.source.index("void Menu_Props_Airport(int client)"):self.source.index("public int Handler_Props_Airport(")]
        self.assertIn(f'menu.AddItem("{MODEL}", "Airport Atlas Break Ball");', menu)
        self.assertLess(menu.index("models/props_unique/airport/atlas.mdl"), menu.index(MODEL))

    def test_audit_and_precache_include_model_once_each(self):
        audit = self.source[self.source.index("static const char g_sKirinPropAuditModels[][]"):self.source.index("static const char g_sKirinPropPrecache[][]")]
        precache = self.source[self.source.index("static const char g_sKirinPropPrecache[][]"):self.source.index("public Action Command_KirinBuilder")]
        self.assertEqual(audit.count(f'"{MODEL}"'), 1)
        self.assertEqual(precache.count(f'"{MODEL}"'), 1)
        self.assertGreaterEqual(self.source.count(f'"{MODEL}"'), 3)

if __name__ == "__main__":
    unittest.main()

