(defn part1 [text]
  (length text))

(comment 
  (assert (= 3 (part1 (slurp "inputs/day00.sample.txt")))))

(let [input (string/trim (slurp "inputs/day00.txt"))]
  [(part1 input)
   #(part2 input)
   ]) 