(defn check [name actual expected]
  (cond
    (nil? expected) (printf "%s: %q" name actual)
    (not (deep= (freeze actual) (freeze expected)))
    (printf "FAIL %s: got %q, expected %q" name actual expected)
    :ok))

(def line-peg
  (peg/compile
   ~{:main (* :name " is " :where -1)
     :name (<- (some (range "AZ")))
     :where (+ (* (constant :at) "at " :coords)
               (* (constant :offset) :coords " from " :name)
               (* (constant :between) "between " :name " and " :name))
     :coords (/ (* :int "," :int) ,tuple)
     :int (number (* (? (set "+-")) :d+))}))

(defn parse-line [line]
  (peg/match line-peg line))

(each [line expected] [["X is at 123,456"      ["X" :at [123 456]]]
                       ["Y is -2,+8 from X"    ["Y" :offset [-2 8] "X"]]
                       ["Z is between X and Y" ["Z" :between "X" "Y"]]]
  (check (string "parse " line) (parse-line line) expected))

(defn midpoint [a b]
  (tuple ;(map (fn [x y] (/ (+ x y) 2)) a b)))

(defn resolve [goal instrs &opt known]
  (default known @{})
  (or (get known goal)
      (let [value (match (get instrs goal)
                    [:at coords] coords
                    [:offset delta base] (map + delta (resolve base instrs known))
                    [:between a b] (midpoint (resolve a instrs known) (resolve b instrs known))
                    (errorf "Missing or invalid instruction for %q" goal))]
        (put known goal value)
        value)))

(defn part1 [text]
  (->> text
       (string/split "\n")
       (map parse-line)
       (|(tabseq [[n & ns] :in $] n ns))
       (resolve "SHOVEL")))

(defn ->equation [[name & rule]]
  (match rule
    [:at coords] [@{name 1} coords]
    [:offset delta base] [@{name 1 base -1} delta]
    [:between a b] [@{name 2 a -1 b -1} [0 0]]))

(defn combine [f [c1 r1] [c2 r2]]
  (def c3 @{})
  (each name (distinct [;(keys c1) ;(keys c2)])
    (def v (f (get c1 name 0) (get c2 name 0)))
    (unless (zero? v) (put c3 name v)))
  [c3 (map f r1 r2)])

(defn eliminate [row pivot name]
  (def c (get (row 0) name 0))
  (if (zero? c) row
    (let [k (/ c (get (pivot 0) name))]
      (combine |(- $0 (* k $1)) row pivot))))

(defn reduce-row [row pivots]
  (var reduced row)
  (eachp [name pivot] pivots
    (set reduced (eliminate reduced pivot name)))
  reduced)

(defn solve [target equations]
  (def pivots @{})
  (each equation equations
    (def row (reduce-row equation pivots))
    (def [coefs rhs] row)
    (if (empty? coefs)
      (unless (and (zero? (rhs 0)) (zero? (rhs 1)))
        (errorf "Inconsistent equations: %q" row))
      (let [name (or (find |(not= $ target) (keys coefs)) target)
            scale (get coefs name)
            pivot (combine (fn [x _] (/ x scale)) row row)]
        (eachp [old-name old-row] pivots
          (put pivots old-name (eliminate old-row pivot name)))
        (put pivots name pivot))))
  (when-let [[coefs rhs] (pivots target)]
    (when (= 1 (length coefs))
      rhs)))

(defn part2 [text target]
  (->> text
       (string/split "\n")
       (map parse-line)
       (map ->equation)
       (solve target)))

(let [sample (string/trim (slurp "inputs/day07.sample.txt"))]
  (check "part 1 sample" (part1 sample) [10185 13797])
  (check "part 2 sample" (part2 sample "SHOVEL") [10185 13797]))

(let [input (string/trim (slurp "inputs/day07.txt"))]
  (check "part 1 input" (part1 input) [11063 10112])
  (check "part 2 input" (part2 input "X") [19168 18757]))
