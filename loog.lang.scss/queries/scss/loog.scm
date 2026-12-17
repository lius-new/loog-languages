; Loog supplement to the upstream scss highlights.scm (it comes first, this file wins ties).
; The upstream query is the CSS one: it leaves Sass variables, control-flow at-rules,
; mixin and function names, `//` comments and placeholders uncoloured, and its general
; `(class_name) @property` hides the pseudo-class pattern written before it.

(single_line_comment) @comment

; Variables.
(variable_name) @variable
(variable_value) @variable
(variable) @variable
(parameter (variable_name) @variable.parameter)
(each_statement (key) @variable.parameter)
(each_statement (value) @variable.parameter)

; Sass at-rules and their keywords.
[
  "@use" "@forward" "@function" "@mixin" "@include" "@return"
  "@if" "@else" "@each" "@for" "@while"
  "@extend" "@error" "@warn" "@debug" "@at-root" "@apply"
] @keyword
; The words below are only keywords where the grammar says so: elsewhere the lexer also
; finds them inside names such as `margin` or `internal-helper`.
(else_if_clause "if" @keyword)
(each_statement "in" @keyword)
(for_statement ["from" "through"] @keyword)
; `(from)` and `(through)` are only the bound values; the upstream keyword pattern colours them.
(from (_) @number)
(through (_) @number)

; Names being defined or called.
(function_statement (name) @function)
(mixin_statement (name) @function)
(include_statement (identifier) @function)
(placeholder (name) @type)

; Selectors: classes and ids are types, pseudo-classes are attributes again.
(class_selector (class_name) @type)
(id_selector (id_name) @type)
(pseudo_class_selector (class_name) @attribute)

; Values.
(unit) @number
(color_value) @number
((plain_value) @constant.builtin
 (#any-of? @constant.builtin "true" "false" "null"))
["and" "or" "not" "only"] @keyword
