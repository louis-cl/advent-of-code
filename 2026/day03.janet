(defn tree-map [input]
  (def rows (string/split "\n" input))
  (def trees @{})
  (eachp [y row] rows  # y+ down
    (eachp [x cell] row # x+ right
      (when (= cell (chr "#")) 
        (put trees [x y] true))))
  trees)

(defn is-square? [trees y left-x right-x]
  (def bottom-y (+ y (- right-x left-x)))
  (and (get trees [left-x bottom-y])
       (get trees [right-x bottom-y])))

(defn part1 [text]
  (def trees (tree-map text))
  (def by-row (group-by |($ 1) (keys trees)))
  (var total 0)
  (eachp [y coords] by-row
    (def columns (sort (map first coords)))
    (for i 0 (length columns)
      (for j (+ i 1) (length columns)
        (when (is-square? trees y (columns i) (columns j))
          (++ total)))))
  total)

(defn part2 [text]
  (def trees (tree-map text))
  (def points (sort (keys trees) (fn [a b] (< (first a) (first b)))))
  (var total 0)
  (eachp [i [x1 y1]] points
    (for j (+ i 1) (length points)
      (def [x2 y2] (points j))
      (def dx (- x2 x1))
      (def dy (- y2 y1))
      # each square counts edges going right and down
      (when (and (> dx 0) (>= dy 0)
                 (get trees [(- x1 dy) (+ y1 dx)])
                 (get trees [(- x2 dy) (+ y2 dx)]))
        (++ total))))
  total)

(comment 
  (assert (= 1 (part1 (string/join ["#...#"
                                    "....."
                                    "....."
                                    "....."
                                    "#...#"] "\n"))))

  (assert (= 2 (part1 (string/join ["#..#"
                                    ".##."
                                    ".##."
                                    "#..#"] "\n"))))

  (assert (= 5 (part1 (string/join ["#.#.#"
                                    "....."
                                    "#.#.#"
                                    "....."
                                    "#.#.#"] "\n"))))

  (assert (= 30 (part1 (string/join ["#####"
                                     "#####"
                                     "#####"
                                     "#####"
                                     "#####"] "\n"))))
)

(comment
  (assert (= 1 (part2 (string/join ["#...#"
                                    "....."
                                    "....."
                                    "....."
                                    "#...#"] "\n"))))

  (assert (= 1 (part2 (string/join [".#..."
                                    "....#"
                                    "....."
                                    "#...."
                                    "...#."] "\n"))))

  (assert (= 1 (part2 (string/join ["..#.."
                                    "....."
                                    "#...#"
                                    "....."
                                    "..#.."] "\n"))))

  (assert (= 1 (part2 (string/join ["....#.."
                                    "......."
                                    "#......"
                                    "......."
                                    "......#"
                                    "......."
                                    "..#...."] "\n"))))

  (assert (= 6 (part2 (string/join ["#..#..#"
                                    "......."
                                    "......."
                                    "#..#..#"
                                    "......."
                                    "......."
                                    "#..#..#"] "\n"))))

  (assert (= 6 (part2 (string/join ["..#...."
                                    "....#.."
                                    ".#....#"
                                    "...#..."
                                    "#....#."
                                    "..#...."
                                    "....#.."] "\n"))))

  (assert (= 5 (part2 (string/join ["#.###"
                                    ".##.#"
                                    "##.##"
                                    ".#.#."
                                    ".##.#"] "\n"))))

  (assert (= 196 (part2 (string/join ["#######"
                                      "#######"
                                      "#######"
                                      "#######"
                                      "#######"
                                      "#######"
                                      "#######"] "\n"))))
)

(let [input (string/trim (slurp "inputs/day03.txt"))]
  [(part1 input) # 
   (part2 input)
   ]) # 