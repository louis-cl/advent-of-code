#!/usr/bin/env python3
import sys
from pathlib import Path


def solve(data):
    lines = data.strip().split('\n')
    result = 0
    # TODO: solve
    return result


if __name__ == '__main__':
    input_file = sys.argv[1] if len(sys.argv) > 1 else Path(__file__).parent / "input.txt"
    data = Path(input_file).read_text()
    print(solve(data))
