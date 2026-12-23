(defn check [name actual expected]
  (cond
    (nil? expected) (printf "%s: %q" name actual)
    (not (deep= (freeze actual) (freeze expected)))
    (errorf "%s: got %q, expected %q" name actual expected)
    :ok))

(def line-peg
  (peg/compile
   ~{:main (* "acc = " :rhs (+ :guard (constant nil)) -1)
     :rhs (+ (* (constant :add) "acc + " :int)
             (* (constant :reflect) :int " - acc"))
     :int (/ (<- (* (? "-") (some (range "09")))) ,scan-number)
     :guard (group (* " if acc " (<- (set "<>")) " " :int))}))

(defn parse-line [line] (peg/match line-peg line))

(defn parse [text]
  (map parse-line (string/split "\n" text)))

(defn execute-guard [[sign rhs] lhs]
  (case sign
    "<" (< lhs rhs)
    ">" (> lhs rhs)))

(defn execute [acc [t n guard]]
  (if (and guard (not (execute-guard guard acc)))
    acc
    (case t
      :add (+ acc n)
      :reflect (- n acc))))

(defn part1 [text]
  (reduce execute 2026 (parse text)))

(defn undo-guard [[sign rhs] [lo hi] [a b]]
  # First range took the update; second skipped it.
  (case sign
    "<" [[a (min b (dec rhs))] [(max lo rhs) hi]]
    ">" [[(max a (inc rhs)) b] [lo (min hi rhs)]]))

(defn merge-ranges [ranges]
  (def merged @[])
  (each [lo hi] (sort ranges)
    (def [a b] (or (array/peek merged) [nil nil]))
    (if (and b (<= lo (inc b)))
      (put merged (dec (length merged)) [a (max b hi)])
      (array/push merged [lo hi])))
  merged)

(defn undo [targets [t n guard]]
  (def ranges
    (seq [[lo hi] :in targets
          :let [previous (case t
                           :add [(- lo n) (- hi n)]
                           :reflect [(- n hi) (- n lo)])]
          [a b] :in (if guard (undo-guard guard [lo hi] previous) [previous])
          :when (<= a b)]
      [a b]))
  # An unguarded update is one-to-one and preserves gaps between ranges.
  (if guard (merge-ranges ranges) ranges))

(defn part2 [text]
  (->> (parse text)
       reverse
       (reduce undo [[2026 2026]])
       (map (fn [[lo hi]] (inc (- hi lo))))
       sum))

(let [input (string/trim (slurp "inputs/day11.sample.txt"))]
  (check "p1 sample" (part1 input) 3545)
  (check "p2 sample" (part2 input) 40))

(let [input (string/trim (slurp "inputs/day11.txt"))]
  (check "p1" (part1 input) 114416610143)
  (check "p2" (part2 input) nil))
