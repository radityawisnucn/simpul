#!/usr/bin/env python3
"""Tests for merge_disjoint.py (run by `make lint`)."""
import os
import sys
import unittest

sys.path.insert(0, os.path.dirname(__file__))
import merge_disjoint as m  # noqa: E402


class Lines(unittest.TestCase):
    def test_both_append_at_the_end(self):
        base = ["a", "b"]
        self.assertEqual(
            m.merge_lines(base, base + ["x"], base + ["y"]), ["a", "b", "x", "y"]
        )

    def test_both_insert_in_the_same_place_ours_first(self):
        merged = m.merge_lines(["a", "b"], ["a", "x", "b"], ["a", "y", "b"])
        self.assertEqual(merged, ["a", "x", "y", "b"])

    def test_the_same_insert_is_kept_once(self):
        self.assertEqual(m.merge_lines(["a"], ["a", "x"], ["a", "x"]), ["a", "x"])

    def test_neighbouring_rows_changed_by_each_side_merge(self):
        base = ["| T14 | old |", "| T15 | old |", "| T16 | old |", "| T17 | old |"]
        ours = ["| T14 | old |", "| T15 | old |", "| T16 | OURS |", "| T17 | old |"]
        theirs = ["| T14 | old |", "| T15 | THEIRS |", "| T16 | old |", "| T17 | old |"]
        self.assertEqual(
            m.merge_lines(base, ours, theirs),
            ["| T14 | old |", "| T15 | THEIRS |", "| T16 | OURS |", "| T17 | old |"],
        )

    def test_one_line_changed_by_both_is_left_alone(self):
        base = ["a", "b", "c"]
        self.assertIsNone(m.merge_lines(base, ["a", "X", "c"], ["a", "Y", "c"]))

    def test_an_insert_inside_a_changed_span_is_left_alone(self):
        base = ["a", "b", "c", "d"]
        self.assertIsNone(
            m.merge_lines(base, ["a", "B", "C", "d"], ["a", "b", "new", "c", "d"])
        )

    def test_an_insert_next_to_a_changed_line_merges(self):
        base = ["a", "b", "c"]
        self.assertEqual(
            m.merge_lines(base, ["a", "B", "c"], ["a", "b", "x", "c"]),
            ["a", "B", "x", "c"],
        )


BASE = '{\n  "@@locale": "en",\n  "one": "1",\n  "@one": {"a": 1},\n  "two": "2"\n}\n'


def arb(*entries):
    return "{\n" + ",\n".join(entries) + "\n}\n"


class Arb(unittest.TestCase):
    def test_both_add_keys_at_the_end(self):
        ours = BASE.replace('"two": "2"', '"two": "2",\n  "o": "O"')
        theirs = BASE.replace('"two": "2"', '"two": "2",\n  "t": "T"')
        merged = m.merge_arb(BASE, ours, theirs)
        self.assertEqual(
            merged,
            arb(
                '  "@@locale": "en"',
                '  "one": "1"',
                '  "@one": {"a": 1}',
                '  "two": "2"',
                '  "o": "O"',
                '  "t": "T"',
            ),
        )

    def test_a_multi_line_entry_keeps_its_shape(self):
        base = arb('  "a": "A"', '  "@a": {\n    "x": 1\n  }')
        ours = arb('  "a": "A"', '  "@a": {\n    "x": 1\n  }', '  "o": "O"')
        merged = m.merge_arb(base, ours, base)
        self.assertEqual(merged, ours)

    def test_a_changed_key_on_one_side_is_left_alone(self):
        ours = BASE.replace('"one": "1"', '"one": "uno"')
        theirs = BASE.replace('"two": "2"', '"two": "2",\n  "t": "T"')
        self.assertIsNone(m.merge_arb(BASE, ours, theirs))

    def test_a_removed_key_is_left_alone(self):
        ours = BASE.replace('  "one": "1",\n  "@one": {"a": 1},\n', "")
        self.assertIsNone(m.merge_arb(BASE, ours, BASE))

    def test_the_same_new_key_with_two_meanings_is_left_alone(self):
        ours = BASE.replace('"two": "2"', '"two": "2",\n  "k": "A"')
        theirs = BASE.replace('"two": "2"', '"two": "2",\n  "k": "B"')
        self.assertIsNone(m.merge_arb(BASE, ours, theirs))

    def test_the_same_new_key_with_one_meaning_is_kept_once(self):
        ours = BASE.replace('"two": "2"', '"two": "2",\n  "k": "A"')
        merged = m.merge_arb(BASE, ours, ours)
        self.assertEqual(merged.count('"k"'), 1)


if __name__ == "__main__":
    unittest.main()
