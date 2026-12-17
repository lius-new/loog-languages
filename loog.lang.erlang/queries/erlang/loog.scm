; Loog supplement to the upstream highlights.scm, appended after it so these win ties.
; Upstream never colours floats, paints `-module` as an operator plus a keyword,
; treats type names such as `binary()` as function calls, leaves the `?` of a macro
; plain and paints true/false like any other atom.

(float) @number

; `-module(...)`, `-export(...)`, `-spec ...`: the dash and the attribute name are one attribute.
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

(wild_attribute
  name: (attr_name
    "-" @attribute
    name: (atom) @attribute))

(macro_call_expr
  "?" @constant)

((atom) @constant.builtin
  (#any-of? @constant.builtin "true" "false"))

; Type names. Declared types, and the common builtin types wherever they are called.
(type_name
  name: (atom) @type)

(field_type
  expr: (call
    expr: (atom) @type))

(type_sig
  args: (expr_args
    args: (call
      expr: (atom) @type)))

(type_sig
  ty: (call
    expr: (atom) @type))

(field_type
  expr: (call
    expr: (atom) @type.builtin
    (#eq? @type.builtin "float")))

(type_sig
  args: (expr_args
    args: (call
      expr: (atom) @type.builtin
      (#eq? @type.builtin "float"))))

((call
  expr: (atom) @type.builtin)
  (#any-of? @type.builtin
    "any" "atom" "binary" "bitstring" "boolean" "byte" "char" "iodata" "iolist" "map"
    "maybe_improper_list" "mfa" "module" "neg_integer" "no_return" "non_neg_integer"
    "none" "nonempty_binary" "nonempty_list" "number" "pid" "pos_integer" "port"
    "reference" "term" "timeout"))

; Bit-string type specifiers: <<A:8, B/binary, C/bitstring>>.
(bit_type_list
  types: (atom) @type.builtin
  (#any-of? @type.builtin
    "integer" "float" "binary" "bytes" "bitstring" "bits" "utf8" "utf16" "utf32"))

; Function and fun clause parameters: the variables of the argument patterns, down to six levels
; of tuples, lists, records and binaries (bindings in the body would need scope analysis).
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
