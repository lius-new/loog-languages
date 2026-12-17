; Loog supplement to the upstream tree-sitter-cpp highlights.scm, listed after it so
; these patterns win ties. Adds what it lacks: escapes, builtin types/constants,
; namespaces, constructors, methods, attributes, missing keywords, doc comments.

; Constants: leading underscores and the k-prefix convention (kMaxTasks) are constants.
((identifier) @constant
 (#match? @constant "^(_*[A-Z][A-Z0-9_]*|k[A-Z][A-Za-z0-9]*)$"))
(declaration (type_qualifier "constexpr") declarator: (init_declarator declarator: (identifier) @constant))
; A macro call such as LOG(...) is still a call; concepts are types.
(call_expression function: (identifier) @function)
(concept_definition name: (identifier) @type)
(null) @constant.builtin
(null "nullptr" @constant.builtin)
(true) @constant.builtin
(false) @constant.builtin
((identifier) @constant.builtin
 (#any-of? @constant.builtin "stdin" "stdout" "stderr" "EOF"))

; Literals.
(char_literal) @string
(escape_sequence) @string.escape
(user_defined_literal (literal_suffix) @number)
((preproc_arg) @number
 (#match? @number "^(0[xX][0-9a-fA-F]+|0[bB][01]+|[0-9][0-9.']*([eE][+-]?[0-9]+)?)[uUlLfF]*$"))
((preproc_arg) @string
 (#match? @string "^\"[^\"]*\"$"))

; Function-like macro names are functions, like their calls.
(preproc_function_def name: (identifier) @function)

; Keywords the upstream query never lists.
[ "goto" "register" "restrict" "noreturn" "alignas" "alignof" "asm" "thread_local"
  "operator" "static_assert" "constexpr" ] @keyword
(decltype "decltype" @keyword)
(auto) @keyword
(storage_class_specifier) @keyword
(type_qualifier) @keyword
(template_function name: (identifier) @keyword
 (#any-of? @keyword "static_cast" "dynamic_cast" "const_cast" "reinterpret_cast"))

; Builtin types.
(primitive_type) @type.builtin
(sized_type_specifier ["unsigned" "signed" "long" "short"] @type.builtin)
((type_identifier) @type.builtin
 (#any-of? @type.builtin "size_t" "ssize_t" "ptrdiff_t" "intptr_t" "uintptr_t" "intmax_t" "uintmax_t"
   "int8_t" "int16_t" "int32_t" "int64_t" "uint8_t" "uint16_t" "uint32_t" "uint64_t"
   "wchar_t" "char8_t" "char16_t" "char32_t" "FILE" "va_list" "sig_atomic_t" "off_t" "time_t"))

; Namespaces: lower-case ones are modules (upstream types the capitalised ones).
((namespace_identifier) @module
 (#match? @module "^[a-z_]"))
(using_declaration "namespace" (qualified_identifier name: (identifier) @module))
(using_declaration "namespace" . (identifier) @module)

; Methods called through . or ->.
(call_expression function: (field_expression field: (field_identifier) @function.method))
(template_method name: (field_identifier) @function.method)

; Constructors and destructors: a function named like the enclosing class.
(destructor_name (identifier) @constructor)
(class_specifier name: (type_identifier) @_class
  body: (field_declaration_list
    [(function_definition declarator: (function_declarator declarator: (identifier) @constructor))
     (declaration declarator: (function_declarator declarator: (identifier) @constructor))
     (field_declaration declarator: (function_declarator declarator: (identifier) @constructor))])
  (#eq? @_class @constructor))
(struct_specifier name: (type_identifier) @_struct
  body: (field_declaration_list
    [(function_definition declarator: (function_declarator declarator: (identifier) @constructor))
     (declaration declarator: (function_declarator declarator: (identifier) @constructor))
     (field_declaration declarator: (function_declarator declarator: (identifier) @constructor))])
  (#eq? @_struct @constructor))

; Attributes: [[nodiscard]], __attribute__((...)), __declspec(...).
(attribute name: (identifier) @attribute)
(attribute prefix: (identifier) @module)
(attribute_specifier ["__attribute__" "__attribute"] @function)
(ms_declspec_modifier "__declspec" @function)
(ms_declspec_modifier (identifier) @attribute)
(preproc_defined "defined" @function)

; Documentation comments.
((comment) @comment.documentation
 (#match? @comment.documentation "^(///|//!|/\\*[*!][^/])"))

; Parameters: names in function, method and lambda declarations. Uses in the body are
; not marked: that needs scope analysis.
(parameter_declaration declarator: (identifier) @variable.parameter)
(parameter_declaration declarator: (_ declarator: (identifier) @variable.parameter))
(parameter_declaration declarator: (_ declarator: (_ declarator: (identifier) @variable.parameter)))
(parameter_declaration declarator: (reference_declarator (identifier) @variable.parameter))
(parameter_declaration declarator: (reference_declarator (_ declarator: (identifier) @variable.parameter)))
(optional_parameter_declaration declarator: (identifier) @variable.parameter)
(optional_parameter_declaration declarator: (_ declarator: (identifier) @variable.parameter))
(optional_parameter_declaration declarator: (reference_declarator (identifier) @variable.parameter))
(variadic_parameter_declaration declarator: (variadic_declarator (identifier) @variable.parameter))
(variadic_parameter_declaration declarator: (reference_declarator (variadic_declarator (identifier) @variable.parameter)))
