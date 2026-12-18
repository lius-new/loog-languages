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

; Constructor parameters are parameters at the declaration; explicit val/var fields are properties.
(class_definition "case"
  class_parameters: (class_parameters (class_parameter name: (identifier) @variable.parameter)))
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

; Scala object/singleton declarations are modules, parameterized enum cases
; and extractor paths are constructors, and unit-like cases are constants.
(object_definition name: (identifier) @module)
(object_definition "case" name: (identifier) @constant)
(full_enum_case name: (identifier) @constructor)
(simple_enum_case name: (identifier) @constant)
(case_class_pattern type: (stable_type_identifier (type_identifier) @constructor))
((call_expression function: (field_expression field: (identifier) @constructor))
 (#match? @constructor "^[A-Z]"))
((case_clause pattern: (identifier) @constant) (#match? @constant "^[A-Z]"))

; Top-level Scala 3 definitions are free functions. Symbolic method names
; have the same role as ordinary method definitions.
(function_definition name: (operator_identifier) @function.method)
(function_declaration name: (operator_identifier) @function.method)
(compilation_unit (function_definition name: [(identifier) (operator_identifier)] @function))
(compilation_unit (function_declaration name: [(identifier) (operator_identifier)] @function))
(lambda_expression parameters: (identifier) @variable.parameter)

; Member storage declarations in classes, and explicitly modified object vals.
(class_definition body: (template_body (val_definition pattern: (identifier) @property)))
(class_definition body: (template_body (var_definition pattern: (identifier) @property)))
(object_definition body: (template_body (val_definition (modifiers) pattern: (identifier) @property)))
((val_definition pattern: (identifier) @constant) (#match? @constant "^[A-Z]"))

; Qualified paths denote namespaces; imported terminal class names remain types.
(import_declaration path: (identifier) @module . path: (identifier))
(import_declaration path: (identifier) @module . [(namespace_wildcard) (namespace_selectors)])
((import_declaration path: (identifier) @property) @_import
 (#match? @_import "^import\\s+scala\\.concurrent\\.ExecutionContext\\.Implicits\\.global$")
 (#eq? @property "global"))
((field_expression value: (identifier) @module)
 (#any-of? @module "scala" "java" "mutable" "immutable" "collection" "concurrent" "sys" "math" "Console"))

; Explicit generic invocation and commonly used parameterless collection
; and conversion methods. Avoid guessing project member names.
((generic_function function: (field_expression field: (identifier) @function.method))
 (#match? @function.method "^[a-z_]"))
((field_expression field: (identifier) @function.method)
 (#any-of? @function.method "toInt" "toIntOption" "toLong" "toDouble" "toFloat" "toString"
  "toUpperCase" "toLowerCase" "toOption" "toList" "toVector" "toSeq" "toMap" "values"
  "valuesIterator" "iterator" "linesIterator" "zipWithIndex" "head" "tail" "sum" "view"
  "left" "right" "stripMargin" "getMessage" "mkString" "seconds"))

; Scala Predef functions and the inherited synchronization primitive, at
; invocation sites. A direct standard function value can also be passed.
((call_expression function: (identifier) @function.builtin)
 (#any-of? @function.builtin "println" "print" "require" "assert" "assume" "identity"
  "locally" "implicitly" "summon" "synchronized"))
((arguments (identifier) @function.builtin) (#eq? @function.builtin "identity"))
((identifier) @constant.builtin (#any-of? @constant.builtin "None" "Nil"))
((type_identifier) @constant.builtin (#any-of? @constant.builtin "None" "Nil"))
(wildcard) @variable.builtin
((namespace_wildcard) @variable.builtin (#eq? @variable.builtin "_"))

; The annotation sigil and its actual name form the attribute; argument
; expressions retain their own roles.
(annotation "@" @attribute name: (type_identifier) @attribute)
