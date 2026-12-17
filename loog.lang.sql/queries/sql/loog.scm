; Loog supplement to the upstream highlights.scm, appended after it so these win ties.
; Upstream's number patterns use Lua-style `%d`, which never matches in Rust regexes,
; so every numeric literal was painted as a string. Also: NULL is a constant, the
; constraint words are keywords, and a created function's name is a function.

((literal) @number
  (#match? @number "^[-+]?[0-9]+$"))

((literal) @number
  (#match? @number "^[-+]?[0-9]*\\.[0-9]+([eE][-+]?[0-9]+)?$"))

(keyword_null) @constant.builtin

; Constraint and option words that upstream paints as a type qualifier.
[
  (keyword_restrict)
  (keyword_unbounded)
  (keyword_unique)
  (keyword_cascade)
  (keyword_check)
  (keyword_option)
  (keyword_local)
  (keyword_cascaded)
  (keyword_nothing)
  (keyword_ignore)
] @keyword

(create_function
  (object_reference
    name: (identifier) @function))

; CREATE EXTENSION "uuid-ossp"
(create_extension
  (identifier) @string)
