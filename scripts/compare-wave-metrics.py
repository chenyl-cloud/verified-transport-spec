"""Compare floating-point trajectory metrics with explicit tolerances."""
import json
import math
import sys
from pathlib import Path


def match(expected, actual):
    if type(expected) is not type(actual):
        return False
    if isinstance(expected, float):
        return math.isclose(expected, actual, rel_tol=1e-10, abs_tol=1e-12)
    return expected == actual


def compare(reference, observed):
    expected = json.loads(reference.read_text())
    actual = json.loads(observed.read_text())
    if len(expected) != len(actual):
        raise ValueError(f"trajectory count: expected {len(expected)}, got {len(actual)}")
    for row, (baseline, result) in enumerate(zip(expected, actual), start=1):
        if baseline.keys() != result.keys():
            raise ValueError(f"trajectory {row}: inconsistent fields")
        for field, value in baseline.items():
            got = result[field]
            if not match(value, got):
                raise ValueError(f"trajectory {row}, {field}: expected {value!r}, got {got!r}")
    print(f"Matched {len(expected)} trajectory metric records.")


if __name__ == "__main__":
    expected, actual = map(Path, sys.argv[1:])
    compare(expected, actual)
