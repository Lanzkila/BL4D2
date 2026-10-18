"""Guard the ADL4D2 Single safezone-visual update in BL4D2 Modular.

v0.40.12.15 polygon/star (11..18), v0.40.12.16 upward firework (19).
Checks the full menu + runtime pairing, not just label strings.
"""
import pathlib
import re
import unittest

ROOT = pathlib.Path(__file__).resolve().parents[1]
INC = ROOT / "sourcemod" / "scripting" / "include" / "kirin_menu"

class SafezoneVisualSyncTests(unittest.TestCase):
    @classmethod
    def setUpClass(cls):
        cls.menu = (INC / "menus_safezone_world.inc").read_text(encoding="utf-8")
        cls.logic = (INC / "logic_safezone_world_display.inc").read_text(encoding="utf-8")
        cls.header = (INC / "header_state.inc").read_text(encoding="utf-8")
        cls.all = (INC / "kirin_menu_all.inc").read_text(encoding="utf-8")

    def test_max_style_matches_adl4d2_single(self):
        self.assertRegex(self.header, r"#define\s+KIRIN_SAFEZONE_VISUAL_MAX\s+20\b")
        self.assertIn("style <= KIRIN_SAFEZONE_VISUAL_MAX", self.menu)
        self.assertIn("DisplayMenuRemembered(client, menu)", self.menu)
        self.assertIn("RememberMenuPage(client, menu, item)", self.menu)

    def test_all_nineteen_visual_styles_remain_selectable(self):
        names = {
            11: "Triangle", 12: "Square", 13: "Pentagon", 14: "Hexagon",
            15: "Heptagon", 16: "Octagon", 17: "Decagon",
            18: "Star", 19: "Firework (Upward)", 20: "Rest Area Firework",
        }
        for style, name in names.items():
            with self.subTest(style=style):
                self.assertIn('case %d: strcopy(output, maxlen, "%s");' % (style, name), self.menu)

    def test_polygons_and_star_are_rendered(self):
        self.assertIn("void SafezoneDrawPolygonAt(", self.logic)
        for style, sides, star in [
            (11, 3, "false"), (12, 4, "false"), (13, 5, "false"),
            (14, 6, "false"), (15, 7, "false"), (16, 8, "false"),
            (17, 10, "false"), (18, 5, "true"),
        ]:
            with self.subTest(style=style):
                self.assertIn(
                    "case %d: SafezoneDrawPolygonAt(center, radius, color, %d, %s);" %
                    (style, sides, star), self.logic)

    def test_polygons_connect_all_edges_and_fill_endpoint_caps(self):
        # Adjacent line temp-entities share exact vertices and overlap both
        # endpoints; the last side must wrap back to corner zero.
        for source in (
            self.logic,
            (ROOT / "sourcemod" / "scripting" / "Kirin Menu 2.0.sp").read_text(encoding="utf-8"),
        ):
            with self.subTest(length=len(source)):
                begin = source.index("void SafezoneDrawPolygonAt(")
                end = source.index("void SafezoneDrawVisualStyleAt(", begin)
                segment = source[begin:end]
                self.assertIn("int next = (edge + 1) % vertices;", segment)
                self.assertIn("MakeVectorFromPoints(corners[edge], corners[next], direction);", segment)
                self.assertIn("corners[vertex][2] = center[2];", segment)
                self.assertIn("start[axis] = corners[edge][axis] - direction[axis] * overlap;", segment)
                self.assertIn("finish[axis] = corners[next][axis] + direction[axis] * overlap;", segment)
                self.assertIn("TE_SetupBeamPoints(start, finish", segment)
                self.assertIn("if (overlap > length * 0.12)", segment)

    def test_fireworks_have_spawn_and_cleanup(self):
        for code in (
            "void SafezoneSpawnFireworkAt(", "void SafezoneClearFireworks()",
            "g_iSafezoneVisualStyle == 19", "g_iSafezoneVisualStyle != 19",
            'OnUser1 !self:Kill::5.0:1',
        ):
            self.assertIn(code, self.logic)
        self.assertIn("SafezoneClearFireworks();", self.menu)
        for code in (
            "void SafezoneSpawnRestAreaFireworkAt(",
            'CreateEntityByName("info_particle_target")',
            'CreateEntityByName("info_particle_system")',
            'DispatchKeyValue(particle, "effect_name", "fireworks_01")',
            'DispatchKeyValue(particle, "cpoint1", targetName)',
            'OnUser1 !self:Kill::0.25:1',
            "restArea ? 1.0 : 3.0",
        ):
            self.assertIn(code, self.logic)
        single = (ROOT / "sourcemod" / "scripting" / "Kirin Menu 2.0.sp").read_text(encoding="utf-8")
        self.assertIn("#define KIRIN_SAFEZONE_VISUAL_MAX 20", single)
        self.assertIn('case 20: strcopy(output, maxlen, "Rest Area Firework");', single)
        self.assertIn("void SafezoneSpawnRestAreaFireworkAt(", single)

    def test_six_original_gameplay_modules_stay_in_modular(self):
        for name in ("drum", "cars", "gift", "c4", "firezone", "generator"):
            with self.subTest(module=name):
                self.assertIn('#include "part2/%s.inc"' % name, self.all)
                self.assertTrue((INC / "part2" / (name + ".inc")).is_file())
        self.assertIn('#include "part2/menu_hub.inc"', self.all)

if __name__ == "__main__":
    unittest.main()
