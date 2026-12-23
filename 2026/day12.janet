(defn check [name actual expected]
  (cond
    (nil? expected) (printf "%s: %q" name actual)
    (not (deep= (freeze actual) (freeze expected)))
    (errorf "%s: got %q, expected %q" name actual expected)
    :ok))

(defn parse-room [text]
  (def [header plan shape] (string/split "\n\n" text))
  [(header 6) (string/split "\n" plan) (string/split "\n" shape)])

(defn parse [text]
  (def recursive @{})
  (def mundane @{})
  (each [name plan shape] (map parse-room (string/split "\n\n\n" (string/trim text)))
    (put recursive name plan)
    (put mundane name shape))
  {:recursive recursive :mundane mundane})

(def directions [[-1 0] [0 1] [1 0] [0 -1]])

(defn move [[row col] [dr dc]]
  [(+ row dr) (+ col dc)])

(defn in-bounds? [size [row col]]
  (and (<= 0 row) (< row size) (<= 0 col) (< col size)))

(defn distances-from [neighbors start]
  (def best @{start 0})
  (def queue @[start])
  (def pending @{start true})
  (each node queue
    (put pending node nil)
    (each [target cost] (neighbors node)
      (def distance (+ (best node) cost))
      (when (< distance (get best target math/inf))
        (put best target distance)
        (unless (pending target)
          (put pending target true)
          (array/push queue target)))))
  best)

(defn gate-distances [gates neighbors gate start]
  (def best (distances-from neighbors start))
  (tabseq [[other target] :pairs gates
           :let [distance (best target)]
           :when (and (not= gate other) distance)]
    other distance))

(defn summarize [gates neighbors]
  # Only keep gates that connect to another gate on this block's boundary.
  (tabseq [[gate start] :pairs gates
           :let [exits (gate-distances gates neighbors gate start)]
           :when (not (empty? exits))]
    gate exits))

(defn summarize-mundane [rows]
  (def size (length rows))
  (def mid (div size 2))
  (def edge (dec size))
  (def gates
    (tabseq [[side pos] :pairs [[0 mid] [mid edge] [edge mid] [mid 0]]]
      [side mid] pos))
  (defn neighbors [pos]
    (seq [delta :in directions
          :let [next (move pos delta)]
          :when (and (in-bounds? size next) (= (get-in rows next) (chr ".")))]
      [next 1]))
  (summarize gates neighbors))

(defn summarize-recursive [plan children span]
  (def size (length plan))
  (def graph
    (tabseq [[row line] :pairs plan
             [col name] :pairs line
             [gate exits] :pairs (children name)]
      [row col gate]
      (seq [[other cost] :pairs exits] [[row col other] cost])))
  (def gates @{})
  (eachp [node edges] graph
    (def [row col [side offset]] node)
    (def next (move [row col] (directions side)))
    (if (in-bounds? size next)
      (let [other [;next [(mod (+ side 2) 4) offset]]]
        (when (graph other)
          (array/push edges [other 1])))
      (let [index (if (even? side) col row)]
        (put gates [side (+ (* index span) offset)] node))))
  (summarize gates graph))

(defn across [summary]
  (def distances
    (seq [[[side _] exits] :pairs summary :when (= side 3)
          [[other _] distance] :pairs exits :when (= other 1)]
      distance))
  (assert (not (empty? distances)) "No west-to-east path")
  (min ;distances))

(defn solve [text expansions]
  (def {:recursive recursive :mundane mundane} (parse text))
  (def root (chr "T"))
  (def size (length (recursive root)))
  (var span (length (mundane root)))
  (var summaries
    (tabseq [[name rows] :pairs mundane] name (summarize-mundane rows)))
  # One pass builds the initial recursive layout, before the requested expansions.
  (for level 0 (inc expansions)
    (set summaries
      (tabseq [[name plan] :pairs recursive
               :when (or (< level expansions) (= name root))]
        name (summarize-recursive plan summaries span)))
    (set span (* span size)))
  (across (summaries root)))

(defn part1 [text]
  (solve text 8))

(let [sample (slurp "inputs/day12.sample.txt")]
  (check "initial layout sample" (solve sample 0) 40)
  (check "part 1 sample" (part1 sample) 19472200))

(let [input (slurp "inputs/day12.txt")]
  (check "part 1 input" (part1 input) 810884065213664))