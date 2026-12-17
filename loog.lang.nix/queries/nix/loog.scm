; Loog supplement to the upstream highlights.scm, appended after it so these win ties.
; Upstream paints attribute names as @variable.member, which Loog maps to a plain
; variable; they are properties. The call/definition/builtin patterns that would tie
; with these are restated afterwards so they keep winning.

(binding
  attrpath: (attrpath
    attr: (identifier) @property))

(select_expression
  attrpath: (attrpath
    attr: (identifier) @property))

; Restated from upstream: a called attribute is a function ...
(apply_expression
  function: (select_expression
    attrpath: (attrpath
      attr: (identifier) @function.call .)))

; ... a binding to a lambda defines a function ...
(binding
  attrpath: (attrpath
    attr: (identifier) @function)
  expression: (function_expression))

; ... and `builtins.name` is a builtin function.
((select_expression
  expression: (variable_expression
    name: (identifier) @_id)
  attrpath: (attrpath
    attr: (identifier) @function.builtin))
  (#eq? @_id "builtins"))
