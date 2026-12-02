(def pattern "roygbv")
(def pattern-rev "rvbgyo")
(def pattern-length 6)

# create a map of distance for each char to char then iterate while moving?
(defn distance [a b]
  (if (= a b) pattern-length
      (let [pa (index-of a pattern)
            pb (index-of b pattern)]
        (mod (- pb pa) pattern-length))))

(defn part1 [program]
  (first
   (reduce (fn [[total prev] n]
             [(+ total (distance prev n)) n])
           [0 (first pattern)]
           program)))

# Going to the same letter is the best
# Then go to the next letter that is as far as possible, apply first rule
# Going to the far letter is going to the nearest letter backwards
# That means we have a 6 for each repetition and then the jump for each unique letter in program
# the best we can do is (6)+ 5 (6+) 5 ... if all letters are here, and we will have five 5
# so total with all letters is 6n - 5
# not only all letters, as long as we have a "o"; we can do rrrooo and that will be 6 6 6 1 6 6
# instead of 5 times (-1) we do 1 time (-5), same travel, we care about the final point.
(defn part2 [program]
  (- (* (length program) pattern-length) # 6 * n
     (max ;(map |(index-of $ pattern-rev) program))))

(comment
  (assert (= 11 (part1 "roygbv")))
  (assert (= 30 (part1 "vbgyor")))
  (assert (= 35 (part1 "vvvvvv")))
  (assert (= 21 (part2 "rvvg")))
  (assert (= 32 (part2 "rybryb")))
  (assert (= 33 (part2 "vrvbvg")))
  (assert (= 55 (part2 "groovyyoyo")))
  (assert (= 103 (part2 "roygbvroygbvroygbv")))) 

(let [input (string/trim (slurp "inputs/day02.txt"))]
  [(part1 input) # 3544
   (part2 input)]) # 5683 