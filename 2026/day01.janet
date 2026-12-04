(defn numbers [text]
  (->> text 
       (string/trim)
       (string/split "\n")
       (map scan-number)))

(defn numbers-by-freq [arr]
  (def fre (frequencies arr))
  (sort-by fre (keys fre)))

(defn part1 [text]
  (->> text
       numbers
       numbers-by-freq
       (take -3)
       product)) 

(defn part2 [text]
  (->> text
       numbers
       numbers-by-freq
       (take 3)
       product))

(let [sample (slurp "inputs/day01.sample.txt")]
  (assert (= 186276 (part1 sample)))
  (assert (= 193050 (part2 sample))))

(let [input (slurp "inputs/day01.txt")]
  (part1 input)
  (part2 input))
