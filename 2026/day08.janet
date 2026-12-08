(defn check [name actual expected]
  (cond
    (nil? expected) (printf "%s: %q" name actual)
    (not (deep= (freeze actual) (freeze expected)))
    (errorf "%s: got %q, expected %q" name actual expected)
    :ok))


(defn char-at [seed idx]
  (def L (dec (length seed)))
  (if (<= idx L) (string/slice seed idx (inc idx))
      (do
        (def step (math/ceil (/ (- (math/sqrt (+ 1 (* 8 (- idx L)))) 1) 2))) # how many steps to reach idx
        (def last-step-idx (+ L (/ (* step (+ step 1)) 2))) # this maps to index step-1
        (def new-idx (+ (- step 1) (- last-step-idx idx)))
        (char-at seed new-idx))))

(check "char at 8" (char-at "abcde" 2) "c")
(check "char at 8" (char-at "abcde" 8) "e")

(defn part1 [seed start len]
  (->> (range (dec start) (dec (+ start len)))
       (map |(char-at seed $))
       (|(string/join $ ""))))

(let [sample ["abcde" 60 8]]
  (check "part 1 sample" (part1 ;sample) "dceacbed"))

(defn part2 [seed start len]
  (part1 seed (+ 100000000000000 start) len))

(let [input ["vfdshmpk" 1666 16]]
  (check "part 1 input" (part1 ;input) "mhsvkpmhfdvksdpm")
  (check "part 2 input" (part2 ;input) "vkpmshfdvkppdshf"))