; Supplement to the pinned Objective-C query. The package does not load a
; separate C query, so the common C lexical and semantic classes live here too.

(comment) @comment
((comment) @comment.documentation
 (#match? @comment.documentation "^(///|//!|/\\*[*!][^/])"))

; Literals and NSString prefix.
(string_literal) @string
(string_literal "@" @string)
(system_lib_string) @string
(char_literal) @string
(escape_sequence) @string.escape
(number_literal) @number

; Constants and compiler predefined bindings.
((identifier) @constant
 (#match? @constant "^(_*[A-Z][A-Z0-9_]*|k[A-Z][A-Za-z0-9]*)$"))
(null) @constant.builtin
(true) @constant.builtin
(false) @constant.builtin
((identifier) @constant.builtin
 (#any-of? @constant.builtin "nil" "Nil" "NULL" "YES" "NO" "stdin" "stdout" "stderr" "EOF"
   "__FILE__" "__LINE__" "__func__" "__PRETTY_FUNCTION__" "__COUNTER__"))
((identifier) @variable.builtin
 (#any-of? @variable.builtin "self" "super" "_cmd"))
(enumerator name: (identifier) @constant)

; PascalCase enum members and framework constants in ordinary value slots.
; Type contexts, selectors, callable declarations, and class receivers have
; their own later captures. Local PascalCase variables are ambiguous in syntax.
([
  (assignment_expression right: (identifier) @constant)
  (init_declarator value: (identifier) @constant)
  (binary_expression left: (identifier) @constant)
  (binary_expression right: (identifier) @constant)
  (conditional_expression consequence: (identifier) @constant)
  (conditional_expression alternative: (identifier) @constant)
  (return_statement (identifier) @constant)
  (argument_list (identifier) @constant)
  (message_expression ":" . (identifier) @constant)
  (dictionary_pair (identifier) @constant)
 ]
 (#match? @constant "^[A-Z][A-Za-z0-9_]*$"))
((declaration
   (pointer_declarator (type_qualifier "const") declarator: (identifier) @constant))
 (#match? @constant "^[A-Zk][A-Za-z0-9_]*$"))

; Keywords, directives and qualifiers.
[ "break" "case" "const" "continue" "default" "do" "else" "enum" "extern" "for" "goto" "if"
  "inline" "return" "sizeof" "static" "struct" "switch" "typedef" "union" "volatile" "while"
  "register" "restrict" "auto" "defined" "@encode" "bycopy" "byref" "inout" "out" ] @keyword
(storage_class_specifier) @keyword
(type_qualifier ["const" "volatile" "restrict" "__autoreleasing" "__block" "__bridge"
  "__bridge_retained" "__bridge_transfer" "__strong" "__unsafe_unretained" "__weak"] @keyword)
["@required" "@optional" "@package" "@private" "@protected" "@public" "in"] @keyword
(visibility_specification) @keyword
(property_attribute (identifier) @attribute)
(type_qualifier ["_Nonnull" "_Nullable" "_Nullable_result" "_Null_unspecified"
  "__nonnull" "__nullable"] @attribute)
(preproc_directive) @keyword
["#define" "#undef" "#include" "#import"] @keyword
(statement_identifier) @type

; Built-in primitive C types and Objective-C object/typedef names.
(type_identifier) @type
(primitive_type) @type.builtin
(sized_type_specifier ["unsigned" "signed" "long" "short"] @type.builtin)
(typedefed_specifier ["BOOL" "IMP" "SEL" "Class" "id"] @type)
((type_identifier) @type.builtin
 (#any-of? @type.builtin "size_t" "ssize_t" "ptrdiff_t" "intptr_t" "uintptr_t"
   "int8_t" "int16_t" "int32_t" "int64_t" "uint8_t" "uint16_t" "uint32_t"
   "uint64_t" "wchar_t" "FILE" "va_list"))

; Declared classes, protocols, categories and class message receivers.
(protocol_declaration . (identifier) @type)
(class_interface category: (identifier) @type)
(class_implementation category: (identifier) @type)
((message_expression receiver: (identifier) @type)
 (#match? @type "^[A-Z][A-Za-z0-9]*[a-z][A-Za-z0-9]*$"))

; Fields, ivars and properties. Synthesized ivars commonly use a leading
; underscore. Declaration-specific captures below restore local parameters.
(field_identifier) @property
(struct_declarator (pointer_declarator declarator: (identifier) @property))
((identifier) @property
 (#match? @property "^_[a-z][A-Za-z0-9_]*$"))
(init_declarator declarator: (identifier) @variable
 (#match? @variable "^_[a-z][A-Za-z0-9_]*$"))
(declaration declarator: (pointer_declarator declarator: (identifier) @variable)
 (#match? @variable "^_[a-z][A-Za-z0-9_]*$"))

; Ordinary function and block calls, declaration parameters and method selectors.
(call_expression function: (identifier) @function)
(call_expression function: (field_expression field: (field_identifier) @function))
(function_declarator declarator: (identifier) @function)
(parameter_declaration declarator: (identifier) @variable.parameter)
(parameter_declaration declarator: (pointer_declarator declarator: (identifier) @variable.parameter))
(parameter_declaration declarator: (pointer_declarator declarator: (pointer_declarator declarator: (identifier) @variable.parameter)))
(block_literal (type_name (function_declarator declarator: (identifier) @type)))
(method_definition ["+" "-"] @operator)
(method_declaration ["+" "-"] @operator)
(method_identifier ":" @punctuation)
(method_parameter ":" @punctuation)
(method_parameter (identifier) @variable.parameter)
(method_parameter declarator: (identifier) @variable.parameter)
(message_expression method: (identifier) @function.method)
(selector_expression (identifier) @function.method)
(selector_expression (method_identifier (identifier) @function.method))

; Macros and annotation macros.
(preproc_function_def name: (identifier) @function.macro)
(preproc_params (identifier) @variable.parameter)
(preproc_def name: (identifier) @constant)
(preproc_defined "defined" @function)
(preproc_call directive: (preproc_directive) @keyword)
((call_expression function: (identifier) @function.macro)
 (#match? @function.macro "^[A-Z][A-Z0-9_]+$"))
([
   (identifier) @function.macro
   (type_identifier) @function.macro
 ]
 (#any-of? @function.macro "NS_ENUM" "NS_OPTIONS" "NS_CLOSED_ENUM" "NS_ERROR_ENUM"
   "CF_ENUM" "CF_OPTIONS" "NS_ASSUME_NONNULL_BEGIN" "NS_ASSUME_NONNULL_END"
   "CF_ASSUME_NONNULL_BEGIN" "CF_ASSUME_NONNULL_END" "NS_DESIGNATED_INITIALIZER"
   "NS_UNAVAILABLE" "NS_REQUIRES_SUPER" "NS_REFINED_FOR_SWIFT"))
((method_declaration (identifier) @function.macro)
 (#match? @function.macro "^[A-Z][A-Z0-9_]+$"))
((identifier) @variable.parameter
 (#eq? @variable.parameter "__VA_ARGS__"))

; Scoped operator and punctuation roles.
(binary_expression ["<" ">"] @operator)
(conditional_expression ":" @operator)
"..." @punctuation
(attribute_specifier ["__attribute__" "__attribute"] @function)
(ms_declspec_modifier "__declspec" @function)
(ms_declspec_modifier (identifier) @attribute)
(attribute name: (identifier) @attribute)

; Preserve the reserved constants/bindings even in PascalCase value slots.
((identifier) @constant.builtin
 (#any-of? @constant.builtin "nil" "Nil" "NULL" "YES" "NO" "stdin" "stdout" "stderr" "EOF"
   "__FILE__" "__LINE__" "__func__" "__PRETTY_FUNCTION__" "__COUNTER__"))
((identifier) @variable.builtin
 (#any-of? @variable.builtin "self" "super" "_cmd"))

; Foundation's typed enum and nullability macros are declaration syntax.
(foundation_enum_declaration macro: _ @function.macro)
(foundation_nullability_declaration) @function.macro
