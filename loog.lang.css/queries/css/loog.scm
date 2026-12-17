; Loog supplement to the upstream css highlights.scm (it comes first, this file wins ties).
; Fixes: units and colours are numbers (not type / string.special), selector names are
; types (not the same class as declaration properties), `and`/`not`/`or` are keywords,
; and an unquoted url(...) argument is a string.

(unit) @number
(color_value) @number

(class_selector (class_name) @type)
(id_selector (id_name) @type)

["and" "or" "not" "only"] @keyword

((call_expression
   (function_name) @_function
   (arguments . (plain_value)) @string)
 (#eq? @_function "url"))
