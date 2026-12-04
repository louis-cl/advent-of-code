(defn part1 [text]
  (length text))

(comment 
  (assert (= 3 (part1 (slurp "inputs/day00.sample.txt")))))

(let [input (string/trim (slurp "inputs/day00.txt"))]
  (each [actual expected] [[(part1 input) nil]
                           #[(part2 input) nil]
                           ]
    (pp [actual (= actual expected)])))