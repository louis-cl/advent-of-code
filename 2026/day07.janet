(defn check [name actual expected]
  (cond
    (nil? expected) (printf "%s: %q" name actual)
    (not (deep= actual expected))
    (printf "FAIL %s: got %q, expected %q" name actual expected)
    :ok))

(def line-peg
  (peg/compile 
   ~{:main (* :name " is " :where)
     :name (<- (some (range "AZ")))
     :where (+ (* (constant :at) "at " :coords)
               (* (constant :offset) :coords " from " :name)
               (* (constant :between) "between " :name " and " :name)) 
     :coords (/ (* :int "," :int) ,tuple)
     :int (number (* (? (set "+-")) :d+))
     }))

(defn parse-line [line]
  (freeze (peg/match line-peg line)))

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

(defn part2 [text] nil)

(let [sample (string/trim (slurp "inputs/day07.sample.txt"))]
  (check "part 1 sample" (part1 sample) [10185 13797]))

(let [input (string/trim (slurp "inputs/day07.txt"))]
  (check "part 1 input" (part1 input) [11063 10112])
  (check "part 2 input" (part2 input) nil))
