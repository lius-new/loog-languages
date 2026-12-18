; Refine the upstream LaTeX captures into macro, environment, resource,
; reference and configuration roles.

(command_name) @function.macro
(_ command: _ @function.macro)
(math_delimiter left_command: _ @function.macro right_command: _ @function.macro)
(math_delimiter left_delimiter: _ @punctuation right_delimiter: _ @punctuation)
((math_delimiter left_delimiter: _ @function.macro)
 (#match? @function.macro "^\\\\[A-Za-z]+$"))
((math_delimiter right_delimiter: _ @function.macro)
 (#match? @function.macro "^\\\\[A-Za-z]+$"))

; Command names in definitions and calls consistently represent macros.
(new_command_definition declaration: (curly_group_command_name (command_name) @function.macro))
(old_command_definition declaration: (command_name) @function.macro)
(let_command_definition declaration: (command_name) @function.macro)
(paired_delimiter_definition declaration: (curly_group_command_name (command_name) @function.macro))

(begin name: (curly_group_text (text) @type))
(end name: (curly_group_text (text) @type))
(theorem_definition name: (curly_group_text (text) @type))
(theorem_definition counter: (brack_group_text (text) @constant))
(environment_definition name: (curly_group_text (text) @type))

; Package/class paths, document resources and cross-references.
(class_include path: (curly_group_path path: (path) @module))
(package_include paths: (curly_group_path_list path: (path) @module))
(label_definition name: (curly_group_text (text) @constant))
(label_reference names: (curly_group_text_list (text) @constant))
(label_reference_range from: (curly_group_text (text) @constant)
                       to: (curly_group_text (text) @constant))
(citation keys: (curly_group_text_list (text) @constant))
((generic_command command: (command_name) @_command arg: (curly_group (text) @constant))
 (#any-of? @_command "\\bibitem" "\\theoremstyle"))
((generic_command command: (command_name) @_command arg: (curly_group (text) @module))
 (#eq? @_command "\\bibliographystyle"))

; Options and argument roles. A key without a value is an option flag.
((key_value_pair key: (text) @constant !value)
 (#not-match? @constant "^[0-9]"))
(key_value_pair key: (text) @property value: (_))
((key_value_pair value: (value (text (word) @constant)))
 (#match? @constant "^[A-Za-z][A-Za-z0-9-]*$"))
((key_value_pair value: (value (text (word) @constant.builtin)))
 (#any-of? @constant.builtin "true" "false"))
(color_definition name: (curly_group_text (text) @constant)
                  model: (curly_group_text (text) @constant))
(color_reference name: (curly_group_text (text) @constant))
((color_definition spec: (curly_group (text (word) @number)))
 (#match? @number "^[0-9]+(?:\\.[0-9]+)?$"))

((begin name: (curly_group_text (text) @_environment)
        options: (brack_group (text) @constant))
 (#any-of? @_environment "table" "figure"))
((generic_environment
  begin: (begin name: (curly_group_text (text) @_environment))
  . (curly_group (text) @constant))
 (#eq? @_environment "tabular"))
((generic_environment
  begin: (begin name: (curly_group_text (text) @_environment))
  . (curly_group (text (word) @number)))
 (#eq? @_environment "thebibliography")
 (#match? @number "^[0-9]+$"))

(argc) @number
(placeholder) @variable.parameter
((operator) @operator (#not-eq? @operator ":"))
"=" @operator
((generic_command command: (command_name) @_math_symbol arg: (curly_group (text (word) @variable)))
 (#any-of? @_math_symbol "\\mathbb" "\\mathcal" "\\mathfrak" "\\mathscr" "\\mathbf" "\\mathit" "\\mathrm" "\\mathsf" "\\mathtt")
 (#match? @variable "^[A-Za-z]$"))

; Math delimiters and literal character escapes.
["$" "$$" "\\[" "\\]" "\\(" "\\)" "[" "]" "{" "}"] @punctuation
(brack_group_key_value "," @punctuation)
(curly_group_path_list "," @punctuation)
(curly_group_text_list "," @punctuation)
(color_definition spec: (curly_group "," @punctuation))
((word) @string.escape (#eq? @string.escape "~"))
((command_name) @string.escape
 (#match? @string.escape "^\\\\[%$&#_{}]$"))

; Preserve a useful fallback for simple standalone math tokens when no
; internal injection is loaded. Mixed lexical words need the math grammar.
((inline_formula (text (word) @variable)) (#match? @variable "^[A-Za-z]+$"))
((displayed_equation (text (word) @variable)) (#match? @variable "^[A-Za-z]+$"))
((math_environment (text (word) @variable)) (#match? @variable "^[A-Za-z]+$"))
((inline_formula (text (word) @number)) (#match? @number "^[0-9]+(?:\\.[0-9]+)?$"))
((displayed_equation (text (word) @number)) (#match? @number "^[0-9]+(?:\\.[0-9]+)?$"))
((math_environment (text (word) @number)) (#match? @number "^[0-9]+(?:\\.[0-9]+)?$"))
