; Loog supplement to the upstream tree-sitter-c-sharp highlights.scm, listed after it
; so these patterns win ties. Fixes what it gets wrong or leaves plain: namespaces,
; type parameters (upstream calls them property.definition), enum members and consts,
; properties, calls and constructors, LINQ/pattern/preprocessor keywords, doc comments.

; Namespaces: using directives, namespace declarations and the qualifier of a qualified name.
(using_directive (identifier) @module)
(using_directive (qualified_name name: (identifier) @module))
(namespace_declaration name: (qualified_name name: (identifier) @module))
(file_scoped_namespace_declaration name: (identifier) @module)
(file_scoped_namespace_declaration name: (qualified_name name: (identifier) @module))
(qualified_name qualifier: (identifier) @module)
(qualified_name qualifier: (qualified_name name: (identifier) @module))
(qualified_name qualifier: (qualified_name qualifier: (qualified_name name: (identifier) @module)))
(qualified_name qualifier: (qualified_name qualifier: (qualified_name qualifier: (qualified_name name: (identifier) @module))))
(qualified_name qualifier: (qualified_name qualifier: (identifier) @module))
(qualified_name qualifier: (qualified_name qualifier: (qualified_name qualifier: (identifier) @module)))
(qualified_name qualifier: (qualified_name qualifier: (qualified_name qualifier: (qualified_name qualifier: (identifier) @module))))

; Type parameters are types, not properties.
(type_parameter name: (identifier) @type)
(type_parameter_constraints_clause . (identifier) @type)

; Members: enum members and const fields are constants; properties and fields are properties.
(enum_member_declaration name: (identifier) @constant)
(property_declaration name: (identifier) @property)
(field_declaration (variable_declaration (variable_declarator name: (identifier) @property)))
(event_field_declaration (variable_declaration (variable_declarator name: (identifier) @property)))
(field_declaration (modifier "const") (variable_declaration (variable_declarator name: (identifier) @constant)))

; Calls: plain calls are functions, calls through a receiver are methods.
(invocation_expression function: (identifier) @function)
(invocation_expression function: (generic_name (identifier) @function))
(invocation_expression function: (member_access_expression name: (identifier) @function.method))
(invocation_expression function: (member_access_expression name: (generic_name (identifier) @function.method)))
(invocation_expression function: (conditional_access_expression (member_binding_expression name: (identifier) @function.method)))
((invocation_expression function: (identifier) @function.builtin)
 (#eq? @function.builtin "nameof"))

; Constructors: `new T(...)`.
(object_creation_expression type: (identifier) @constructor)
(object_creation_expression type: (generic_name (identifier) @constructor))
(object_creation_expression type: (qualified_name name: (identifier) @constructor))

; this and base are self references, not plain keywords.
"this" @variable.builtin
"base" @variable.builtin

; Keywords upstream never lists: LINQ, pattern combinators, preprocessor.
[ "ascending" "descending" "orderby" "group" "by" "into" "join" "on" "equals"
  "and" "or" "not" ] @keyword
[ "#define" "#undef" "#if" "#elif" "#else" "#endif" "#region" "#endregion" "#error"
  "#warning" "#line" "#pragma" "#nullable" "enable" "disable" "restore" ] @keyword

; Interpolation format specifiers ({value:C2}) are a string part.
(interpolation_format_clause) @string.escape

; Documentation comments.
((comment) @comment.documentation
 (#match? @comment.documentation "^(///[^/]|/\\*\\*[^/])"))
