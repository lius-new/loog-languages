; Loog supplement to the upstream tree-sitter-objc highlights.scm, listed after it so
; these patterns win ties. Upstream's query only says "; inherits: c" and the C
; base query is not part of this package, so comments, strings, numbers, keywords,
; types, calls and constants were all left plain. This file supplies that C base
; (adapted to this grammar) and a few Objective-C refinements.

(comment) @comment
((comment) @comment.documentation
 (#match? @comment.documentation "^(///|//!|/\\*[*!][^/])"))

; Literals.
(string_literal) @string
(system_lib_string) @string
(char_literal) @string
(escape_sequence) @string.escape
(number_literal) @number

; Constants.
((identifier) @constant
 (#match? @constant "^(_*[A-Z][A-Z0-9_]*|k[A-Z][A-Za-z0-9]*)$"))
(null) @constant.builtin
(true) @constant.builtin
(false) @constant.builtin
((identifier) @constant.builtin
 (#any-of? @constant.builtin "nil" "Nil" "NULL" "YES" "NO" "stdin" "stdout" "stderr" "EOF"))

; Keywords.
[ "break" "case" "const" "continue" "default" "do" "else" "enum" "extern" "for" "goto" "if"
  "inline" "return" "sizeof" "static" "struct" "switch" "typedef" "union" "volatile" "while"
  "register" "restrict" "auto" "defined" "@encode" "bycopy" "byref" "inout" "out" ] @keyword
(storage_class_specifier) @keyword
(type_qualifier ["const" "volatile" "restrict" "__autoreleasing" "__block" "__bridge"
  "__bridge_retained" "__bridge_transfer" "__strong" "__unsafe_unretained" "__weak"] @keyword)
["@required" "@optional" "@package" "@private" "@protected" "@public"] @keyword
(visibility_specification) @keyword
(property_attribute (identifier) @keyword)
(preproc_directive) @keyword
(statement_identifier) @type

; Types.
(type_identifier) @type
(primitive_type) @type.builtin
(sized_type_specifier ["unsigned" "signed" "long" "short"] @type.builtin)
(typedefed_specifier) @type.builtin
((type_identifier) @type.builtin
 (#any-of? @type.builtin "instancetype" "BOOL" "SEL" "IMP" "id" "Class" "NSInteger" "NSUInteger"
   "CGFloat" "size_t" "ssize_t" "ptrdiff_t" "intptr_t" "uintptr_t" "int8_t" "int16_t" "int32_t"
   "int64_t" "uint8_t" "uint16_t" "uint32_t" "uint64_t" "wchar_t" "FILE" "va_list"))

; Protocol names and capitalised message receivers ([NSError errorWith...]) are types.
(protocol_declaration . (identifier) @type)
((message_expression receiver: (identifier) @type)
 (#match? @type "^[A-Z][A-Za-z0-9]*[a-z][A-Za-z0-9]*$"))

; Properties and fields.
(field_identifier) @property
(struct_declarator (pointer_declarator declarator: (identifier) @property))

; Calls and macros.
(call_expression function: (identifier) @function)
(call_expression function: (field_expression field: (field_identifier) @function))
(function_declarator declarator: (identifier) @function)
(preproc_function_def name: (identifier) @function.macro)
(preproc_def name: (identifier) @constant)
(preproc_defined "defined" @function)
(preproc_call directive: (preproc_directive) @keyword)

; Annotation macros after a method declaration (NS_DESIGNATED_INITIALIZER).
(method_declaration (identifier) @attribute
 (#match? @attribute "^[A-Z][A-Z0-9_]+$"))

; Attributes: __attribute__((...)), __declspec(...), [[...]].
(attribute_specifier ["__attribute__" "__attribute"] @function)
(ms_declspec_modifier "__declspec" @function)
(ms_declspec_modifier (identifier) @attribute)
(attribute name: (identifier) @attribute)
