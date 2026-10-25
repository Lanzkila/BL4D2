"""Regression checks for Kirin Menu 2.0 lazy runtime workers."""
import pathlib
import unittest

BUILDER = pathlib.Path(__file__).resolve().parents[1] / "sourcemod/scripting/Kirin Menu 2.0 - Builder Menu.sp"

class LazyWorkersTests(unittest.TestCase):
    def read(self, name):
        return BUILDER.read_text(encoding="utf-8")

    def test_c4_has_three_independently_sleeping_workers(self):
        s = self.read("c4.inc")
        for t in ("KMC4_RuntimeNeedsThink()", "KMC4_RuntimeNeedsHud()",
                  "KMC4_RuntimeNeedsBot()", "KMC4_RuntimeRefresh();",
                  "KMC4_g_hThink = null;", "KMC4_g_hHud = null;",
                  "KMC4_g_hBot = null;", "KMC4_RuntimeStop();"):
            self.assertIn(t, s)

    def test_firezone_workers_require_enabled_zone(self):
        s = self.read("firezone.inc")
        for t in ("KMFZ_RuntimeNeeded()", "KMFZ_RuntimeStop()", "KMFZ_RuntimeRefresh();",
                  "KMFZ_g_bMasterActive", "KMFZ_g_bZoneEnabled[zone]"):
            self.assertIn(t, s)

    def test_generator_requires_existing_objectives(self):
        s = self.read("generator.inc")
        for t in ("KMGEN_RuntimeNeeded()", "KMGEN_g_bUsed[i]",
                  "KMGEN_RuntimeRefresh();", "KMGEN_g_cvBotRunner.BoolValue"):
            self.assertIn(t, s)

    def test_drum_worker_waits_for_fire_and_preserves_afterburn(self):
        s = self.read("drum.inc")
        for t in ("KMD_RuntimeNeeded()", "KMD_RuntimeRefresh();",
                  "KMD_g_SpillUsed[i]", "KMD_g_BurnTargetRef[i]"):
            self.assertIn(t, s)

if __name__ == "__main__":
    unittest.main()

