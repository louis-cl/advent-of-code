# Day 0: count the bytes after trimming surrounding whitespace.
(defn part1 [text]
  (length (string/trim text)))

(comment
  (assert (= 3 (part1 "  abc\n")))
  (assert (= 3 (part1 (slurp "inputs/day00.sample.txt"))))
  (part1 (slurp "inputs/day00.txt")))
