(defn parse-line [line]
  (peg/match ~(any (+ (number :d+) 1)) line))

(defn check [name actual expected]
  (cond
    (nil? expected) (printf "%s: %q" name actual)
    (not (deep= actual expected))
    (printf "FAIL %s: got %q, expected %q" name actual expected)))

(each [line expected] [["3-1"     @[3 1]]
                       ["3-1,2,6" @[3 1 2 6]]]
  (check (string "parse " line) (parse-line line) expected))

(defn connect-line [grid [node & neighbors]]
  (each n neighbors
    (put-in grid [node n] true)
    (put-in grid [n node] true))
  grid)

(defn parse-grid [text]
  (->> text
       (string/split "\n")
       (map parse-line)
       (reduce connect-line @{})))

(defn corners [grid]
  (seq [[k ns] :pairs grid
        :when (= 2 (length ns))] 
    k))

(defn bfs-distances [grid starts]
  (def dist (tabseq [start :in starts] start 0))
  (var frontier starts)
  (while (not (empty? frontier))
    (def next-frontier @[])
    (each node frontier
      (def n-dist (inc (get dist node)))
      (each n (keys (get grid node))
        (unless (has-key? dist n)
          (put dist n n-dist)
          (array/push next-frontier n))))
    (set frontier next-frontier))
  dist)

# do we have a full square grid? input has 1681 = 41*41, very likely
# if so, it is dense cause "every light is connected ortho"
# corners have deg 2, borders 3, inside 4
# center is the last point visited by BFS starting on all corners,
# i.e. the one farthest from its nearest corner
(defn part1 [text]
  (def grid (parse-grid text))
  (def dist (bfs-distances grid (corners grid)))
  (reduce2 (fn [best id]
             (if (> (dist id) (dist best)) id best))
           (keys dist)))

# if we measure distances from 2 corners we can triangulate
# pick one corner as origin (0,0) and a side as (N,0)
# then for any (x,y) in the grid
# dist((x,y), (0,0)) = do = x + y
# dist((x,y), (N,0)) = ds = (N-x) + y
# y = (do + ds - N) / 2
# x = do - y  
(defn make-coords [grid]
  (def [origin & cs] (corners grid))
  (def dists (bfs-distances grid [origin]))
  (def side (first (sort-by dists (array ;cs))))
  (def N (dists side))
  (def dists-side (bfs-distances grid [side]))
  (fn [id]
    (def d0 (dists id))
    (def dS (dists-side id))
    (def y (/ (- (+ d0 dS) N) 2))
    [(- d0 y) y]))

(def orientations
  [(fn [[x y]] [x y])
   (fn [[x y]] [(- y) x])
   (fn [[x y]] [(- x) (- y)])
   (fn [[x y]] [y (- x)])
   (fn [[x y]] [x (- y)])
   (fn [[x y]] [(- x) y])
   (fn [[x y]] [y x])
   (fn [[x y]] [(- y) (- x)])])

(defn make-transform [orient from [tx ty]]
  (def [x0 y0] (orient from))
  (def dx (- tx x0))
  (def dy (- ty y0))
  (fn [point]
    (def [x y] (orient point))
    [(+ x dx) (+ y dy)]))

(defn part2 [text lights3 target]
  (def grid (parse-grid text))
  (def to-coord (make-coords grid))
  (def local-lights (map to-coord [1 2 3]))
  (def transforms
    (map |(make-transform $ (local-lights 0) (lights3 0)) orientations))
  (def transform
    (find |(deep= (tuple ;(map $ local-lights)) lights3) transforms))
  (transform (to-coord target)))

(let [sample (string/trim (slurp "inputs/day06.sample.txt"))]
  (check "part 1 sample" (part1 sample) 6)
  (check "part 2 sample" (part2 sample [[11 20] [10 22] [12 20]] 7) [12 22]))

(let [input (string/trim (slurp "inputs/day06.txt"))]
   (check "part 1 input" (part1 input) 1252)
   (check "part 2 input" (part2 input [[47 30] [29 59] [56 35]] 2026) [42 40]))
