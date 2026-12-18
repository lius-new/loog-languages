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
(destructor_name (identifier) @function.method)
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

; Scope resolution and member access are operators. Template brackets, by
; contrast, delimit parameter or argument lists rather than compare values.
["::" "." ".*" "->*"] @operator
"sizeof" @operator
(conditional_expression ":" @operator)
(template_argument_list ["<" ">"] @punctuation)
(template_parameter_list ["<" ">"] @punctuation)

; These multi-character tokens are not the ordinary array or tuple brackets.
["[[" "]]" "()" "[]"] @punctuation
(raw_string_literal ["(" ")"] @string)

; A direct field-declarator function is a member function, independent of
; whether its declaration includes a body or an attribute.
(function_declarator declarator: (field_identifier) @function.method)
(enumerator name: (identifier) @constant)

; The untyped declaration with a trailing return type is a deduction guide.
(declaration !type
  declarator: (function_declarator
    declarator: (identifier) @type
    (trailing_return_type)))

; Standard library names have dedicated roles only in their standard
; namespaces, so local functions, classes and variables with the same spelling
; keep their usual syntactic roles.
((qualified_identifier scope: (namespace_identifier) @_std
  name: [(identifier) @function.builtin
         (template_function name: (identifier) @function.builtin)])
 (#eq? @_std "std")
 (#any-of? @function.builtin
   "move" "forward" "swap" "exchange" "as_const" "invoke" "bind" "bind_front"
   "make_unique" "make_shared" "make_pair" "make_tuple" "tie" "get" "apply"
   "visit" "holds_alternative" "get_if" "from_chars" "to_chars" "to_string"
   "min" "max" "clamp" "minmax" "find" "find_if" "min_element" "max_element"
   "sort" "stable_sort" "copy" "transform" "accumulate" "reduce" "distance"
   "advance" "next" "prev" "begin" "end" "size" "empty" "data"
   "quoted" "setprecision" "setw" "setfill" "fixed" "scientific" "defaultfloat"
   "boolalpha" "noboolalpha" "endl" "ends" "flush" "hex" "dec" "oct"))
((qualified_identifier scope: (namespace_identifier) @_std
  name: (qualified_identifier scope: (namespace_identifier) @_part
    name: [(identifier) @function.builtin
           (template_function name: (identifier) @function.builtin)]))
 (#eq? @_std "std")
 (#any-of? @_part "ranges" "views" "chrono")
 (#any-of? @function.builtin
   "find" "find_if" "min" "max" "min_element" "max_element" "sort" "copy"
   "transform" "filter" "reverse" "take" "drop" "iota" "all" "join" "split"
   "count" "distance" "begin" "end" "duration_cast" "time_point_cast" "floor" "ceil" "round"))
((qualified_identifier scope: (namespace_identifier) @_std name: (identifier) @variable.builtin)
 (#eq? @_std "std")
 (#any-of? @variable.builtin "cin" "cout" "cerr" "clog" "wcin" "wcout" "wcerr" "wclog"))
((qualified_identifier scope: (namespace_identifier) @_std name: (identifier) @constant.builtin)
 (#eq? @_std "std")
 (#any-of? @constant.builtin "nullopt" "in_place" "dynamic_extent" "nothrow" "defer_lock" "try_to_lock" "adopt_lock"))
((qualified_identifier scope: (namespace_identifier) @_std
  name: (qualified_identifier scope: (namespace_identifier) @_string name: (identifier) @constant.builtin))
 (#eq? @_std "std")
 (#any-of? @_string "string" "string_view" "wstring" "wstring_view" "u8string" "u8string_view" "u16string" "u16string_view" "u32string" "u32string_view")
 (#eq? @constant.builtin "npos"))
((qualified_identifier scope: (namespace_identifier) @_std
  name: (qualified_identifier scope: (namespace_identifier) @type))
 (#eq? @_std "std")
 (#any-of? @type "string" "string_view" "wstring" "wstring_view" "u8string" "u8string_view" "u16string" "u16string_view" "u32string" "u32string_view"))
((qualified_identifier scope: (namespace_identifier) @_std
  name: [(identifier) @type (template_function name: (identifier) @type)])
 (#eq? @_std "std")
 (#any-of? @type
   "string" "wstring" "u8string" "u16string" "u32string" "string_view" "wstring_view"
   "vector" "array" "deque" "list" "forward_list" "map" "multimap" "set" "multiset"
   "unordered_map" "unordered_set" "span" "optional" "variant" "tuple" "pair"
   "unique_ptr" "shared_ptr" "weak_ptr" "function" "bitset" "complex"
   "exception" "runtime_error" "logic_error" "invalid_argument" "out_of_range"
   "length_error" "domain_error" "range_error" "overflow_error" "underflow_error" "system_error"))

; Inside a class, tree-sitter represents member templates with ordinary
; identifiers instead of field_identifiers.
(field_declaration_list
  (template_declaration
    [(function_definition declarator:
       [(function_declarator declarator: (identifier) @function.method)
        (reference_declarator (function_declarator declarator: (identifier) @function.method))
        (pointer_declarator declarator: (function_declarator declarator: (identifier) @function.method))])
     (declaration declarator:
       [(function_declarator declarator: (identifier) @function.method)
        (reference_declarator (function_declarator declarator: (identifier) @function.method))
        (pointer_declarator declarator: (function_declarator declarator: (identifier) @function.method))])]))
((class_specifier name: (type_identifier) @_class
  body: (field_declaration_list
    (template_declaration
      [(function_definition declarator: (function_declarator declarator: (identifier) @constructor))
       (declaration declarator: (function_declarator declarator: (identifier) @constructor))])))
  (#eq? @_class @constructor))
((struct_specifier name: (type_identifier) @_struct
  body: (field_declaration_list
    (template_declaration
      [(function_definition declarator: (function_declarator declarator: (identifier) @constructor))
       (declaration declarator: (function_declarator declarator: (identifier) @constructor))])))
  (#eq? @_struct @constructor))

; Direct constructor initializers can use the actual parameter declaration:
; the constructor body and its local scopes have not started yet.
((function_definition
  declarator: (function_declarator
    parameters: (parameter_list
      (parameter_declaration declarator: [(identifier) @_parameter
        (reference_declarator (identifier) @_parameter)
        (pointer_declarator declarator: (identifier) @_parameter)])))
  (field_initializer_list (field_initializer
    [(initializer_list (identifier) @variable.parameter)
     (argument_list (identifier) @variable.parameter)
     (initializer_list (call_expression arguments: (argument_list (identifier) @variable.parameter)))
     (argument_list (call_expression arguments: (argument_list (identifier) @variable.parameter)))])))
 (#eq? @_parameter @variable.parameter))

; A single-return, parameterless getter cannot introduce a shadowing local
; declaration. Resolve its returned field against its actual class definition.
((field_declaration_list
  (function_definition declarator:
    [(function_declarator parameters: (parameter_list) @_parameters)
     (reference_declarator (function_declarator parameters: (parameter_list) @_parameters))
     (pointer_declarator declarator: (function_declarator parameters: (parameter_list) @_parameters))]
    body: (compound_statement . (return_statement (identifier) @property) .))
  (field_declaration declarator: (field_identifier) @_member))
 (#match? @_parameters "^\\(\\s*\\)$") (#eq? @_member @property))
((field_declaration_list
  (field_declaration declarator: (field_identifier) @_member)
  (function_definition declarator:
    [(function_declarator parameters: (parameter_list) @_parameters)
     (reference_declarator (function_declarator parameters: (parameter_list) @_parameters))
     (pointer_declarator declarator: (function_declarator parameters: (parameter_list) @_parameters))]
    body: (compound_statement . (return_statement (identifier) @property) .)))
 (#match? @_parameters "^\\(\\s*\\)$") (#eq? @_member @property))
