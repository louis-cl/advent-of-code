(defn check [name actual expected]
  (cond
    (nil? expected) (printf "%s: %q" name actual)
    (not (deep= (freeze actual) (freeze expected)))
    (errorf "%s: got %q, expected %q" name actual expected)
    :ok))

(defn cell-edges [x y]
  [[:right x y]
   [:down x y]
   [:right (dec x) y]
   [:down x (dec y)]])

(def directions [:right :down :left :up])

(def traces
  {(chr "-") [[:right :left] 3]
   (chr "|") [[:down :up] 2]
   (chr "F") [[:right :down] 5]
   (chr "7") [[:down :left] 7]
   (chr "L") [[:right :up] 11]
   (chr "J") [[:left :up] 13]})

(def print-times
  (tabseq [[_ [open cost]] :pairs traces] open cost))

(defn grid->edges [grid]
  (def edges @{})
  (def width (length (first grid)))
  (def height (length grid))

  (for x 0 width
    (put edges [:down x -1] :off)
    (put edges [:down x (dec height)] :off))

  (for y 0 height
    (put edges [:right -1 y] :off)
    (put edges [:right (dec width) y] :off))

  (eachp [y row] grid
    (eachp [x tile] row
      (when-let [open (if (= tile (chr "#")) [] (get (get traces tile) 0))]
        (eachp [i key] (cell-edges x y)
          (def dir (get directions i))
          (put edges key (if (find |(= $ dir) open) :on :off))))))

  edges)

(defn repair-cell! [edges x y]
  (def keys (cell-edges x y))
  (def unknown (filter |(nil? (get edges $)) keys))
  (unless (empty? unknown)
    (def connected (count |(= :on (get edges $)) keys))
    (when-let [state (cond
                       (= connected 2) :off
                       (= (+ connected (length unknown)) 2) :on)]
      (each key unknown
        (put edges key state))
      true)))

(defn print-time [edges x y]
  (def connected
    (seq [[i key] :pairs (cell-edges x y) :when (= :on (get edges key))]
      (get directions i)))
  (if-let [cost (get print-times (tuple ;connected))]
    (* cost (+ 1 y (* 1000 x)))
    0))

(defn repair! [edges damaged]
  (var changed true)
  (while changed
    (set changed false)
    (each [x y] damaged
      (when (repair-cell! edges x y)
        (set changed true)))))

(defn board-print-time [edges cells]
  (var total 0)
  (each [x y] cells
    (+= total (print-time edges x y)))
  total)

(defn board-cells [grid keep?]
  (seq [[y row] :pairs grid [x tile] :pairs row :when (keep? tile)]
    [x y]))

(defn part1 [text]
  (def grid (string/split "\n" text))
  (def edges (grid->edges grid))
  (repair! edges (board-cells grid |(= $ (chr "."))))
  (board-print-time edges (board-cells grid |(not= $ (chr "#")))))

(defn edge-endpoints [[dir x y]]
  [[x y] (if (= dir :right) [(inc x) y] [x (inc y)])])

(defn root [parents cell]
  (if-let [parent (get parents cell)]
    (root parents parent)
    cell))

(defn rule-out-small-loops! [edges candidates cell-count]
  (def parents @{})
  (def sizes @{})
  (eachp [key state] edges
    (when (= state :on)
      (def [a b] (edge-endpoints key))
      (def ra (root parents a))
      (def rb (root parents b))
      (def sa (get sizes ra 1))
      (def sb (get sizes rb 1))
      (cond
        (= ra rb) (assert (= sa cell-count) "Found a loop that leaves out trace tiles")
        (< sa sb) (do (put parents ra rb) (put sizes rb (+ sa sb)))
        (do (put parents rb ra) (put sizes ra (+ sa sb))))))

  (var changed false)
  (each key candidates
    (when (nil? (get edges key))
      (def [a b] (edge-endpoints key))
      (def ra (root parents a))
      (when (and (= ra (root parents b)) (< (get sizes ra 1) cell-count))
        (put edges key :off)
        (set changed true))))
  changed)

(defn part2 [text]
  (def grid (string/split "\n" text))
  (def edges (grid->edges grid))
  (def cells (board-cells grid |(not= $ (chr "#"))))
  (def damaged (board-cells grid |(= $ (chr "."))))
  (def candidates
    (seq [[x y] :in damaged dir :in [:right :down]
          :when (nil? (get edges [dir x y]))]
      [dir x y]))
  (repair! edges damaged)
  (while (rule-out-small-loops! edges candidates (length cells))
    (repair! edges damaged))
  (assert (all |(not (nil? (get edges $))) candidates) "Repair stalled with unknown edges")
  (each [x y] cells
    (assert (= 2 (count |(= :on (get edges $)) (cell-edges x y)))
            "Trace does not have two connections"))
  (board-print-time edges cells))

(def small-sample
  (string/join ["...#.."
                "......"
                "F...F."
                "L..7.."
                "......"
                "...#.."] "\n"))

(check "part 1 partially repairable board" (part1 small-sample) 290521)

(let [sample (string/join ["F-7"
                           "|#|"
                           "L-J"] "\n")]
  (check "part 1 undamaged board" (part1 sample) 50104))

(def large-sample
  (string/join [".........."
                ".|.F..|..."
                "..|....-.."
                "...L.F-..J"
                "L...#...-."
                ".....-...|"
                "..7#L..|.."
                "|........."
                "..||..-.-."
                ".........."] "\n"))

(check "part 1 larger damaged board" (part1 large-sample) 1853455)

(check "part 2 small damaged board" (part2 small-sample) 662985)
(check "part 2 larger damaged board" (part2 large-sample) 2663193)

(let [input (string/trim (slurp "inputs/day09.txt"))]
  (check "part 1 input" (part1 input) 7988213261)
  (check "part 2 input" (part2 input) nil))