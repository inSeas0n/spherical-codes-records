# SPDX-License-Identifier: MIT
"""Unit and negative-control tests for spherical-codes-records verification."""
from __future__ import annotations

import json
import sys
import tempfile
import unittest
from pathlib import Path

ROOT = Path(__file__).resolve().parent.parent
sys.path.insert(0, str(ROOT / "scripts"))

import verify_codes as vc


class TestVerifyCodes(unittest.TestCase):
    def test_octahedron_exact_zero_and_1ulp_overshoot(self) -> None:
        with tempfile.TemporaryDirectory() as td:
            p_ok = Path(td) / "oct.txt"
            p_ok.write_text(
                "1,0,0\n-1,0,0\n0,1,0\n0,-1,0\n0,0,1\n0,0,-1\n",
                encoding="utf-8",
                newline="\n",
            )
            c12, norm_err = vc.exact_ceil12_cos(p_ok, 3, 6)
            self.assertEqual(c12, 0)
            self.assertEqual(norm_err, 0.0)

            p_bump = Path(td) / "oct_bump.txt"
            p_bump.write_text(
                "1,1e-13,0\n-1,0,0\n0,1,0\n0,-1,0\n0,0,1\n0,0,-1\n",
                encoding="utf-8",
                newline="\n",
            )
            c12_b, _ = vc.exact_ceil12_cos(p_bump, 3, 6)
            self.assertEqual(c12_b, 1)

    def test_negative_cosine_exact_ceiling_and_baseline_sign(self) -> None:
        with tempfile.TemporaryDirectory() as td:
            # Regular tetrahedron: exact max pairwise cosine = -1/3 -> ceil(-10^12 / 3) = -333_333_333_333
            p_tet = Path(td) / "tet.txt"
            p_tet.write_text(
                "1,1,1\n1,-1,-1\n-1,1,-1\n-1,-1,1\n",
                encoding="utf-8",
                newline="\n",
            )
            c12_tet, _ = vc.exact_ceil12_cos(p_tet, 3, 4)
            self.assertEqual(c12_tet, -333_333_333_333)

            # Exact antipodal pair: max pairwise cosine = -1
            p_anti = Path(td) / "anti.txt"
            p_anti.write_text("1,0,0\n-1,0,0\n", encoding="utf-8", newline="\n")
            c12_anti, _ = vc.exact_ceil12_cos(p_anti, 3, 2)
            self.assertEqual(c12_anti, -1_000_000_000_000)

            # Negative baseline parsing must preserve minus sign on -0.xxx
            p_base = Path(td) / "neg_plain.txt"
            p_base.write_text(
                "3,4,-0.333333333333\n3,6,0.000000000000\n",
                encoding="utf-8",
                newline="\n",
            )
            env = vc.parse_baseline(p_base)
            self.assertEqual(env[(3, 4)], -333_333_333_333)
            self.assertEqual(env[(3, 6)], 0)

    def test_zero_vector_nan_and_shape_mismatch_rejected(self) -> None:
        with tempfile.TemporaryDirectory() as td:
            p_zero = Path(td) / "zero.txt"
            p_zero.write_text("0,0,0\n1,0,0\n", encoding="utf-8", newline="\n")
            with self.assertRaises(ValueError):
                vc.exact_ceil12_cos(p_zero, 3, 2)

            with self.assertRaises(ValueError):
                vc.exact_ceil12_cos(p_zero, 3, 3)

            with self.assertRaises(ValueError):
                vc.exact_ceil12_cos(p_zero, 4, 2)

            p_nan = Path(td) / "nan.txt"
            p_nan.write_text("nan,0,0\n1,0,0\n", encoding="utf-8", newline="\n")
            with self.assertRaises(ValueError):
                vc.exact_ceil12_cos(p_nan, 3, 2)

            p_one = Path(td) / "one.txt"
            p_one.write_text("1,0,0\n", encoding="utf-8", newline="\n")
            with self.assertRaises(ValueError):
                vc.exact_ceil12_cos(p_one, 3, 1)

    def test_parse_baseline_monotone_and_gap_fill(self) -> None:
        with tempfile.TemporaryDirectory() as td:
            p = Path(td) / "plain.txt"
            p.write_text(
                "# header\n3,7,0.300000000000\n3,10,0.200000000000\n",
                encoding="utf-8",
                newline="\n",
            )
            env = vc.parse_baseline(p)
            self.assertEqual(env[(3, 10)], 200_000_000_000)
            # Monotone envelope tightens N=7 and fills gaps N=8,9 from M=10
            self.assertEqual(env[(3, 7)], 200_000_000_000)
            self.assertEqual(env[(3, 8)], 200_000_000_000)
            self.assertEqual(env[(3, 9)], 200_000_000_000)

    def test_internal_nonredundancy_rejects_same_and_cross_dim_dominance(self) -> None:
        # Valid strictly increasing same-dim and non-dominated cross-dim
        vc.check_internal_nonredundancy({8: [(398, 618), (400, 619)], 10: [(190, 426)]})

        # Same-dim dominance (larger N has <= cosine)
        with self.assertRaises(AssertionError):
            vc.check_internal_nonredundancy({8: [(398, 620), (400, 619)]})

        # Cross-dim dominance (lower D has >= N and <= cosine)
        with self.assertRaises(AssertionError):
            vc.check_internal_nonredundancy({8: [(200, 400)], 10: [(190, 426)]})

        # Duplicate (D, N) rejected
        with self.assertRaises(AssertionError):
            vc.check_internal_nonredundancy({8: [(398, 618), (398, 619)]})

    def test_forbidden_lean_token_hygiene(self) -> None:
        with tempfile.TemporaryDirectory() as td:
            p = Path(td) / "bad.lean"
            p.write_text(
                "-- comment mentioning sorry is fine\ntheorem t : True := by sorry\n",
                encoding="utf-8",
                newline="\n",
            )
            _, ok, _, detail = vc.check_lean_file(p, expect_fail=False)
            self.assertFalse(ok)
            self.assertIn("Forbidden Lean token", detail)

    def test_catalog_v1_1_0_schema_and_file_parity(self) -> None:
        cat = json.loads((ROOT / "data/catalog_v1.1.0.json").read_text(encoding="utf-8"))
        self.assertEqual(cat["version"], "1.1.0")
        self.assertEqual(cat["total_kkt_upload_ready"], 92)
        self.assertEqual(cat["total_kkt_v1_0_1"], 81)
        self.assertEqual(cat["total_kkt_v1_1_0_new"], 11)
        self.assertEqual(cat["total_tier2_nonredundant"], 63)
        self.assertEqual(cat["total_all_nonredundant"], 155)
        self.assertEqual(len(cat["kkt_upload_ready"]), 92)
        self.assertEqual(len(cat["dimensions"]), 13)
        new_rows = [r for r in cat["kkt_upload_ready"] if r["release"] == "1.1.0"]
        self.assertEqual(len(new_rows), 11)
        for r in new_rows:
            self.assertLessEqual(r["kkt_res"], 1e-9)
            self.assertLessEqual(r["comp_slack"], 1e-12)
            self.assertEqual(r["baseline_date"], "2026-12-11")
            self.assertTrue((ROOT / r["file"]).is_file())
            self.assertTrue((ROOT / r["lean_pos"]).is_file())
            self.assertTrue((ROOT / r["lean_neg"]).is_file())

    def test_catalog_v1_2_0_schema_and_file_parity(self) -> None:
        cat = json.loads((ROOT / "data/catalog_v1.2.0.json").read_text(encoding="utf-8"))
        self.assertEqual(cat["version"], "1.2.0")
        self.assertEqual(cat["total_kkt_upload_ready"], 105)
        self.assertEqual(cat["total_kkt_v1_0_1"], 81)
        self.assertEqual(cat["total_kkt_v1_1_0_new"], 11)
        self.assertEqual(cat["total_kkt_v1_2_0_new"], 13)
        self.assertEqual(cat["total_tier2_nonredundant"], 63)
        self.assertEqual(cat["total_all_nonredundant"], 168)
        self.assertEqual(len(cat["kkt_upload_ready"]), 105)
        self.assertEqual(len(cat["dimensions"]), 17)
        new_rows = [r for r in cat["kkt_upload_ready"] if r["release"] == "1.2.0"]
        self.assertEqual(len(new_rows), 13)
        for r in new_rows:
            self.assertLessEqual(r["kkt_res"], 1e-9)
            self.assertLessEqual(r["comp_slack"], 1e-12)
            self.assertEqual(r["baseline_date"], "2026-12-14")
            self.assertTrue((ROOT / r["file"]).is_file())
            self.assertTrue((ROOT / r["lean_pos"]).is_file())
            self.assertTrue((ROOT / r["lean_neg"]).is_file())


if __name__ == "__main__":
    unittest.main()
