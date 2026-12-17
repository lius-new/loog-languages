; Loog supplement to the upstream tree-sitter-kotlin highlights.scm, listed after it so
; these patterns win ties. Fixes what it misses: function names behind modifiers
; (the upstream anchor only works without them), package/import paths, constants,
; class references, constructor calls, methods, soft keywords, string templates.

; Capitalised identifiers used as expressions are class/object references.
((simple_identifier) @type
 (#match? @type "^[A-Z][A-Za-z0-9]*[a-z][A-Za-z0-9]*$"))
; ALL_CAPS identifiers are constants, also after a dot.
((simple_identifier) @constant
 (#match? @constant "^[A-Z][A-Z0-9_]+$"))

; Function names: the first simple identifier of a declaration, whatever precedes it.
(function_declaration (simple_identifier) @function)

; Calls: Foo(...) builds an object, x.foo(...) is a method call.
((call_expression . (simple_identifier) @constructor)
 (#match? @constructor "^[A-Z][A-Za-z0-9]*[a-z][A-Za-z0-9]*$"))
(call_expression
  (navigation_expression
    (navigation_suffix (simple_identifier) @function.method) .))

; Package and import paths: lower-case segments are modules, capitalised ones types.
"package" @keyword
(package_header (identifier (simple_identifier) @module))
((import_header (identifier (simple_identifier) @module))
 (#match? @module "^[a-z]"))
((import_header (identifier (simple_identifier) @type))
 (#match? @type "^[A-Z]"))
(import_alias (type_identifier) @type)

; Soft keywords and operators that are words.
[ "companion" "by" "where" "as" "as?" "in" "is" ] @keyword
(getter "get" @keyword)
(setter "set" @keyword)

; Builtin types the upstream list lacks.
((type_identifier) @type.builtin
 (#any-of? @type.builtin "Unit" "Any" "Nothing"))

; String templates: $name is a variable.
(interpolated_identifier) @variable

; KDoc comments.
((multiline_comment) @comment.documentation
 (#match? @comment.documentation "^/\\*\\*[^/]"))
