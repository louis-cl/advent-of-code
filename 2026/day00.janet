(defn part1 [text]
  (length text))

(defn check [name actual expected]
  (cond
    (nil? expected) (printf "%s: %q" name actual)
    (not (deep= (freeze actual) (freeze expected)))
    (printf "FAIL %s: got %q, expected %q" name actual expected)
    :ok))

(let [sample (string/trim (slurp "inputs/day00.sample.txt"))]
  (check "part 1 sample" (part1 sample) 3))

(let [input (string/trim (slurp "inputs/day00.txt"))]
  (check "part 1 input" (part1 input) nil)
  (comment (check "part 2 input" (part2 input) nil)))