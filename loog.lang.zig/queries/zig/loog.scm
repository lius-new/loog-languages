; Zig semantic supplement to the pinned Helix query.
(integer) @number
(float) @number
(escape_sequence) @string.escape
(character) @string
((comment) @comment.documentation
 (#match? @comment.documentation "^//[/!]([^/]|$)"))
(builtin_identifier) @function.builtin

; Container fields, anonymous initializer members and qualified access.
(container_field name: (identifier) @property)
(field_initializer . (identifier) @property)
((field_expression object: (_) member: (identifier) @property)
 (#not-match? @property "^[A-Z]"))
((initializer_list (assignment_expression left: (field_expression . member: (identifier) @property)))
 (#not-match? @property "^[A-Z]"))
(field_expression object: (_) "." @operator)
"=>" @operator
(payload "|" @punctuation)

; Container declarations and error names.
(error_set_declaration (identifier) @constant)
(error_type (identifier) @constant)
(enum_declaration (container_field name: (identifier) @constant))
(union_declaration (container_field !type name: (identifier) @property))
(block_label (identifier) @constant)
(break_label (identifier) @constant)

; Runtime immutable locals remain variables. Literal and container constant
; declarations have the constant role, including explicitly typed literals.
((variable_declaration "const" . (identifier) @variable)
 (#match? @variable "^[a-z_]"))
((variable_declaration "const" . (identifier) @constant "="
  [(integer) (float) (string) (multiline_string) (character)])
 (#match? @constant "^[a-z_]"))
((variable_declaration "const" . (identifier) @constant "="
  (struct_initializer (array_type) (initializer_list . (integer))))
 (#match? @constant "^[a-z_]"))
((source_file (variable_declaration "const" . (identifier) @constant "=" (_)))
 (#match? @constant "^[a-z_]"))
((struct_declaration (variable_declaration "const" . (identifier) @constant "=" (_)))
 (#match? @constant "^[a-z_]"))

; Imported namespaces are distinct from immutable values.
((variable_declaration "const" . (identifier) @module "="
  (builtin_function (builtin_identifier) @_import))
 (#any-of? @_import "@import" "@cImport"))
((variable_declaration "const" . (identifier) @module "="
  (field_expression object: (identifier) @_std member: (identifier) @_ns))
 (#eq? @_std "std")
 (#any-of? @_ns "mem" "meta" "math" "debug" "heap" "io" "testing" "fmt"
  "fs" "net" "os" "process" "time" "unicode" "ascii" "json" "crypto" "sort"))
((field_expression object: (identifier) @module)
 (#any-of? @module "std" "builtin"))
((field_expression object: (identifier) @_std member: (identifier) @module)
 (#eq? @_std "std")
 (#any-of? @module "mem" "meta" "math" "debug" "heap" "io" "testing" "fmt"
  "fs" "net" "os" "process" "time" "unicode" "ascii" "json" "crypto" "sort"))

; Object methods and namespace functions are different call shapes.
(call_expression function: (field_expression member: (identifier) @function.method))
((call_expression function: (field_expression object: (identifier) @_std member: (identifier) @function))
 (#eq? @_std "std"))
((call_expression function: (field_expression
  object: (field_expression object: (identifier) @_std member: (identifier) @_ns)
  member: (identifier) @function))
 (#eq? @_std "std")
 (#any-of? @_ns "mem" "meta" "math" "debug" "heap" "io" "testing" "fmt"
  "fs" "net" "os" "process" "time" "unicode" "ascii" "json" "crypto" "sort"))

; Standard generic container/type factories, rather than ordinary calls.
((field_expression object: (identifier) @_std member: (identifier) @type)
 (#eq? @_std "std")
 (#any-of? @type "ArrayList" "ArrayListUnmanaged" "AutoHashMap" "AutoHashMapUnmanaged"
  "StringHashMap" "StringHashMapUnmanaged" "HashMap" "HashMapUnmanaged"
  "ArrayHashMap" "AutoArrayHashMap" "StringArrayHashMap" "BoundedArray"
  "PriorityQueue" "PriorityDequeue" "MultiArrayList" "StaticBitSet" "DynamicBitSet"
  "SinglyLinkedList" "DoublyLinkedList" "TailQueue"))
((field_expression object: (field_expression object: (identifier) @_std member: (identifier) @_heap)
  member: (identifier) @type)
 (#eq? @_std "std")
 (#eq? @_heap "heap")
 (#any-of? @type "GeneralPurposeAllocator" "DebugAllocator" "FixedBufferAllocator" "ArenaAllocator"))
((field_expression object: (field_expression object: (identifier) @_std member: (identifier) @_ns)
  member: (identifier) @constant)
 (#eq? @_std "std")
 (#any-of? @_ns "heap" "testing")
 (#any-of? @constant "page_allocator" "c_allocator" "raw_c_allocator" "allocator"))
((field_expression object: (identifier) @_builtin member: (identifier) @constant)
 (#eq? @_builtin "builtin")
 (#any-of? @constant "is_test" "single_threaded" "link_libc" "link_libcpp" "mode" "target" "os" "cpu" "abi"))
((field_expression object: (field_expression object: (identifier) @_std member: (identifier) @_debug)
  member: (identifier) @function)
 (#eq? @_std "std")
 (#eq? @_debug "debug")
 (#any-of? @function "assert" "panic" "print"))
((variable_declaration "const" . (identifier) @function "="
  (field_expression object: (field_expression object: (identifier) @_std member: (identifier) @_debug)
    member: (identifier) @_function))
 (#eq? @_std "std")
 (#eq? @_debug "debug")
 (#any-of? @_function "assert" "panic" "print"))

; Zig's conventional receiver is a declared parameter in ordinary methods.
((field_expression object: (identifier) @variable.parameter)
 (#eq? @variable.parameter "self"))
((dereference_expression (identifier) @variable.parameter)
 (#eq? @variable.parameter "self"))

; Match direct parameter uses within the same function's immediate body.
((function_declaration
  (parameters (parameter name: (identifier) @_parameter))
  body: (block [
    (if_statement condition: (identifier) @variable.parameter)
    (if_statement condition: (binary_expression (identifier) @variable.parameter))
    (if_statement condition: (binary_expression (field_expression object: (identifier) @variable.parameter)))
    (if_statement condition: (call_expression (arguments (identifier) @variable.parameter)))
    (variable_declaration (try_expression (call_expression (arguments (identifier) @variable.parameter))))
    (variable_declaration (try_expression (call_expression (arguments (field_expression object: (identifier) @variable.parameter)))))
    (variable_declaration (builtin_function (arguments (identifier) @variable.parameter)))
    (variable_declaration (binary_expression (call_expression (arguments (identifier) @variable.parameter))))
    (variable_declaration (binary_expression (identifier) @variable.parameter))
    (expression_statement (call_expression (arguments (identifier) @variable.parameter)))
    (expression_statement (try_expression (call_expression (arguments (identifier) @variable.parameter))))
    (expression_statement (try_expression (call_expression function: (field_expression object: (identifier) @variable.parameter))))
    (expression_statement (return_expression (identifier) @variable.parameter))
    (expression_statement (return_expression (call_expression (arguments (identifier) @variable.parameter))))
    (expression_statement (return_expression (builtin_function (arguments (identifier) @variable.parameter))))
    (expression_statement (return_expression (if_expression condition: (call_expression (arguments (identifier) @variable.parameter)))))
    (expression_statement (return_expression (if_expression condition: (binary_expression (identifier) @variable.parameter))))
    (expression_statement (return_expression (if_expression (identifier) @variable.parameter)))
    (switch_expression (identifier) @variable.parameter)
  ]))
 (#eq? @_parameter @variable.parameter))

; Control-flow captures are local to their immediate payload branch.
((if_statement (payload (identifier) @_parameter)
  body: (block_expression (block [
    (if_statement condition: (binary_expression (identifier) @variable.parameter))
    (variable_declaration (field_expression object: (identifier) @variable.parameter))
    (expression_statement (call_expression (arguments (identifier) @variable.parameter)))
  ])))
 (#eq? @_parameter @variable.parameter))
((if_expression (payload (identifier) @_parameter)
  (field_expression object: (identifier) @variable.parameter))
 (#eq? @_parameter @variable.parameter))
((while_statement (payload (identifier) @_parameter)
  body: (call_expression (arguments (dereference_expression (identifier) @variable.parameter))))
 (#eq? @_parameter @variable.parameter))
((catch_expression (payload (identifier) @_parameter) (switch_expression (identifier) @variable.parameter))
 (#eq? @_parameter @variable.parameter))
((switch_case (payload (identifier) @_parameter)
  (call_expression (arguments (anonymous_struct_initializer
     (initializer_list (field_expression object: (identifier) @variable.parameter))))))
 (#eq? @_parameter @variable.parameter))
((for_statement (payload (identifier) @_parameter)
  body: (block_expression (block (variable_declaration (binary_expression (identifier) @variable.parameter)))))
 (#eq? @_parameter @variable.parameter))

; Local compile-time literals referenced by another immediate initializer.
((block
  (variable_declaration "const" . (identifier) @_constant "="
     [(integer) (float) (string) (multiline_string) (character)])
  (variable_declaration "=" (anonymous_struct_initializer (initializer_list (identifier) @constant))))
 (#eq? @_constant @constant))
((source_file
  (variable_declaration "const" . (identifier) @_constant "=" [(integer) (float) (binary_expression)])
  (function_declaration (parameters "(" . ")")
    body: (block (variable_declaration "=" (anonymous_struct_initializer (initializer_list (identifier) @constant))))))
 (#eq? @_constant @constant))
