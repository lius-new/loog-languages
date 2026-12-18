; The host grammar owns LaTeX structure. Only its explicit math ranges
; contain the finer-grained mathematical token language.
((inline_formula) @injection.content
 (#set! injection.language "latex_math")
 (#set! injection.include-children))
((displayed_equation) @injection.content
 (#set! injection.language "latex_math")
 (#set! injection.include-children))
((math_environment) @injection.content
 (#set! injection.language "latex_math")
 (#set! injection.include-children))
