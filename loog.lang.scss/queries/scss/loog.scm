; Loog semantic supplement to the pinned SCSS grammar.

(single_line_comment) @comment

; Sass variables retain their role in formal lists, assignments, map iteration
; and named mixin arguments.
(variable_name) @variable
(variable_value) @variable
(variable) @variable
(parameter (variable_name) @variable)
(each_statement (key) @variable)
(each_statement (value) @variable)
(argument_name) @variable
((argument_value) @variable
 (#match? @variable "^(?:[a-zA-Z_][a-zA-Z0-9_-]*\\.)?\\$[-_a-zA-Z][-_a-zA-Z0-9]*$"))

; Directives and contextual keywords.
[
  "@use" "@forward" "@function" "@mixin" "@include" "@return"
  "@if" "@else" "@each" "@for" "@while"
  "@extend" "@error" "@warn" "@debug" "@at-root" "@apply"
] @keyword
(else_if_clause "if" @keyword)
(each_statement "in" @keyword)
(for_statement ["from" "through"] @keyword)
(from (_) @number)
(through (_) @number)
["and" "or" "not" "only"] @operator

; Sass functions and textual mixins have distinct roles.
(function_statement (name) @function)
(mixin_statement (name) @function.macro)
(include_statement (identifier) @function.macro)
((function_name) @function.builtin
 (#any-of? @function.builtin "darken" "lighten" "saturate" "desaturate" "adjust-hue"
   "opacify" "transparentize" "percentage" "unit" "unitless" "comparable" "inspect"
   "type-of" "length" "nth" "index" "append" "join" "map-get" "map-has-key" "map-keys"
   "map-values" "map-merge"))

; Selector roles, including functional pseudos and placeholder selectors.
(nesting_selector) @operator
(class_selector (class_name) @type)
(id_selector (id_name) @attribute)
(pseudo_class_selector (class_name) @attribute)
(pseudo_class_selector (class_name) @function (arguments))
(pseudo_element_selector (tag_name) @tag)
(placeholder "%" @punctuation)
(placeholder (name) @type)

; Plain unquoted Sass function/mixin argument strings. CSS built-in values and
; custom property references below retain their more specific classes.
((call_expression (arguments (plain_value) @string))
 (#match? @string "^[-_a-zA-Z][-_a-zA-Z0-9]*$"))
((include_statement (arguments (argument (argument_value) @string)))
 (#match? @string "^[-_a-zA-Z][-_a-zA-Z0-9]*$"))

; CSS declaration names, custom property references and fixed values.
(property_name) @property
(unit) @number
(color_value) @constant
(color_value "#" @constant)
([
  (plain_value) @constant.builtin
  (keyword_query) @constant.builtin
  (argument_value) @constant.builtin
 ]
 (#any-of? @constant.builtin "true" "false" "null" "absolute" "anywhere" "auto"
   "auto-fill" "auto-fit" "avoid" "avoid-page" "baseline" "black" "block" "bold"
   "border-box" "both" "Canvas" "CanvasText" "center" "collapse" "contain"
   "currentColor" "ease-in-out" "exact" "fixed" "flex" "grid" "inherit" "infinite"
   "inline-block" "inline-grid" "inline-size" "landscape" "linear" "more" "no-repeat"
   "none" "normal" "oklab" "page" "print" "reduce" "right" "row" "sans-serif"
   "screen" "serif" "small-caps" "solid" "space-between" "srgb" "start" "static"
   "sticky" "subgrid" "swap" "system-ui" "table-header-group" "tabular-nums"
   "transparent" "white" "alternate" "not-allowed" "no-preference" "relative" "left" "pointer"))
((plain_value) @variable
 (#match? @variable "^--"))
((call_expression
 (function_name) @_color
 (arguments (binary_expression "/" @punctuation)))
 (#any-of? @_color "rgb" "rgba" "hsl" "hsla" "hwb" "lab" "lch" "oklab" "oklch" "color"))

; Structured Sass maps, modules and interpolation.
(map_key) @property
(module_name) @module
((call_expression
  (module_name) @_module
  (function_name) @function.builtin)
 (#any-of? @_module "math" "map" "color" "list" "string" "meta" "selector"))
(use_statement ["as" "with"] @keyword)
(forward_statement ["as" "hide" "show" "with"] @keyword)
(default_modifier) @keyword
(global_modifier) @keyword
(placeholder_selector "%" @punctuation)
(placeholder_selector (name) @type)
(interpolation ["#{" "}"] @punctuation)

; Plain Sass keyword arguments and default values have the same value role as
; positional arguments; CSS and Sass constants retain their own role.
((named_argument (plain_value) @string)
 (#match? @string "^[-_a-zA-Z][-_a-zA-Z0-9]*$")
 (#not-any-of? @string "true" "false" "null" "white" "black" "transparent"))
((default_value (plain_value) @string)
 (#match? @string "^[-_a-zA-Z][-_a-zA-Z0-9]*$")
 (#not-any-of? @string "true" "false" "null" "white" "black" "transparent"))
