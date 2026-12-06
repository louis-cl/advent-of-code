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

(defn find-center [grid]
  (def corners (seq [[k ns] :pairs grid
                     :when (= 2 (length ns))]
                 k))
  (assert (= 4 (length corners)))
  (bfs-last grid corners))

# do we have a full square grid? input has 1681 = 41*41, very likely
# if so, it is dense cause "every light is connected ortho"
# corners have deg 2, borders 3, inside 4
# center is the last point visited by BFS starting on all corners
(defn part1 [text]
  (->> text
       parse-grid
       (reduce connect-line @{})
       find-center))

(defn part2 [text]
  (length text))

(let [sample (string/trim (slurp "inputs/day06.sample.txt"))]
  (check "part 1 sample" (part1 sample) 6)
  (check "part 2 sample" (part2 sample) nil))

(let [input (string/trim (slurp "inputs/day06.txt"))]
   (check "part 1 input" (part1 input) nil)
   (check "part 2 input" (part2 input) nil))
