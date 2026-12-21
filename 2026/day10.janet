(defn check [name actual expected]
  (cond
    (nil? expected) (printf "%s: %q" name actual)
    (not (deep= (freeze actual) (freeze expected)))
    (errorf "%s: got %q, expected %q" name actual expected)
    :ok))

(defn neighbors [grid [x y]]
  (seq [[dx dy] :in [[-1 0] [1 0] [0 -1] [0 1]]
        :let [pos [(+ x dx) (+ y dy)]
              tile (get-in grid pos)]
        :when (and tile (not= tile (chr "#")))]
    pos))

(defn distance-to-shelter [grid start]
  (def seen @{start true})

  (defn visit! [pos]
    (unless (seen pos)
      (put seen pos true)
      true))

  (defn search [frontier dist]
    (cond
      (empty? frontier) nil
      (some |(= (get-in grid $) (chr "S")) frontier) dist
      (search (filter visit! (mapcat |(neighbors grid $) frontier)) (inc dist))))

  (search [start] 0))

(defn solve-region [text]
  (def grid (string/split "\n" text))
  (def starts (seq [[row line] :pairs grid
                    [col byte] :pairs line
                    :when (= byte (chr "@"))]
                [row col]))
  (->> starts
       (map |(distance-to-shelter grid $))
       sum))

# we notice that the input is a perfect partition
# there's a big wall between each robot + shelter
# implifying we can solve each independently
(defn part1 [text]
  (->> text
       (string/split "\n\n")
       (map solve-region)
       (reduce * 1)))

(defn step [grid pos [dx dy]]
  (def [x y] pos)
  (def pos2 [(+ x dx) (+ y dy)])
  (if (= (get-in grid pos2 (chr "#")) (chr "#"))
    pos pos2))

(defn group-neighbors [grid robots]
  (seq [delta :in [[-1 0] [1 0] [0 -1] [0 1]]]
    (tuple ;(map |(step grid $ delta) robots))))

(defn broadcast-distance [grid robots]
  (def seen @{robots true})

  (defn visit! [pos]
    (unless (seen pos)
      (put seen pos true)
      true))

  (defn search [frontier dist]
    (pp dist)
    (cond
      (empty? frontier) nil
      (some (fn [robots]
              (all |(= (get-in grid $) (chr "S")) robots))
            frontier) dist
      (search (filter visit! (mapcat |(group-neighbors grid $) frontier)) (inc dist))))
  (search [robots] 0))

(defn solve-group [text]
  (def grid (string/split "\n" text))
  (def starts (seq [[row line] :pairs grid
                    [col byte] :pairs line
                    :when (= byte (chr "@"))]
                [row col]))
  (broadcast-distance grid starts))

(defn part2 [text]
  (->> text
       (string/split "\n\n")
       (map solve-group)
       (reduce * 1)))

(comment (let [input (slurp "inputs/day10.sample.txt")]
           (check "part 1 sample" (part1 input) 48384)
           (check "part 2 sample" (part2 input) (* 21 16 34)))
         )

(let [input (slurp "inputs/day10.txt")]
  (check "part 1" (part1 input) 36443889664)
  (check "part 2" (part2 input) 36443889664))