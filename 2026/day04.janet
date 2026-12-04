(def question (chr "?"))

(defn merge-byte! [pattern i byte]
  (def expected (get pattern i))
  (cond
    (= byte question) true # byte can be whatever
    (= expected question) (do (put pattern i byte) true) # define pattern
    (= expected byte)))

(defn valid? [code period]
  (def pattern (buffer (take period code)))
  (all |(merge-byte! pattern (mod $ period) (get code $))
       (range period (length code))))

# # has to be a single instructions, worst case is the whole code
# that is parametrized by the length, do we try all of them?
(defn min-instr [code]
  (find |(valid? code $) (range 1 (inc (length code)))))

(defn part1 [text]
  (->> text
       (string/split "\n")
       (map min-instr)
       (sum)))

(defn part2 [text]
  (->> text
       (string/replace-all "\n" "")
       min-instr)) 

(comment
  (assert (= 3 (min-instr "rgbrgbrgbr")))
  (assert (= 2 (min-instr "?rv")))
  (assert (= 5 (min-instr "o??v???y")))
  (assert (= 4 (min-instr "??bg?v??")))
  (assert (= 1 (min-instr "??b?????")))
  (assert (= 1 (min-instr "???"))))

(let [input (string/trim (slurp "inputs/day04.txt"))]
  (each [act exp] [[(part1 input) 7960]
                   [(part2 input) 1681]]
    (pp [act (= act exp)])))