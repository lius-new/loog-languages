; Loog supplement to the upstream tree-sitter-scala highlights.scm, listed after it so
; these patterns win ties. Fixes what it misses or overrides: package/import paths,
; constructors (the upstream "capitalised identifier is a type" rule runs last and
; hides them), modifiers (typed as qualifiers), builtin types, case class fields,
; identifiers inside string interpolations (otherwise they take the string colour),
; escapes and scaladoc.

; Packages and imports: every segment is a module, capitalised ones are types.
(package_clause name: (package_identifier (identifier) @module))
(import_declaration (identifier) @module)
((import_declaration (identifier) @type)
 (#match? @type "^[A-Z]"))
(import_declaration (namespace_selectors (identifier) @type))
(as_renamed_identifier name: (identifier) @type)
"as" @keyword

; Constructors: Foo(...) calls and case class patterns.
((call_expression function: (identifier) @constructor)
 (#match? @constructor "^[A-Z]"))
(case_class_pattern type: (type_identifier) @constructor)

; Modifiers are keywords.
[ "abstract" "final" "lazy" "sealed" "private" "protected" ] @keyword
(opaque_modifier) @keyword
(transparent_modifier) @keyword
(open_modifier) @keyword

; Builtin types.
((type_identifier) @type.builtin
 (#any-of? @type.builtin "Int" "Long" "Short" "Byte" "Float" "Double" "Boolean" "Char" "String"
   "Unit" "Any" "AnyRef" "AnyVal" "Nothing" "Null"))

; Fields: case class parameters and val/var class parameters are properties.
(class_definition "case"
  class_parameters: (class_parameters (class_parameter name: (identifier) @property)))
(class_parameter ["val" "var"] name: (identifier) @property)

; Capitalised vals are constants.
((val_definition pattern: (identifier) @constant)
 (#match? @constant "^[A-Z]"))

; Identifiers inside ${...} and $name in interpolated strings are code, not string.
((interpolation (identifier) @variable) (#not-match? @variable "^[A-Z]"))
((interpolation (block (identifier) @variable)) (#not-match? @variable "^[A-Z]"))
((interpolation (block (field_expression value: (identifier) @variable))) (#not-match? @variable "^[A-Z]"))
((interpolation (block (field_expression value: (field_expression value: (identifier) @variable)))) (#not-match? @variable "^[A-Z]"))
((interpolation (block (call_expression function: (field_expression value: (identifier) @variable)))) (#not-match? @variable "^[A-Z]"))
((interpolation (block (call_expression arguments: (arguments (identifier) @variable)))) (#not-match? @variable "^[A-Z]"))
((interpolation (block (call_expression arguments: (arguments (field_expression value: (identifier) @variable))))) (#not-match? @variable "^[A-Z]"))

; String parts and docs.
(escape_sequence) @string.escape
((block_comment) @comment.documentation
 (#match? @comment.documentation "^/\\*\\*[^/]"))
