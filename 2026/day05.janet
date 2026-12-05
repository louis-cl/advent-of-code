# a button is a tagged tuple: [:append 3] [:mul 11] [:div 7] [:replace "1" "8"] [:oct] [:bksp]
(def button-peg (peg/compile
                 ~{:main (* "[" :inside "]" -1)
                   :num (number :d+)
                   :inside (+ 
                            (* (constant :replace) (<- :d+) "->" (<- :d+))
                            (* (/ "bksp" :bksp))
                            (* (/ "oct" :oct))
                            (* (constant :append) :num)
                            (* (constant :mul) "*" :num)
                            (* (constant :div) "/" :num))}))

(defn parse-button [text]
  (when-let [r (peg/match button-peg text)]
    (tuple ;r)))

(defn check [name actual expected]
  (cond
    (nil? expected) (printf "%s: %q" name actual)
    (not (deep= actual expected))
    (printf "FAIL %s: got %q, expected %q" name actual expected)))

(each [text expected] [["[3]"    [:append 3]]
                       ["[*11]"  [:mul 11]]
                       ["[/7]"   [:div 7]]
                       ["[1->8]" [:replace "1" "8"]]
                       ["[oct]"  [:oct]]
                       ["[bksp]" [:bksp]]]
  (check (string "parse " text) (parse-button text) expected))

(defn ->fn [button]
  (match button
    [:mul n] |(* $ n)
    [:div n] |(div $ n)
    [:bksp] |(div $ 10)
    [:append n] |(->> $ (* 10) (+ n))
    [:oct] |(->> $ (string/format "%o") scan-number)
    [:replace a b] |(->> $ (string) (string/replace-all a b) (scan-number))
    (errorf "unknown button: %q" button)))

(each [button before after] [[[:append 3] 0 3] [[:append 3] 3 33]
                             [[:mul 11] 0 0] [[:mul 11] 123 1353]
                             [[:div 7] 118 16] [[:div 7] 16 2]
                             [[:replace "1" "8"] 101 808] [[:replace "0" "8"] 0 8]
                             [[:oct] 123 173] [[:oct] 173 255]
                             [[:bksp] 26 2] [[:bksp] 2 0] [[:bksp] 0 0]]
  (check (string/format "%q on %d" button before) ((->fn button) before) after))

(defn explore [seen current max-depth buttons]
  (if (< 0 max-depth)
      (each button buttons
        (def val ((->fn button) current))
        (put seen val true)
        (explore seen val (dec max-depth) buttons)))
  seen)

(defn part1 [text] 
  (->> text
       (string/split " ")
       (map parse-button)
       (explore @{0 true} 0 3)
       keys
       sum))

# same as explore but capped at 4 digits
# grow until it doesnt grow anymore I guess
(defn explore2 [seen current buttons]
  (cond
    (has-key? seen current) nil
    (> current 9999) nil
    (do # this is new and within range, add and explore
      (put seen current true) 
      (each button buttons (explore2 seen (button current) buttons))
      ))
  seen)


(defn part2 [text]
  (->> text
       (string/split " ")
       (map parse-button)
       (map ->fn)
       (explore2 @{} 0)
       keys
       sum))

(let [sample (string/trim (slurp "inputs/day05.sample.txt"))]
  (check "part 1 sample" (part1 sample) 4268)
  (check "part 2 sample" (part2 sample) 35332647))

(let [input (string/trim (slurp "inputs/day05.txt"))]
  (check "part 1 input" (part1 input) 19096)
  (check "part 2 input" (part2 input) 40829482))

