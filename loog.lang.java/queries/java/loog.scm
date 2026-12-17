; Loog supplement to the upstream tree-sitter-java highlights.scm, listed after it so
; these patterns win ties. Adds what it leaves out or gets wrong: package and import
; paths (modules and types), constructors, field accesses, annotation @, javadoc
; comments, super and var.

; Packages and imports: lower-case segments are modules, a capitalised last segment
; of an import is a type.
(package_declaration (identifier) @module)
(package_declaration (scoped_identifier name: (identifier) @module))
(package_declaration (scoped_identifier scope: (identifier) @module))
((scoped_identifier scope: (identifier) @module)
 (#match? @module "^[a-z]"))
((scoped_identifier scope: (scoped_identifier name: (identifier) @module))
 (#match? @module "^[a-z]"))
(import_declaration (scoped_identifier name: (identifier) @type
 (#match? @type "^[A-Z][A-Za-z0-9]*$")))
(import_declaration (scoped_identifier scope: (scoped_identifier name: (identifier) @type
 (#match? @type "^[A-Z][A-Za-z0-9]*$"))))

(import_declaration (scoped_identifier name: (identifier) @module) (asterisk))

; Records are types (upstream only names classes, interfaces and enums).
(record_declaration name: (identifier) @type)

; Constructors: declarations and `new T(...)`.
(constructor_declaration name: (identifier) @constructor)
(compact_constructor_declaration name: (identifier) @constructor)
(object_creation_expression type: (type_identifier) @constructor)
(object_creation_expression type: (generic_type (type_identifier) @constructor))
(object_creation_expression type: (scoped_type_identifier (type_identifier) @constructor))

; Fields accessed through an object.
(field_access field: (identifier) @property)
((field_access field: (identifier) @constant)
 (#match? @constant "^[A-Z][A-Z0-9_]+$"))

; super is a self reference like this.
(super) @variable.builtin

; `var` is a keyword-like type placeholder.
((type_identifier) @keyword
 (#eq? @keyword "var"))
"@interface" @keyword

; Annotations: the @ belongs to the annotation.
(annotation "@" @attribute)
(marker_annotation "@" @attribute)

; Javadoc comments.
((block_comment) @comment.documentation
 (#match? @comment.documentation "^/\\*\\*[^/]"))

; Parameters: methods, constructors, records, lambdas. Uses in the body are not marked:
; that needs scope analysis.
(formal_parameter name: (identifier) @variable.parameter)
(spread_parameter (variable_declarator name: (identifier) @variable.parameter))
(lambda_expression parameters: (identifier) @variable.parameter)
(inferred_parameters (identifier) @variable.parameter)
