"""Smoke tests for the MaBoSS cell-cycle demo model.

These tests exercise the same native engine lifecycle used by the CC3D demo:
load the demo network and run configuration, inspect node state, advance the
simulation, and release the engine.  Set ``CC3D_MABOSS_DEMO_DIR`` to the
directory containing ``cellcycle.bnd`` and ``cellcycle_runcfg.cfg`` before
running the tests.
"""

import gc
import os
from pathlib import Path
import unittest


_demo_dir_value = os.environ.get("CC3D_MABOSS_DEMO_DIR")
DEMO_DIR = Path(_demo_dir_value) if _demo_dir_value else None


@unittest.skipUnless(
    DEMO_DIR is not None and DEMO_DIR.is_dir(),
    "set CC3D_MABOSS_DEMO_DIR to the MaBoSSCellCycle/Simulation directory",
)
class TestMaBoSSCellCycleDemo(unittest.TestCase):
    @classmethod
    def setUpClass(cls):
        from cc3dext import MaBoSSCC3DPy

        cls.maboss = MaBoSSCC3DPy
        cls.bnd_file = DEMO_DIR / "cellcycle.bnd"
        cls.cfg_file = DEMO_DIR / "cellcycle_runcfg.cfg"
        if not cls.bnd_file.is_file() or not cls.cfg_file.is_file():
            raise unittest.SkipTest(
                "the configured MaBoSS demo directory does not contain "
                "cellcycle.bnd and cellcycle_runcfg.cfg"
            )

    def make_engine(self):
        return self.maboss.CC3DMaBoSSEngine(
            str(self.bnd_file),
            str(self.cfg_file),
            0.02,
            12345,
            False,
        )

    def test_cell_cycle_model_loads_and_steps(self):
        engine = self.make_engine()
        try:
            self.assertAlmostEqual(engine.time, 0.0)
            self.assertTrue(engine["CycD"].state)
            self.assertFalse(engine["CycE"].state)
            self.assertTrue(engine["Rb"].istate)

            for _ in range(100):
                engine.step()

            self.assertAlmostEqual(engine.time, 2.0)
            self.assertEqual(
                tuple(
                    bool(engine[node].state)
                    for node in (
                        "Cdc20",
                        "cdh1",
                        "CycA",
                        "CycB",
                        "CycD",
                        "CycE",
                        "E2F",
                        "p27",
                        "Rb",
                        "UbcH10",
                    )
                ),
                (False, True, False, False, True, True, True, False, False, False),
            )
            self.assertIsNotNone(engine.network)
            self.assertIsNotNone(engine.run_config)
        finally:
            del engine
            gc.collect()

    def test_engine_container_adds_steps_and_removes_engine(self):
        engine = self.make_engine()
        container = self.maboss.CC3DMaBoSSEngineContainer()
        try:
            container.addEngine(engine, 1, "cell_cycle")
            engines = container.getEnginesByName("cell_cycle")
            self.assertIn(1, engines)

            for _ in range(10):
                container.step(0.02)
            self.assertAlmostEqual(engine.time, 0.2)

            container.remEngine(1, "cell_cycle")
            self.assertNotIn(1, container.getEnginesByName("cell_cycle"))
        finally:
            del container
            del engine
            gc.collect()


if __name__ == "__main__":
    unittest.main()
