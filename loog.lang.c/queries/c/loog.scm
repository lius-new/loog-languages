; Loog supplement to the upstream tree-sitter-c highlights.scm, listed after it so
; these patterns win ties. The upstream query has no escapes, no builtin
; types/constants and misses goto, storage classes and attribute keywords.

; Constants: leading underscores (_WIN32, __VA_ARGS__) are still macro constants.
((identifier) @constant
 (#match? @constant "^_*[A-Z][A-Z0-9_]*$"))
; A macro call such as LOG(...) or MIN(...) is still a call.
(call_expression function: (identifier) @function)
(null) @constant.builtin
(true) @constant.builtin
(false) @constant.builtin
((identifier) @constant.builtin
 (#any-of? @constant.builtin "stdin" "stdout" "stderr" "EOF"))

; Literals: a character literal is a string; its escapes are escapes.
(char_literal) @string
(escape_sequence) @string.escape
; Simple macro values are not parsed further; classify the obvious ones.
((preproc_arg) @number
 (#match? @number "^(0[xX][0-9a-fA-F]+|0[bB][01]+|[0-9][0-9.]*([eE][+-]?[0-9]+)?)[uUlLfF]*$"))
((preproc_arg) @string
 (#match? @string "^\"[^\"]*\"$"))

; Function-like macro names are functions, like their calls.
(preproc_function_def name: (identifier) @function)

; Keywords the upstream query never lists.
[ "goto" "register" "auto" "restrict" "_Atomic" "_Noreturn" "noreturn" "alignas" "_Alignas"
  "alignof" "_Alignof" "__alignof__" "offsetof" "asm" "__asm__" "thread_local" "__thread"
  "__inline" "__inline__" "__restrict__" "__extension__" "constexpr" ] @keyword
(storage_class_specifier) @keyword
(type_qualifier) @keyword
(alignas_qualifier ["alignas" "_Alignas"] @keyword)

; Builtin types: primitives and the sized/stdint family, like the editor fallback.
(primitive_type) @type.builtin
(sized_type_specifier ["unsigned" "signed" "long" "short"] @type.builtin)
((type_identifier) @type.builtin
 (#any-of? @type.builtin "size_t" "ssize_t" "ptrdiff_t" "intptr_t" "uintptr_t" "intmax_t" "uintmax_t"
   "int8_t" "int16_t" "int32_t" "int64_t" "uint8_t" "uint16_t" "uint32_t" "uint64_t"
   "wchar_t" "bool" "FILE" "va_list" "sig_atomic_t" "off_t" "time_t"))

; Preprocessor operators and attribute-like specifiers are callable-looking in the fallback.
(preproc_defined "defined" @function)
(attribute_specifier ["__attribute__" "__attribute"] @function)
(ms_declspec_modifier "__declspec" @function)
(ms_declspec_modifier (identifier) @attribute)
(attribute name: (identifier) @attribute)
(attribute prefix: (identifier) @module)

; Documentation comments.
((comment) @comment.documentation
 (#match? @comment.documentation "^(///|//!|/\\*[*!][^/])"))

; Parameters: names in function definitions, prototypes, function pointers. Uses in the
; body are not marked: that needs scope analysis.
(parameter_declaration declarator: (identifier) @variable.parameter)
(parameter_declaration declarator: (_ declarator: (identifier) @variable.parameter))
(parameter_declaration declarator: (_ declarator: (_ declarator: (identifier) @variable.parameter)))
(parameter_declaration declarator: (function_declarator declarator: (parenthesized_declarator (pointer_declarator declarator: (identifier) @variable.parameter))))
