; Loog semantic supplement to the pinned Julia highlight query.
(integer_literal) @number
(float_literal) @number
((juxtaposition_expression (integer_literal) (identifier) @constant.builtin)
 (#eq? @constant.builtin "im"))
((juxtaposition_expression (float_literal) (identifier) @constant.builtin)
 (#eq? @constant.builtin "im"))
((identifier) @constant.builtin
 (#match? @constant.builtin "^(Inf|NaN)(16|32|64)?$"))
(character_literal) @string
(escape_sequence) @string.escape

; Struct fields and member access.
(struct_definition (block (identifier) @property))
(struct_definition
  (block (typed_expression . (identifier) @property)))
(field_expression (_) (identifier) @property)
((call_expression
   (field_expression (identifier) @function .))
 (#match? @function "^[^A-Z]"))
((broadcast_call_expression
   (field_expression (identifier) @function .))
 (#match? @function "^[^A-Z]"))
(assignment
  . (call_expression . (field_expression (identifier) @function .)))

; Modules, imports, and keywords that the upstream query omits.
(using_statement "using" @keyword.control.import)
(using_statement (identifier) @module)
(using_statement (import_path (identifier) @module))
(abstract_definition ["abstract" "type" "end"] @keyword)
(primitive_definition ["primitive" "type" "end"] @keyword)
((field_expression value: (identifier) @module)
 (#any-of? @module "Base" "Core" "Main" "Dates" "Statistics" "Printf" "LinearAlgebra"
   "Random" "SparseArrays" "Logging" "Test" "Unicode" "Markdown" "Distributed"
   "Sockets" "Serialization" "Downloads" "Libdl" "Pkg" "DelimitedFiles" "SHA"))
((selected_import . (identifier) @_module (identifier) @function)
 (#eq? @_module "LinearAlgebra")
 (#any-of? @function "norm" "dot" "cross" "det" "tr" "rank" "eigvals" "eigvecs"
   "svd" "qr" "lu" "cholesky" "factorize" "mul!" "ldiv!" "rdiv!" "normalize"))
((selected_import . (identifier) @_module (identifier) @function)
 (#eq? @_module "Base")
 (#any-of? @function "show" "display" "getindex" "setindex!" "iterate" "length" "size"
   "eltype" "hash" "isequal" "isless" "convert" "promote_rule" "copy" "read" "write"))

; Type parameter convention, constants and built-in file binding.
((identifier) @type (#match? @type "^[A-Z]$"))
(const_statement (assignment . (identifier) @constant))
((identifier) @variable.builtin (#eq? @variable.builtin "PROGRAM_FILE"))
((selected_import . (identifier) @_module (identifier) @constant)
 (#eq? @_module "LinearAlgebra")
 (#eq? @constant "I"))

; Base functions in call position. A project-defined binding with a matching name
; needs semantic resolution; the syntactic query uses the usual Base convention.
([
  (call_expression . (identifier) @function.builtin)
  (broadcast_call_expression . (identifier) @function.builtin)
 ]
 (#any-of? @function.builtin
  "zero" "one" "ismissing" "isnothing" "isnan" "isfinite" "isinf" "iseven" "isodd"
  "lowercase" "uppercase" "strip" "lstrip" "rstrip" "chomp" "replace" "split" "rsplit"
  "startswith" "endswith" "occursin" "match" "join" "string" "repr" "parse" "tryparse"
  "push!" "pushfirst!" "pop!" "popfirst!" "append!" "prepend!" "insert!" "delete!" "empty!"
  "get" "get!" "haskey" "getindex" "setindex!" "keys" "values" "pairs" "merge" "merge!"
  "map" "map!" "mapreduce" "broadcast" "broadcast!" "filter" "filter!" "reduce" "foldl" "foldr"
  "sort" "sort!" "sortperm" "unique" "unique!" "collect" "enumerate" "zip" "eachindex"
  "eachrow" "eachcol" "axes" "size" "length" "isempty" "ndims" "eltype" "first" "last"
  "firstindex" "lastindex" "reverse" "reverse!" "copy" "copy!" "deepcopy" "similar" "fill" "fill!"
  "zeros" "ones" "range" "sum" "prod" "minimum" "maximum" "extrema" "count" "any" "all" "findall"
  "findfirst" "findlast" "argmin" "argmax" "abs" "min" "max" "clamp" "round" "floor" "ceil"
  "open" "close" "read" "readline" "readlines" "write" "eachline" "println" "print" "display"
  "abspath" "dirname" "basename" "joinpath" "isfile" "isdir" "pwd" "cd"
  "error" "catch_backtrace" "stacktrace" "time" "time_ns" "esc" "new" "convert" "promote"
  "reshape" "transpose" "identity" "typeof" "sizeof" "throw" "ifelse" "getfield" "setfield!"))
((call_expression . (parametrized_type_expression . (identifier) @function.builtin))
 (#eq? @function.builtin "new"))

; Named arguments and named tuple keys. Signature-specific captures below restore
; definition parameters even when Julia writes them in assignment form.
(argument_list (assignment . (identifier) @property))
(tuple_expression (assignment . (identifier) @property))
(macro_argument_list (assignment . (identifier) @property))

; Operators, symbols, and literal interpolation.
["::" "->"] @operator
(broadcast_call_expression "." @operator)
(ternary_expression ["?" ":"] @operator)
(selected_import ":" @operator)
((operator) @operator (#any-of? @operator "in" "isa"))
((for_binding (operator) @keyword) (#eq? @keyword "in"))
(quote_expression ":" @constant [(identifier) (operator)] @constant)
(field_expression (quote_expression ":" @operator (operator) @operator))
(string_interpolation "$" @punctuation)
(interpolation_expression "$" @punctuation)

; Regex literal contents and suffix flags are regex, while the prefix invokes
; the corresponding Julia string macro.
((prefixed_string_literal prefix: (identifier) @_prefix) @string.regex
 (#eq? @_prefix "r"))
((prefixed_string_literal prefix: (identifier) @function.macro)
 (#eq? @function.macro "r"))
((prefixed_string_literal prefix: (identifier) @_prefix suffix: (identifier) @string.regex)
 (#eq? @_prefix "r"))

; Genuine parameter declarations in the various signature forms.

(signature
  (call_expression
    (argument_list
      [
        (identifier) @variable.parameter
        (assignment . (identifier) @variable.parameter)
        (typed_expression . (identifier) @variable.parameter)
        (splat_expression (identifier) @variable.parameter)
        (tuple_expression (identifier) @variable.parameter)
      ])))

(signature
  (where_expression
    (call_expression
      (argument_list
        [
          (identifier) @variable.parameter
          (assignment . (identifier) @variable.parameter)
          (typed_expression . (identifier) @variable.parameter)
          (splat_expression (identifier) @variable.parameter)
          (tuple_expression (identifier) @variable.parameter)
        ]))))

(signature
  (typed_expression
    (call_expression
      (argument_list
        [
          (identifier) @variable.parameter
          (assignment . (identifier) @variable.parameter)
          (typed_expression . (identifier) @variable.parameter)
          (splat_expression (identifier) @variable.parameter)
          (tuple_expression (identifier) @variable.parameter)
        ]))))

(signature
  (where_expression
    (typed_expression
      (call_expression
        (argument_list
          [
            (identifier) @variable.parameter
            (assignment . (identifier) @variable.parameter)
            (typed_expression . (identifier) @variable.parameter)
            (splat_expression (identifier) @variable.parameter)
            (tuple_expression (identifier) @variable.parameter)
          ])))))

(signature
  (typed_expression
    (where_expression
      (call_expression
        (argument_list
          [
            (identifier) @variable.parameter
            (assignment . (identifier) @variable.parameter)
            (typed_expression . (identifier) @variable.parameter)
            (splat_expression (identifier) @variable.parameter)
            (tuple_expression (identifier) @variable.parameter)
          ])))))

(assignment .
  (call_expression
    (argument_list
      [
        (identifier) @variable.parameter
        (assignment . (identifier) @variable.parameter)
        (typed_expression . (identifier) @variable.parameter)
        (splat_expression (identifier) @variable.parameter)
        (tuple_expression (identifier) @variable.parameter)
      ])))

(assignment .
  (where_expression
    (call_expression
      (argument_list
        [
          (identifier) @variable.parameter
          (assignment . (identifier) @variable.parameter)
          (typed_expression . (identifier) @variable.parameter)
          (splat_expression (identifier) @variable.parameter)
          (tuple_expression (identifier) @variable.parameter)
        ]))))

(assignment .
  (typed_expression
    (call_expression
      (argument_list
        [
          (identifier) @variable.parameter
          (assignment . (identifier) @variable.parameter)
          (typed_expression . (identifier) @variable.parameter)
          (splat_expression (identifier) @variable.parameter)
          (tuple_expression (identifier) @variable.parameter)
        ]))))

(assignment .
  (where_expression
    (typed_expression
      (call_expression
        (argument_list
          [
            (identifier) @variable.parameter
            (assignment . (identifier) @variable.parameter)
            (typed_expression . (identifier) @variable.parameter)
            (splat_expression (identifier) @variable.parameter)
            (tuple_expression (identifier) @variable.parameter)
          ])))))

(assignment .
  (typed_expression
    (where_expression
      (call_expression
        (argument_list
          [
            (identifier) @variable.parameter
            (assignment . (identifier) @variable.parameter)
            (typed_expression . (identifier) @variable.parameter)
            (splat_expression (identifier) @variable.parameter)
            (tuple_expression (identifier) @variable.parameter)
          ])))))

(do_clause (identifier) @variable.parameter)
(arrow_function_expression
  . [(argument_list
       [
         (identifier) @variable.parameter
         (assignment . (identifier) @variable.parameter)
         (typed_expression . (identifier) @variable.parameter)
         (splat_expression (identifier) @variable.parameter)
       ])
     (tuple_expression
       [
         (identifier) @variable.parameter
         (typed_expression . (identifier) @variable.parameter)
       ])])

; Distinguish declaration names from calls. Uppercase names are Julia type
; constructors by convention, while lowercase names are ordinary functions.

((signature
  (call_expression . (identifier) @function))
 (#match? @function "^[^A-Z]"))

((signature
  (call_expression . (identifier) @constructor))
 (#match? @constructor "^[A-Z]"))

((signature
  (call_expression . (parametrized_type_expression . (identifier) @constructor)))
 (#match? @constructor "^[A-Z]"))

((signature
  (where_expression
    (call_expression . (identifier) @function)))
 (#match? @function "^[^A-Z]"))

((signature
  (where_expression
    (call_expression . (identifier) @constructor)))
 (#match? @constructor "^[A-Z]"))

((signature
  (where_expression
    (call_expression . (parametrized_type_expression . (identifier) @constructor))))
 (#match? @constructor "^[A-Z]"))

((signature
  (typed_expression
    (call_expression . (identifier) @function)))
 (#match? @function "^[^A-Z]"))

((signature
  (typed_expression
    (call_expression . (identifier) @constructor)))
 (#match? @constructor "^[A-Z]"))

((signature
  (typed_expression
    (call_expression . (parametrized_type_expression . (identifier) @constructor))))
 (#match? @constructor "^[A-Z]"))

((signature
  (where_expression
    (typed_expression
      (call_expression . (identifier) @function))))
 (#match? @function "^[^A-Z]"))

((signature
  (where_expression
    (typed_expression
      (call_expression . (identifier) @constructor))))
 (#match? @constructor "^[A-Z]"))

((signature
  (where_expression
    (typed_expression
      (call_expression . (parametrized_type_expression . (identifier) @constructor)))))
 (#match? @constructor "^[A-Z]"))

((signature
  (typed_expression
    (where_expression
      (call_expression . (identifier) @function))))
 (#match? @function "^[^A-Z]"))

((signature
  (typed_expression
    (where_expression
      (call_expression . (identifier) @constructor))))
 (#match? @constructor "^[A-Z]"))

((signature
  (typed_expression
    (where_expression
      (call_expression . (parametrized_type_expression . (identifier) @constructor)))))
 (#match? @constructor "^[A-Z]"))

((assignment .
  (call_expression . (identifier) @function))
 (#match? @function "^[^A-Z]"))

((assignment .
  (call_expression . (identifier) @constructor))
 (#match? @constructor "^[A-Z]"))

((assignment .
  (call_expression . (parametrized_type_expression . (identifier) @constructor)))
 (#match? @constructor "^[A-Z]"))

((assignment .
  (where_expression
    (call_expression . (identifier) @function)))
 (#match? @function "^[^A-Z]"))

((assignment .
  (where_expression
    (call_expression . (identifier) @constructor)))
 (#match? @constructor "^[A-Z]"))

((assignment .
  (where_expression
    (call_expression . (parametrized_type_expression . (identifier) @constructor))))
 (#match? @constructor "^[A-Z]"))

((assignment .
  (typed_expression
    (call_expression . (identifier) @function)))
 (#match? @function "^[^A-Z]"))

((assignment .
  (typed_expression
    (call_expression . (identifier) @constructor)))
 (#match? @constructor "^[A-Z]"))

((assignment .
  (typed_expression
    (call_expression . (parametrized_type_expression . (identifier) @constructor))))
 (#match? @constructor "^[A-Z]"))

((assignment .
  (where_expression
    (typed_expression
      (call_expression . (identifier) @function))))
 (#match? @function "^[^A-Z]"))

((assignment .
  (where_expression
    (typed_expression
      (call_expression . (identifier) @constructor))))
 (#match? @constructor "^[A-Z]"))

((assignment .
  (where_expression
    (typed_expression
      (call_expression . (parametrized_type_expression . (identifier) @constructor)))))
 (#match? @constructor "^[A-Z]"))

((assignment .
  (typed_expression
    (where_expression
      (call_expression . (identifier) @function))))
 (#match? @function "^[^A-Z]"))

((assignment .
  (typed_expression
    (where_expression
      (call_expression . (identifier) @constructor))))
 (#match? @constructor "^[A-Z]"))

((assignment .
  (typed_expression
    (where_expression
      (call_expression . (parametrized_type_expression . (identifier) @constructor)))))
 (#match? @constructor "^[A-Z]"))

(macro_definition (signature (call_expression . (identifier) @function.macro)))

; Annotate an exported function when a direct definition in the same module
; establishes its role. Exports with unresolved external bindings are left alone.

((module_definition
   (block
     (export_statement (identifier) @function)
     [
       (function_definition
         (signature
           [
             (call_expression . (identifier) @_declared_function)
             (where_expression (call_expression . (identifier) @_declared_function))
             (typed_expression (call_expression . (identifier) @_declared_function))
             (where_expression (typed_expression (call_expression . (identifier) @_declared_function)))
             (typed_expression (where_expression (call_expression . (identifier) @_declared_function)))
           ]))
       (assignment
         . [
             (call_expression . (identifier) @_declared_function)
             (where_expression (call_expression . (identifier) @_declared_function))
             (typed_expression (call_expression . (identifier) @_declared_function))
             (where_expression (typed_expression (call_expression . (identifier) @_declared_function)))
             (typed_expression (where_expression (call_expression . (identifier) @_declared_function)))
           ])
     ]))
 (#eq? @function @_declared_function)
 (#match? @function "^[^A-Z]"))

((module_definition
   (block
     [
       (function_definition
         (signature
           [
             (call_expression . (identifier) @_declared_function)
             (where_expression (call_expression . (identifier) @_declared_function))
             (typed_expression (call_expression . (identifier) @_declared_function))
             (where_expression (typed_expression (call_expression . (identifier) @_declared_function)))
             (typed_expression (where_expression (call_expression . (identifier) @_declared_function)))
           ]))
       (assignment
         . [
             (call_expression . (identifier) @_declared_function)
             (where_expression (call_expression . (identifier) @_declared_function))
             (typed_expression (call_expression . (identifier) @_declared_function))
             (where_expression (typed_expression (call_expression . (identifier) @_declared_function)))
             (typed_expression (where_expression (call_expression . (identifier) @_declared_function)))
           ])
     ]
     (export_statement (identifier) @function)))
 (#eq? @function @_declared_function)
 (#match? @function "^[^A-Z]"))
