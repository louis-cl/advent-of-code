# Modeling
from dataclasses import dataclass

@dataclass
class Moon:
    pos: list
    vel: list

# Parsing
import re
def ints(s):
    return list(map(int, re.findall(r'-?\d+', s)))

def digits(s):
    return [int(c) for c in s if c.isdigit()]

# blocks = f.read().rstrip().split('\n\n')

# if input is valid python: eval to the rescue!

# Grid stuff
dirs = [1, -1, 1j, -1j]

def parse_grid(lines, value_mapper=lambda x: x):
    grid = {}
    for r, line in enumerate(lines):
        for c, char in enumerate(line):
            grid[c + r*1j] = value_mapper(char)
    return grid


def grid_bounds(grid_keys):
    xs = [int(p.real) for p in grid_keys]
    ys = [int(p.imag) for p in grid_keys]
    return min(xs), max(xs), min(ys), max(ys)


def print_grid(grid, default=' '):
    min_x, max_x, min_y, max_y = grid_bounds(grid.keys())
    for y in range(min_y, max_y + 1):
        print("".join(str(grid.get(x + y*1j, default)) for x in range(min_x, max_x + 1)))


def manhattan(a, b):
    if isinstance(a, complex):
        return int(abs(a.real - b.real) + abs(a.imag - b.imag))
    return sum(abs(p - q) for p, q in zip(a, b))


# tiles is a dict complex -> char
# top left is (0,0) -> x is row, y is column
# screen means         x is column, y is row
def draw(tiles, tileset=None, screen=False):
    max_y = int(max(z.imag for z in tiles.keys()))
    max_x = int(max(z.real for z in tiles.keys()))

    def tile(t):
        return tileset.get(t, t) if tileset else t
        
    if screen:
        for y in range(max_y+1):
            for x in range(max_x+1):
                z = complex(x,y)
                if z in tiles:
                    print(tile(tiles[z]), end='')
                else:
                    print(' ', end='')
            print()
    else:
        for x in range(max_x+1):
            for y in range(max_y+1):
                z = complex(x,y)
                if z in tiles:
                    print(tile(tiles[z]), end='')
                else:
                    print(' ', end='')
            print()



# Counting and math
from collections import Counter
Counter('hello world').most_common()

from math import gcd 
from functools import reduce

def lcm(denominators):
    return reduce(lambda a,b: a*b // gcd(a,b), denominators)

def chinese_remainder(moduli, residues):
    """
    Solves x = residues[i] mod moduli[i].
    """
    total_prod = reduce(lambda x, y: x*y, moduli)
    total_sum = 0
    for n_i, a_i in zip(moduli, residues):
        p = total_prod // n_i
        total_sum += a_i * pow(p, -1, n_i) * p
    return total_sum % total_prod


from itertools import combinations, permutations, combinations_with_replacement, product, groupby
combinations('ABC', 2)  # AB, AC, BC
permutations('ABC', 2)  # AB, AC, BA, BC, CA, CB
combinations_with_replacement('ABC', 2)  # AA, AB, AC, BB, BC, CC
product('ABC', '12')  # A1, A2, B1, B2, C1, C2
groupby('AAABBBCCDAABBB')  # AAA, BBB, CC, D, AA, BBB

from collections import deque
from itertools import islice
def sliding_window(iterable, n):
    # sliding_window('ABCDEFG', 4) → ABCD BCDE CDEF DEFG
    iterator = iter(iterable)
    window = deque(islice(iterator, n - 1), maxlen=n)
    for x in iterator:
        window.append(x)
        yield tuple(window)

import functools
@functools.cache
def this_has_a_cache (a):
    return a + 1


# GRAPH

from collections import deque

def bfs(start, goal_fn, neighbor_fn):
    """Generic BFS. Returns distance or None."""
    q = deque([(start, 0)])
    seen = {start}
    while q:
        curr, dist = q.popleft()
        if goal_fn(curr): return dist
        for n in neighbor_fn(curr):
            if n not in seen:
                seen.add(n)
                q.append((n, dist + 1))
    return None

import itertools
import heapq

def dijkstra(start, goal_fn, neighbor_cost_fn):
    """
    Generic Dijkstra. 
    neighbor_cost_fn(curr) -> list of (neighbor, cost)
    """
    # Heap stores (cost, tie_breaker, state)
    # tie_breaker ensures unique comparison if state is not comparable
    pq = [(0, 0, start)]
    min_dists = {start: 0}
    counter = itertools.count() 
    
    while pq:
        cost, _, curr = heapq.heappop(pq)
        
        if cost > min_dists.get(curr, float('inf')): continue
        if goal_fn(curr): return cost
        
        for neighbor, weight in neighbor_cost_fn(curr):
            new_cost = cost + weight
            if new_cost < min_dists.get(neighbor, float('inf')):
                min_dists[neighbor] = new_cost
                heapq.heappush(pq, (new_cost, next(counter), neighbor))
    return float('inf')



class UnionFind:
    def __init__(self, size):
        self.parent = list(range(size))
    
    def find(self, i):
        if self.parent[i] != i:
            self.parent[i] = self.find(self.parent[i])
        return self.parent[i]
    
    def unite(self, i, j):
        irep = self.find(i)
        jrep = self.find(j)
        if irep != jrep:
            self.parent[irep] = jrep
            return True
        return False
