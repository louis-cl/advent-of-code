# Day 0: count the bytes after trimming surrounding whitespace.
(defn part1 [text]
  (length (string/trim text)))

(defn check []
  (assert (= 3 (part1 "  abc\n")) "count only the trimmed text")
  (assert (= 0 (part1 " \n")) "whitespace-only input is empty")
  :ok)

(comment
  (check)
  (part1 (slurp "inputs/day00.sample.txt"))
  (part1 (slurp "inputs/day00.txt")))
