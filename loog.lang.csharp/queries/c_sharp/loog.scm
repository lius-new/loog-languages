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
(method_declaration returns: (identifier) @type)
(using_directive "static" (identifier) @type)
(using_directive "static" (qualified_name name: (identifier) @type))

; Delimiters in type and declaration syntax are distinct from expression operators.
(type_argument_list ["<" ">"] @punctuation)
(type_parameter_list ["<" ">"] @punctuation)
(nullable_type "?" @punctuation)
(base_list ":" @punctuation)
(type_parameter_constraints_clause ":" @punctuation)
(subpattern ":" @punctuation)
(constructor_initializer ":" @punctuation)

; Members: enum members and const fields are constants; properties and fields are properties.
(enum_member_declaration name: (identifier) @constant)
(property_declaration name: (identifier) @property)
(field_declaration (variable_declaration (variable_declarator name: (identifier) @property)))
(event_field_declaration (variable_declaration (variable_declarator name: (identifier) @property)))
(field_declaration (modifier "const") (variable_declaration (variable_declarator name: (identifier) @constant)))
(local_declaration_statement (modifier "const") (variable_declaration (variable_declarator name: (identifier) @constant)))
(member_access_expression name: (identifier) @property)
(member_binding_expression name: (identifier) @property)
(subpattern (identifier) @property ":")
(object_creation_expression initializer: (initializer_expression (assignment_expression left: (identifier) @property)))
(implicit_object_creation_expression (initializer_expression (assignment_expression left: (identifier) @property)))
(tuple_element name: (identifier) @property)

; C# constant patterns are constant expressions, including qualified enum values.
(constant_pattern (member_access_expression expression: (identifier) @type name: (identifier) @constant))
(positional_pattern_clause (subpattern . (member_access_expression expression: (identifier) @type name: (identifier) @constant) .))
(enum_member_declaration value: (identifier) @constant)
(enum_member_declaration value: (binary_expression left: (identifier) @constant))
(enum_member_declaration value: (binary_expression right: (identifier) @constant))

; Known standard-library qualifiers are types in static member access. Arbitrary
; upper-case receivers are not types: a user-defined member can have that spelling.
((member_access_expression expression: (identifier) @type)
 (#any-of? @type "Array" "AttributeTargets" "BindingFlags" "CancellationToken" "Console" "Convert" "CultureInfo" "DateTime" "DateTimeOffset" "Directory" "Encoding" "Enumerable" "Environment" "File" "FileAccess" "FileMode" "FileShare" "GC" "Guid" "Interlocked" "JsonDocument" "JsonSerializer" "Math" "MathF" "Monitor" "NumberStyles" "Path" "Queryable" "Regex" "RegexOptions" "SeekOrigin" "String" "StringComparer" "StringComparison" "Task" "TaskCreationOptions" "TaskStatus" "Thread" "TimeSpan" "Timeout" "Tuple" "Type" "ValueTask" "ValueTuple" "Volatile"))
((member_access_expression expression: (identifier) @_enum name: (identifier) @constant)
 (#any-of? @_enum "AttributeTargets" "BindingFlags" "FileAccess" "FileMode" "FileShare" "NumberStyles" "RegexOptions" "SeekOrigin" "StringComparison" "TaskCreationOptions" "TaskStatus"))

; Lambda parameter declarations and direct receiver references have a local,
; structurally explicit relationship. Avoid guessing names in deeper scopes.
(implicit_parameter) @variable.parameter
((lambda_expression parameters: (implicit_parameter) @_parameter
    body: (member_access_expression expression: (identifier) @variable.parameter))
 (#eq? @_parameter @variable.parameter))
((lambda_expression parameters: (implicit_parameter) @_parameter body: (identifier) @variable.parameter)
 (#eq? @_parameter @variable.parameter))
((lambda_expression parameters: (parameter_list (parameter name: (identifier) @_parameter))
    body: (member_access_expression expression: (identifier) @variable.parameter))
 (#eq? @_parameter @variable.parameter))
((lambda_expression parameters: (parameter_list (parameter name: (identifier) @_parameter)) body: (identifier) @variable.parameter)
 (#eq? @_parameter @variable.parameter))

; Record positional components become properties. Match exact names only in
; the directly contained expression-bodied property, without crossing scopes.
((record_declaration (parameter_list (parameter name: (identifier) @_component))
    body: (declaration_list (property_declaration value: (arrow_expression_clause (identifier) @property))))
 (#eq? @_component @property))
((record_declaration (parameter_list (parameter name: (identifier) @_component))
    body: (declaration_list (property_declaration value: (arrow_expression_clause (binary_expression left: (identifier) @property)))))
 (#eq? @_component @property))
((record_declaration (parameter_list (parameter name: (identifier) @_component))
    body: (declaration_list (property_declaration value: (arrow_expression_clause (binary_expression right: (identifier) @property)))))
 (#eq? @_component @property))

; Exact primary-constructor parameter names in initializers and direct
; assignments in a constructor body are unambiguous without a scope engine.
((class_declaration (parameter_list (parameter name: (identifier) @_parameter))
    body: (declaration_list (property_declaration value: (identifier) @variable.parameter)))
 (#eq? @_parameter @variable.parameter))
((constructor_declaration parameters: (parameter_list (parameter name: (identifier) @_parameter))
    body: (arrow_expression_clause (assignment_expression right: (identifier) @variable.parameter)))
 (#eq? @_parameter @variable.parameter))
((accessor_declaration name: ["set" "init" "add" "remove"]
    body: (arrow_expression_clause (assignment_expression right: (identifier) @variable.parameter)))
 (#eq? @variable.parameter "value"))

; Methods and member calls. An unqualified PascalCase callable follows the
; usual C# method convention; local functions and delegates need scope data.
(method_declaration name: (identifier) @function.method)
(invocation_expression function: (identifier) @function)
(invocation_expression function: (generic_name (identifier) @function))
((invocation_expression function: (identifier) @function.method)
 (#match? @function.method "^[A-Z]"))
((invocation_expression function: (generic_name (identifier) @function.method))
 (#match? @function.method "^[A-Z]"))
(invocation_expression function: (member_access_expression name: (identifier) @function.method))
(invocation_expression function: (member_access_expression name: (generic_name (identifier) @function.method)))
(invocation_expression function: (conditional_access_expression (member_binding_expression name: (identifier) @function.method)))
(invocation_expression function: (conditional_access_expression (member_binding_expression name: (generic_name (identifier) @function.method))))
((invocation_expression function: (identifier) @operator)
 (#eq? @operator "nameof"))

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
(is_expression "is" @operator)
(is_pattern_expression "is" @operator)
(as_expression "as" @operator)
(and_pattern "and" @operator)
(or_pattern "or" @operator)
(negated_pattern "not" @operator)
(conditional_access_expression "?" @operator (member_binding_expression "." @operator))
[ "#define" "#undef" "#if" "#elif" "#else" "#endif" "#region" "#endregion" "#error"
  "#warning" "#line" "#pragma" "#nullable" "enable" "disable" "restore" ] @keyword

; Interpolation format specifiers ({value:C2}) are a string part.
(interpolation_format_clause) @string
(interpolation_format_clause ":" @punctuation)

; Documentation comments.
((comment) @comment.documentation
 (#match? @comment.documentation "^(///[^/]|/\\*\\*[^/])"))
