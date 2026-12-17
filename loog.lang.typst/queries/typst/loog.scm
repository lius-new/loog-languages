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
