(defn check [name actual expected]
  (cond
    (nil? expected) (printf "%s: %q" name actual)
    (not (deep= (freeze actual) (freeze expected)))
    (errorf "%s: got %q, expected %q" name actual expected)
    :ok))

(def directions [[-1 0] [1 0] [0 -1] [0 1]])

(defn neighbors [grid [x y]]
  (seq [[dx dy] :in directions
        :let [pos [(+ x dx) (+ y dy)]
              tile (get-in grid pos)]
        :when (and tile (not= tile (chr "#")))]
    pos))

(defn positions-of [grid target]
  (seq [[row line] :pairs grid
        [col byte] :pairs line
        :when (= byte target)]
    [row col]))

(defn shelter-distances [grid]
  # Each robot's map is walled off and contains one shelter.
  (def queue (positions-of grid (chr "S")))
  (def distances (tabseq [shelter :in queue] shelter 0))
  (each pos queue
    (def dist (inc (distances pos)))
    (each next (neighbors grid pos)
      (when (nil? (distances next))
        (put distances next dist)
        (array/push queue next))))
  distances)

(defn solve-region [text]
  (def grid (string/split "\n" text))
  (def distances (shelter-distances grid))
  (sum (map distances (positions-of grid (chr "@")))))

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
  (seq [delta :in directions]
    (tuple ;(map |(step grid $ delta) robots))))

(defn broadcast-distance [grid robots]
  (def distances (shelter-distances grid))
  (defn remaining [state]
    (max 0 ;(map distances state)))

  # With a consistent integer bound, A* can scan priority buckets in order.
  (def best @{})
  (def buckets @{})
  (defn enqueue! [state dist]
    (when (< dist (get best state math/inf))
      (def priority (+ dist (remaining state)))
      (put best state dist)
      (array/push (or (buckets priority) (set (buckets priority) @[]))
                  [state dist])))

  (enqueue! robots 0)
  (label done
    (var priority (remaining robots))
    (while (not (empty? buckets))
      (when-let [bucket (get buckets priority)]
        (while (not (empty? bucket))
          (def [state dist] (array/pop bucket))
          (when (= dist (best state))
            (when (= dist priority)
              (return done dist))
            (each next (group-neighbors grid state)
              (enqueue! next (inc dist)))))
        (put buckets priority nil))
      (++ priority))
    (error "No broadcast sequence reaches all shelters")))

(defn solve-group [text]
  (def grid (string/split "\n" text))
  (broadcast-distance grid (tuple ;(positions-of grid (chr "@")))))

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
  (check "part 2" (part2 input) 735664800))