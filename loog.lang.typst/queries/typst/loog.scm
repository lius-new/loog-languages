; Loog supplement to the upstream (Helix) typst highlights.scm, which comes first; this file wins ties.
; Helix lets the first matching pattern win, Loog the last one, so the upstream catch-all
; `(ident) @variable` written near the end hides every function, method and code-fence
; language pattern written before it. They are repeated here, after it. Headings are
; functions, like in the built-in highlighter.

(call item: (ident) @function)
(call item: (field field: (ident) @function.method))
(let pattern: (call item: (ident) @function))
(raw_blck lang: (ident) @type)

(heading) @function
(heading ["=" "==" "===" "====" "=====" "======"] @function)

; The `#` that starts embedded code takes the colour of what it introduces.
(code "#" @keyword . [(let) (set) (show) (import) (include) (branch) (for) (while) (return) (flow) (context)])
(code "#" @function . (call))


; Semantic arguments and fields. Declarations and callable members override
; the general property role only in their structural contexts.
(tagged field: (ident) @property)
(field field: (ident) @property)
(call item: (field field: (ident) @function.method))
(let pattern: (call item: (ident) @function (group (ident) @variable.parameter)))
(let pattern: (call (group (tagged field: (ident) @variable.parameter))))
(lambda pattern: (ident) @variable.parameter)
(lambda pattern: (group (ident) @variable.parameter))
((ident) @variable.builtin (#eq? @variable.builtin "_"))

; Standard library element functions and mathematical functions are distinct
; from project functions. Member access on the standard calc namespace is
; similarly recognizable without resolving unrelated project bindings.
((call item: (ident) @function.builtin)
 (#any-of? @function.builtin "document" "page" "text" "heading" "par" "block" "box"
  "rgb" "luma" "datetime" "align" "grid" "table" "figure" "image" "str" "upper" "lower"
  "range" "counter" "underline" "color" "symbol" "link" "frac" "sum" "prod" "cases" "norm" "sqrt" "root" "integral"))
((show pattern: (ident) @function.builtin)
 (#any-of? @function.builtin "heading" "text" "link" "figure" "table" "image" "page" "par"))
((show value: (ident) @function.builtin)
 (#any-of? @function.builtin "underline" "emph" "strong" "smallcaps" "strikethrough"))
((field . (ident) @module) (#eq? @module "calc"))
((field . (ident) @function.builtin)
 (#any-of? @function.builtin "table" "figure" "counter" "text" "page" "grid"))
((call item: (field . (ident) @_module field: (ident) @function.builtin))
 (#eq? @_module "calc"))
((call item: (ident) @_counter (group (ident) @function.builtin))
 (#eq? @_counter "counter") (#any-of? @function.builtin "page" "heading" "figure" "table"))
((ident) @constant.builtin (#any-of? @constant.builtin "center" "left" "right" "top" "bottom"
  "blue" "gray" "black" "white" "red" "green" "yellow" "orange"))

; Mathematical letters and operators retain their distinct lexical roles.
(letter) @variable
((symbol) @operator (#match? @operator "^[=+*/^&<>-]$"))
((shorthand) @operator (#any-of? @operator "<=" ">=" "!=" "=>" "->" "<-" "<->" ":="))
((formula (ident) @operator) (#any-of? @operator "forall" "in" "times" "nabla"))
((formula (ident) @constant.builtin) (#any-of? @constant.builtin "NN" "RR" "ZZ" "quad"))
((attach (ident) @function.builtin) (#any-of? @function.builtin "sum" "prod" "integral" "min" "max"))

; Markup delimiters remain punctuation instead of inheriting the role of
; the expression or emphasized text. The surrounding plain markup is neutral.
(code "#" @punctuation)
(math "$" @punctuation)
(content ["[" "]"] @punctuation)
(heading) @tag
(heading ["=" "==" "===" "====" "=====" "======"] @punctuation)
(strong) @attribute
(strong "*" @punctuation)
(emph) @attribute
(emph "_" @punctuation)
(label ["<" ">"] @punctuation)
(ref "@" @punctuation)
(term term: (text) @property)
(quote) @punctuation
(linebreak) @string.escape
((shorthand) @punctuation (#any-of? @punctuation "---" "--" "..." "~" "-?"))
(raw_blck lang: (ident) @module)

; Assignment, closure arrows and spreads are operators, not delimiters.
(let "=" @operator)
(assign "assign" @operator)
(lambda "=>" @operator)
".." @operator
(as "as" @keyword)

(raw_span "`" @string)
(raw_blck "```" @punctuation)
