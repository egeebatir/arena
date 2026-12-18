"""Tests for Zero-Token Zero-Miss Autopilot Orchestrator & 5-Section Report."""
import os
import sys
import unittest

FUTBOL_DIR = os.path.dirname(os.path.dirname(os.path.abspath(__file__)))
TOOLS_DIR = os.path.join(FUTBOL_DIR, "tools")
if TOOLS_DIR not in sys.path:
    sys.path.insert(0, TOOLS_DIR)

import eb_autopilot  # noqa: E402


class TestEBAutopilot(unittest.TestCase):
    def test_zero_miss_coverage_and_5_sections(self):
        payload = eb_autopilot.run_autopilot(skip_subtasks=True, with_tests=False, update_board=False)
        self.assertEqual(payload["skipped_count"], 0)
        self.assertEqual(len(payload["coverage"]["repos"]), 7)
        self.assertEqual(len(payload["coverage"]["social_channels"]), 5)
        self.assertTrue(payload["web_and_revenue"]["admob_guard_safe"])

        self.assertTrue(os.path.isfile(eb_autopilot.REPORT_MD_PATH))
        self.assertTrue(os.path.isfile(eb_autopilot.REPORT_JSON_PATH))

        with open(eb_autopilot.REPORT_MD_PATH, "r", encoding="utf-8") as fh:
            md = fh.read()
        self.assertNotIn("—", md)
        for heading in (
            "## 1. Yapılmış (Completed)",
            "## 2. Yapılacak (Active / Next Immediate Actions)",
            "## 3. Yapılması Planlanan (Planned Roadmap & Experiments)",
            "## 4. Yapılması Gereken Ama Yapılmamış (Overdue / Missed / Gaps)",
            "## 5. Kullanıcıdan Yetki / Karar Bekleyenler (Requires User Approval)",
        ):
            self.assertIn(heading, md)


if __name__ == "__main__":
    unittest.main()
