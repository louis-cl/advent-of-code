import sys
from dataclasses import dataclass
import re
import numpy as np


def ints(s):
    return list(map(int, re.findall(r'\d+', s)))

@dataclass
class Machine:
    # objective[i] = target jolts for counter i
    objective: np.ndarray # N
    # buttons[i][j] = 1 if counter i is increased by button j
    buttons: np.ndarray # NxM

# [.##.] (3) (1,3) (2) (2,3) (0,2) (0,1) {3,5,4,7}
def parse(line):
    parts = line.strip().split(' ')
    
    obj = np.array(ints(parts[-1].strip()[1:-1]))
    buttons = np.zeros((len(obj), len(parts)-2), dtype=int)    
    for j, b in enumerate(parts[1:-1]):
        for i in ints(b):
            buttons[i][j] = 1
    
    return Machine(objective=obj, buttons=buttons)


def gauss(A):
    rows, cols = A.shape
    print(A)
    for c in range(cols):
        # find a row with non zero value in column c
        possible_rows = A[c:, c].nonzero()[0] + c
        if len(possible_rows) == 0:
            raise ValueError("No solution possible")
        best_row = possible_rows[np.sum(A[possible_rows, :-1] == 0, axis=1).argmax()]
        print("picked row", best_row, "for col", c)
        # swap it to the top
        A[[c, best_row]] = A[[best_row, c]]
        # make sure it's positive
        if A[c][c] < 0:
            A[c] = -A[c]
        print("swapped")
        print(A)
        # reduce the other rows to get zeros
        for r in range(c+1, rows):
            if A[r][c] == 0: continue
            A[r] = A[r]*A[c][c] - A[c]*A[r][c]
        print("column reduced")
        print(A)

    # for r in range(rows):
    #     # Make the diagonal contain all 1's
    #     if A[r][r] == 0:
    #         for r2 in range(r+1, rows):
    #             if A[r2][r] == 1:
    #                 A[[r, r2]] = A[[r2, r]]
    #                 break
    #     for r2 in range(r+1, rows):
    #         if A[r2][r] == 1:
    #             A[r2] = (A[r2] + A[r]) % 2


def solve(machine):
    # min(sum(x)) where M * x = t where x >= 0
    # print(machine.buttons)
    extended = np.hstack([machine.buttons, machine.objective.reshape(-1,1)])
    gauss(extended)
    print("\n======================\n")
    return 0


if __name__ == '__main__':
    with open(sys.argv[1], 'r') as f:
        lines = f.readlines()
    
    machines = [parse(line) for line in lines if line.strip()]
    sol = sum(map(solve, machines))
    print(sol)