(defn parse-line [line]
  (peg/match ~(any (+ (number :d+) 1)) line))

(defn check [name actual expected]
  (cond
    (nil? expected) (printf "%s: %q" name actual)
    (not (deep= actual expected))
    (printf "FAIL %s: got %q, expected %q" name actual expected)))

(each [line expected] [["3-1"      [3 1]]
                       ["3-1,2,6"] [3 1 2 6]]
  (check (string "parse " line) (parse-line line) expected))


(defn parse-grid
  "Output is a adj list 3 -> [1,2,5]"
  [text]
  (->> text
       (string/split "\n")
       (map parse-line)))

(defn connect [grid a b]
  (def next-a (get grid a @[]))
  (unless (index-of b next-a) (array/push next-a b))
  (put grid a next-a))

(defn connect-line [grid [node & neighbors]]
  (def adj (get grid node @[]))
  (each n neighbors
    (connect grid node n)
    (connect grid n node))
  grid)

(defn bfs-last [grid starts]
  (def seen (tabseq [x :in starts] x true))
  (var frontier starts)
  (var last-frontier frontier)
  (while (not (empty? frontier))
    (set last-frontier frontier)
    (def next-frontier @[])
    (each node frontier
      (each n (get grid node)
        (unless (has-key? seen n)
          (put seen n true)
          (array/push next-frontier n))))
    (set frontier next-frontier))
  (first last-frontier))


(defn corners [grid]
  (seq [[k ns] :pairs grid
        :when (= 2 (length ns))] 
    k))

# do we have a full square grid? input has 1681 = 41*41, very likely
# if so, it is dense cause "every light is connected ortho"
# corners have deg 2, borders 3, inside 4
# center is the last point visited by BFS starting on all corners
(defn part1 [text]
  (def grid (->> text
                 parse-grid
                 (reduce connect-line @{})))
  (bfs-last grid (corners grid)))

(defn bfs-distances [grid start]
  (def dist @{start 0})
  (var frontier [start])
  (while (not (empty? frontier))
    (def next-frontier @[])
    (each node frontier
      (def n-dist (inc (get dist node)))
      (each n (get grid node)
        (unless (has-key? dist n)
          (put dist n n-dist)
          (array/push next-frontier n))))
    (set frontier next-frontier))
  dist)

# if we measure distances from 2 corners we can triangulate
# pick one corner as origin (0,0) and a side as (N,0)
# then for any (x,y) in the grid
# dist((x,y), (0,0)) = do = x + y
# dist((x,y), (N,0)) = ds = (N-x) + y
# y = (do + ds - N) / 2
# x = do - y  
(defn make-coords [grid]
  (def [origin & cs] (corners grid))
  (def dists (bfs-distances grid origin))
  (def side (first (sort-by |(get dists $) (array ;cs))))
  (def N (get dists side))
  (def dists-side (bfs-distances grid side))
  (fn [id]
    (def d0 (get dists id))
    (def dS (get dists-side id))
    (def y (/ (- (+ d0 dS) N) 2))
    [(- d0 y) y])
)

(def orientations
  [(fn [[x y]] [x y])
   (fn [[x y]] [(- y) x])
   (fn [[x y]] [(- x) (- y)])
   (fn [[x y]] [y (- x)])
   (fn [[x y]] [x (- y)])
   (fn [[x y]] [(- x) y])
   (fn [[x y]] [y x])
   (fn [[x y]] [(- y) (- x)])])

(defn make-transform [orient from to]
  (def [x0 y0] (orient from))
  (def [tx ty] to)
  (def dx (- tx x0))
  (def dy (- ty y0))
  (fn [point]
    (def [x y] (orient point))
    [(+ x dx) (+ y dy)]))

(defn part2 [text lights3 target]
  (def grid (->> text
                 parse-grid
                 (reduce connect-line @{})))
  (def to-coord (make-coords grid))
  (def local-lights (map to-coord [1 2 3]))
  (def orientation
    (find (fn [orient]
            (def transform (make-transform orient (local-lights 0) (lights3 0)))
            (deep= (tuple ;(map transform local-lights)) lights3))
          orientations))
  ((make-transform orientation (local-lights 0) (lights3 0)) (to-coord target)))

(let [sample (string/trim (slurp "inputs/day06.sample.txt"))]
  (check "part 1 sample" (part1 sample) 6)
  (check "part 2 sample" (part2 sample [[11 20] [10 22] [12 20]] 7) [12 22]))

(let [input (string/trim (slurp "inputs/day06.txt"))]
   (check "part 1 input" (part1 input) 1252)
   (check "part 2 input" (part2 input [[47 30] [29 59] [56 35]] 2026) [42 40]))
