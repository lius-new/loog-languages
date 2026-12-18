; Extend and refine the upstream query with Erlang declaration and expression roles.

; Atoms are immutable symbolic values, not quoted string literals. A quoted
; atom and an unquoted atom have the same role. Restore more specific syntax
; roles below after setting the default atom and variable captures.
(atom) @constant
(var) @variable
(float) @number
(char) @string

((comment) @comment.documentation
 (#match? @comment.documentation "^%%+[ \\t]*@(doc|author|copyright|deprecated|since|see|spec|type|private|hidden|reference|version)"))

; Keep directive names together with the leading hyphen.
(module_attribute "-" @attribute "module" @attribute)
(behaviour_attribute "-" @attribute "behaviour" @attribute)
(behaviour_attribute "-" @attribute "behavior" @attribute)
(export_attribute "-" @attribute "export" @attribute)
(export_type_attribute "-" @attribute "export_type" @attribute)
(import_attribute "-" @attribute "import" @attribute)
(compile_options_attribute "-" @attribute "compile" @attribute)
(optional_callbacks_attribute "-" @attribute "optional_callbacks" @attribute)
(file_attribute "-" @attribute "file" @attribute)
(deprecated_attribute "-" @attribute "deprecated" @attribute)
(record_decl "-" @attribute "record" @attribute)
(type_alias "-" @attribute "type" @attribute)
(opaque "-" @attribute "opaque" @attribute)
(spec "-" @attribute "spec" @attribute)
(callback "-" @attribute "callback" @attribute)
(pp_include "-" @attribute "include" @attribute)
(pp_include_lib "-" @attribute "include_lib" @attribute)
(pp_define "-" @attribute "define" @attribute)
(pp_ifdef "-" @attribute "ifdef" @attribute)
(pp_ifndef "-" @attribute "ifndef" @attribute)
(pp_undef "-" @attribute "undef" @attribute)
(pp_else "-" @attribute "else" @attribute)
(pp_endif "-" @attribute "endif" @attribute)
(pp_elif "-" @attribute "elif" @attribute)
(wild_attribute name: (attr_name "-" @attribute name: (atom) @attribute))

; Module names, record names, static record and map fields.
(module_attribute name: (atom) @module)
(behaviour_attribute name: (atom) @module)
(import_attribute module: (atom) @module)
(remote_module module: (atom) @module)
(spec module: (module name: (atom) @module))
(record_decl name: (atom) @type)
(record_name name: (atom) @type)
(qualified_record_name name: (atom) @type)
(qualified_record_name module: (module name: (atom) @module))
(record_field_name name: (atom) @property)
(record_field name: (atom) @property)
(map_field key: (atom) @property)

; Function declarations, calls and arity-qualified references are distinguishable
; from ordinary atoms. Only known runtime BIFs receive the builtin role.
(fa fun: (atom) @function)
(function_clause name: (atom) @function)
(call expr: (atom) @function)
(remote fun: (atom) @function)
(internal_fun fun: (atom) @function)
(spec fun: (atom) @function)
(callback fun: (atom) @function)
((call expr: (atom) @function.builtin)
 (#any-of? @function.builtin
  "abs" "apply" "atom_to_binary" "atom_to_list" "binary_part" "binary_to_atom"
  "binary_to_existing_atom" "binary_to_float" "binary_to_integer" "binary_to_list"
  "bit_size" "byte_size" "ceil" "element" "erase" "error" "exit" "float" "floor"
  "float_to_binary" "float_to_list" "get" "hd" "integer_to_binary" "integer_to_list"
  "is_alive" "is_atom" "is_binary" "is_bitstring" "is_boolean" "is_float" "is_function"
  "is_integer" "is_list" "is_map" "is_map_key" "is_number" "is_pid" "is_port"
  "is_process_alive" "is_record" "is_reference" "is_tuple" "length" "link" "list_to_atom"
  "list_to_binary" "list_to_existing_atom" "list_to_float" "list_to_integer"
  "list_to_tuple" "make_ref" "map_get" "map_size" "max" "min" "monitor" "node"
  "nodes" "process_flag" "process_info" "put" "register" "round" "self" "setelement"
  "size" "spawn" "spawn_link" "spawn_monitor" "split_binary" "throw" "tl"
  "trunc" "tuple_size" "tuple_to_list" "unlink" "unregister" "whereis"))
; A qualified call has a call node inside its remote node. Restore the ordinary
; function role for qualified names; erlang itself supplies the core functions.
(remote fun: (call expr: (atom) @function))
((remote module: (remote_module module: (atom) @_erlang)
         fun: [(atom) @function.builtin (call expr: (atom) @function.builtin)])
 (#eq? @_erlang "erlang"))

; User-defined type declarations and arity references.
(type_name name: (atom) @type)
(type_name args: (var_args args: (var) @type))
(export_type_attribute types: (fa fun: (atom) @type))

; Nested type expressions are calls in this grammar. Restrict the type role to
; the syntax of specs, type declarations and typed record fields so runtime
; functions with type-like names (e.g. float/1) remain calls.
(type_alias ty: [(call expr: (atom) @type)
                 (_ (call expr: (atom) @type))
                 (_ (_ (call expr: (atom) @type)))
                 (_ (_ (_ (call expr: (atom) @type))))
                 (_ (_ (_ (_ (call expr: (atom) @type)))))])
(opaque ty: [(call expr: (atom) @type)
             (_ (call expr: (atom) @type))
             (_ (_ (call expr: (atom) @type)))
             (_ (_ (_ (call expr: (atom) @type))))
             (_ (_ (_ (_ (call expr: (atom) @type)))))])
(type_sig [(call expr: (atom) @type)
           (_ (call expr: (atom) @type))
           (_ (_ (call expr: (atom) @type)))
           (_ (_ (_ (call expr: (atom) @type))))
           (_ (_ (_ (_ (call expr: (atom) @type)))))])
(field_type [(call expr: (atom) @type)
             (_ (call expr: (atom) @type))
             (_ (_ (call expr: (atom) @type)))
             (_ (_ (_ (call expr: (atom) @type))))
             (_ (_ (_ (_ (call expr: (atom) @type)))))])

; Builtin types are the keywords of those same type contexts.
([
 (type_alias ty: [(call expr: (atom) @type.builtin)
                  (_ (call expr: (atom) @type.builtin))
                  (_ (_ (call expr: (atom) @type.builtin)))
                  (_ (_ (_ (call expr: (atom) @type.builtin))))
                  (_ (_ (_ (_ (call expr: (atom) @type.builtin)))))])
 (opaque ty: [(call expr: (atom) @type.builtin)
              (_ (call expr: (atom) @type.builtin))
              (_ (_ (call expr: (atom) @type.builtin)))
              (_ (_ (_ (call expr: (atom) @type.builtin))))
              (_ (_ (_ (_ (call expr: (atom) @type.builtin)))))])
 (type_sig [(call expr: (atom) @type.builtin)
            (_ (call expr: (atom) @type.builtin))
            (_ (_ (call expr: (atom) @type.builtin)))
            (_ (_ (_ (call expr: (atom) @type.builtin))))
            (_ (_ (_ (_ (call expr: (atom) @type.builtin)))))])
 (field_type [(call expr: (atom) @type.builtin)
              (_ (call expr: (atom) @type.builtin))
              (_ (_ (call expr: (atom) @type.builtin)))
              (_ (_ (_ (call expr: (atom) @type.builtin))))
              (_ (_ (_ (_ (call expr: (atom) @type.builtin)))))])]
 (#any-of? @type.builtin
  "any" "arity" "atom" "binary" "bitstring" "boolean" "byte" "char" "dynamic" "float"
  "function" "identifier" "integer" "iodata" "iolist" "list" "map" "maybe_improper_list"
  "mfa" "module" "neg_integer" "nil" "no_return" "node" "non_neg_integer" "nonempty_binary"
  "nonempty_bitstring" "nonempty_list" "nonempty_maybe_improper_list" "nonempty_string"
  "none" "number" "pid" "port" "pos_integer" "reference" "string" "term" "timeout" "tuple"))
(type_alias [(var) @type (_ (var) @type) (_ (_ (var) @type)) (_ (_ (_ (var) @type)))])
(opaque [(var) @type (_ (var) @type) (_ (_ (var) @type)) (_ (_ (_ (var) @type)))])
(bit_type_list types: (atom) @type.builtin
 (#any-of? @type.builtin "integer" "float" "binary" "bytes" "bitstring" "bits" "utf8" "utf16" "utf32"))

; A macro with arguments is function-like; an object macro is a constant.
(macro_call_expr "?" @constant name: (_) @constant)
(macro_call_expr "?" @function.macro name: (_) @function.macro args: (macro_call_args))
(pp_define lhs: (macro_lhs name: (_) @constant))
(pp_define lhs: (macro_lhs name: (_) @function.macro args: (var_args)))
(pp_define lhs: (macro_lhs args: (var_args args: (var) @variable.parameter)))
(pp_ifdef name: (_) @constant)
(pp_ifndef name: (_) @constant)
((macro_call_expr "?" @constant.builtin name: (_) @constant.builtin @_name)
 (#any-of? @_name "MODULE" "MODULE_STRING" "FILE" "LINE" "FUNCTION_NAME" "FUNCTION_ARITY" "MACHINE" "OTP_RELEASE"))
((atom) @constant.builtin (#any-of? @constant.builtin "true" "false"))

; Map/record sigils begin data structures; member dots access fields.
"#" @punctuation
(record_field_name "." @operator)
["andalso" "orelse"] @operator

; Function and fun clause parameters: variables in argument patterns.
(function_clause args: (expr_args args: (var) @variable.parameter))
(function_clause args: (expr_args args: (_ (var) @variable.parameter)))
(function_clause args: (expr_args args: (_ (_ (var) @variable.parameter))))
(function_clause args: (expr_args args: (_ (_ (_ (var) @variable.parameter)))))
(function_clause args: (expr_args args: (_ (_ (_ (_ (var) @variable.parameter))))))
(function_clause args: (expr_args args: (_ (_ (_ (_ (_ (var) @variable.parameter)))))))
(fun_clause args: (expr_args args: (var) @variable.parameter))
(fun_clause args: (expr_args args: (_ (var) @variable.parameter)))
(fun_clause args: (expr_args args: (_ (_ (var) @variable.parameter))))
(fun_clause args: (expr_args args: (_ (_ (_ (var) @variable.parameter)))))
(fun_clause args: (expr_args args: (_ (_ (_ (_ (var) @variable.parameter))))))
(fun_clause args: (expr_args args: (_ (_ (_ (_ (_ (var) @variable.parameter)))))))

; Guard operands use the same formal bindings and cannot introduce a new
; nested function scope. Immediate body expression roles use the same rule.
((function_clause
  args: (expr_args args: [(var) @_parameter
                         (_ (var) @_parameter)
                         (_ (_ (var) @_parameter))
                         (_ (_ (_ (var) @_parameter)))
                         (_ (_ (_ (_ (var) @_parameter))))])
  guard: (guard clauses: (guard_clause
    exprs: [(var) @variable.parameter
            (call args: (expr_args args: (var) @variable.parameter))
            (binary_op_expr (var) @variable.parameter)
            (binary_op_expr (call args: (expr_args args: (var) @variable.parameter)))])))
 (#eq? @_parameter @variable.parameter))

((function_clause
  args: (expr_args args: [(var) @_parameter
                         (_ (var) @_parameter)
                         (_ (_ (var) @_parameter))
                         (_ (_ (_ (var) @_parameter)))
                         (_ (_ (_ (_ (var) @_parameter))))])
  body: (clause_body
   exprs: [(var) @variable.parameter
           (call args: (expr_args args: (var) @variable.parameter))
           (call args: (expr_args args: (tuple expr: (var) @variable.parameter)))
           (remote fun: (call args: (expr_args args: (var) @variable.parameter)))
           (remote fun: (call args: (expr_args args: (tuple expr: (var) @variable.parameter))))
           (remote fun: (call args: (expr_args args: (tuple expr: (record_expr fields: (record_field expr: (field_expr expr: (var) @variable.parameter)))))))
           (tuple expr: (var) @variable.parameter)
           (tuple expr: (tuple expr: (var) @variable.parameter))
           (tuple expr: (record_expr fields: (record_field expr: (field_expr expr: (var) @variable.parameter))))
           (tuple expr: (record_update_expr expr: (var) @variable.parameter))
           (binary_op_expr (var) @variable.parameter)
           (record_field_expr expr: (var) @variable.parameter)
           (case_expr expr: (var) @variable.parameter)
           (match_expr rhs: (case_expr expr: (var) @variable.parameter))
           (match_expr rhs: (remote fun: (call args: (expr_args args: (var) @variable.parameter))))
           (match_expr rhs: (remote fun: (call args: (expr_args args: (record_field_expr expr: (var) @variable.parameter)))))]))
 (#eq? @_parameter @variable.parameter))

((fun_clause
  args: (expr_args args: [(var) @_parameter
                         (_ (var) @_parameter)
                         (_ (_ (var) @_parameter))
                         (_ (_ (_ (var) @_parameter)))
                         (_ (_ (_ (_ (var) @_parameter))))])
  body: (clause_body
   exprs: [(var) @variable.parameter
           (call args: (expr_args args: (var) @variable.parameter))
           (remote fun: (call args: (expr_args args: (var) @variable.parameter)))
           (tuple expr: (var) @variable.parameter)
           (tuple expr: (map_expr fields: (map_field value: (var) @variable.parameter)))
           (binary_op_expr (var) @variable.parameter)
           (match_expr rhs: (binary_op_expr (var) @variable.parameter))
           (match_expr rhs: (map_expr fields: (map_field value: (var) @variable.parameter)))
           (map_expr_update expr: (var) @variable.parameter)
           (map_expr_update fields: (map_field value: (var) @variable.parameter))]))
 (#eq? @_parameter @variable.parameter))

; Macro parameters are substituted as tokens within their replacement body.
((pp_define
   lhs: (macro_lhs args: (var_args args: (var) @_parameter))
   replacement: [(var) @variable.parameter
                  (_ (var) @variable.parameter)
                  (_ (_ (var) @variable.parameter))
                  (_ (_ (_ (var) @variable.parameter)))
                  (_ (_ (_ (_ (var) @variable.parameter))))
                  (_ (_ (_ (_ (_ (var) @variable.parameter)))))])
 (#eq? @_parameter @variable.parameter))
