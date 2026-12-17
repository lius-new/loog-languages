; Loog supplement to the upstream tree-sitter-julia highlights.scm, loaded after it so
; equal ranges resolve to these patterns. The upstream query uses capture names
; (`constant.numeric.*`, `constant.character*`, `variable.other.member`) that Loog reads
; as plain constants or variables, so numbers, characters, escapes and fields lose
; their class; it also misses `using`, `abstract type`, `primitive type`, calls of
; capitalised constructors, macro definitions, type parameters and regexp literals.

(integer_literal) @number
(float_literal) @number
((juxtaposition_expression (integer_literal) (identifier) @number)
 (#eq? @number "im"))
((identifier) @constant.builtin
 (#match? @constant.builtin "^(Inf|NaN)(16|32|64)?$"))
(character_literal) @string
(escape_sequence) @string.escape

; Struct fields and `obj.field`.
(struct_definition
  (block (identifier) @property))
(struct_definition
  (block
    (typed_expression
      . (identifier) @property)))
(field_expression
  (_)
  (identifier) @property)

; The property pattern above also hits the method of `Mod.f(x)`; give the calls back
; their role (repeated from upstream), and likewise `Base.show(x) = ...` definitions.
((call_expression
   (field_expression (identifier) @function .))
 (#match? @function "^[^A-Z]"))
((broadcast_call_expression
   (field_expression (identifier) @function .))
 (#match? @function "^[^A-Z]"))
(assignment
  . (call_expression . (field_expression (identifier) @function .)))

; Module imports with `using`, and the keywords the upstream query forgot.
(using_statement "using" @keyword.control.import)
(using_statement (identifier) @module)
(using_statement (import_path (identifier) @module))
(abstract_definition ["abstract" "type" "end"] @keyword)
(primitive_definition ["primitive" "type" "end"] @keyword)

; Single capital letters are type parameters (`T`), not constants.
((identifier) @type
 (#match? @type "^[A-Z]$"))
(const_statement
  (assignment
    . (identifier) @constant))

; Calling a capitalised name builds a value of that type; defining one is a function.
((call_expression . (identifier) @constructor)
 (#match? @constructor "^[A-Z]"))
(assignment
  . (call_expression . (identifier) @function))

; Macro definitions stay macros.
(macro_definition
  (signature (call_expression . (identifier) @function.macro)))

; `$x` / `$(expr)` inside strings.
(string_interpolation "$" @punctuation)

; `r"..."i` is a regexp, flags included.
((prefixed_string_literal prefix: (identifier) @_prefix) @string.regex
 (#eq? @_prefix "r"))
((prefixed_string_literal prefix: (identifier) @string.regex)
 (#eq? @string.regex "r"))
((prefixed_string_literal prefix: (identifier) @_prefix suffix: (identifier) @string.regex)
 (#eq? @_prefix "r"))
