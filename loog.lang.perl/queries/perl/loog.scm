; Loog supplement to the upstream tree-sitter-perl highlights.scm, loaded after it so
; equal ranges resolve to these patterns. The upstream query uses capture names
; (`constant.numeric`, `constant.character.escape`, `string.regexp`) that Loog reads as
; plain constants or strings, so numbers, escapes and regexps lose their class; it
; also leaves pod, `sort`, `say`/`print`/`die`-style calls and constants uncoloured.

[(number) (version)] @number
[(escape_sequence) (escaped_delimiter)] @string.escape

; Regexps; escapes inside them are regexp syntax, not string escapes.
[(quoted_regexp) (match_regexp) (substitution_regexp) (transliteration_expression)] @string.regex
(regexp_content [(escape_sequence) (escaped_delimiter)] @string.regex)
(substitution_regexp (replacement) @string)
(quoted_regexp "qr" @operator)
(match_regexp operator: _ @operator)
(substitution_regexp operator: _ @operator)
(transliteration_expression operator: _ @operator)
[(quoted_regexp_modifiers) (match_regexp_modifiers) (substitution_regexp_modifiers) (transliteration_modifiers)] @operator

; Quote-like operations are separate from their literal payload.
(quoted_word_list "qw" @operator)
(string_literal "q" @operator)
(interpolated_string_literal "qq" @operator)

; Pod is documentation.
(pod) @comment.documentation

; Modules named by `use` / `require`.
(use_statement module: (package) @module)
(package_statement name: (package) @module)
(require_expression (bareword) @module)

; Builtins that the upstream query does not reach: list operators called without
; parentheses are `ambiguous_function_call_expression`, `sort` has its own node.
((function) @function.builtin
 (#any-of? @function.builtin "print" "printf" "say" "die" "warn" "bless" "split" "join" "push"
   "pop" "shift" "unshift" "splice" "map" "grep" "sort" "reverse" "keys" "values" "each"
   "delete" "exists" "defined" "scalar" "ref" "open" "close" "binmode" "eof" "sprintf" "substr"
   "index" "rindex" "length" "lc" "uc" "lcfirst" "ucfirst" "abs" "int" "sqrt" "chomp" "chop"
   "chr" "ord" "hex" "oct" "rand" "srand" "sleep" "time" "localtime" "gmtime" "exit" "wantarray"
   "unlink" "mkdir" "opendir" "readdir" "closedir" "pos" "quotemeta" "pack" "unpack" "select"
   "system" "exec" "caller" "chdir" "rename" "sprintf" "local" "eval"))
(sort_expression "sort" @function.builtin)
(map_grep_expression ["map" "grep"] @function.builtin)

; Heredoc opening and closing delimiters belong to the literal.
(heredoc_end) @string
(data_section) @string

; Sigils identify variables, but dereference and subscript delimiters are
; syntax operators and punctuation. Preserve the variable's own range.
["{" "}" "[" "]"] @punctuation
"->" @operator
(scalar_deref_expression ["$" "*"] @operator)
(array_deref_expression ["@" "*"] @operator)
(hash_deref_expression ["%" "*"] @operator)
(scalar "$" @operator (varname (block)))
(array "@" @operator (varname (block)))
(array "@" @operator (block))
(scalar "$" @operator (block))
(hash "%" @variable (varname))
(hash "%" @operator (varname (block)))
[(container_variable) (slice_container_variable) (keyval_container_variable) (glob)] @variable
(slice_container_variable "@" @operator (varname (block)))
(refgen_expression "\\" @operator)
(binary_expression operator: ["." ".." "..."] @operator)
["or" "xor" "and" "eq" "ne" "cmp" "lt" "le" "ge" "gt" "isa"] @operator

; Autoquoted keys and bare member names are properties.
(autoquoted_bareword) @property
(hash_element_expression key: (bareword) @property)

; Bareword constants: STDIN, DEBUG, `PI =>`.
((filehandle) @constant
 (#match? @constant "^[A-Z][A-Z0-9_]*$"))
((bareword) @constant
 (#match? @constant "^[A-Z][A-Z0-9_]*$"))
((autoquoted_bareword) @constant
 (#match? @constant "^[A-Z][A-Z0-9_]*$"))

; Special interpreter variables and standard handles have dedicated roles.
([(scalar) (array) (hash) (container_variable) (slice_container_variable) (keyval_container_variable)] @variable.builtin
 (#match? @variable.builtin "^[$@%](?:_|[0-9]+|[!+.?@$])$"))
((filehandle) @variable.builtin
 (#any-of? @variable.builtin "STDIN" "STDOUT" "STDERR" "ARGV" "DATA"))
((glob "*" @variable.builtin (varname) @variable.builtin)
 (#any-of? @variable.builtin "*" "STDIN" "STDOUT" "STDERR" "ARGV" "DATA"))

; Signature parameters include the sigil; old-style lexical unpacking of @_
; is still a normal variable declaration.
(signature (mandatory_parameter (scalar) @variable.parameter))
(signature (optional_parameter . (scalar) @variable.parameter))
(signature (slurpy_parameter [(array) (hash)] @variable.parameter))
(signature (slurpy_parameter (hash "%" @variable.parameter)))

; Conventional invocants are visible in modern signatures and in the
; older first-statement unpack/shift of @_ used by Perl object methods.
((subroutine_declaration_statement
  name: (bareword) @function.method
  (signature . (mandatory_parameter (scalar (varname) @_invocant))))
 (#any-of? @_invocant "self" "class"))
((subroutine_declaration_statement
  name: (bareword) @function.method
  body: (block . (expression_statement
    (assignment_expression
      left: (variable_declaration) @_unpack
      right: (array) @_incoming))))
 (#match? @_unpack "^my\\s*\\(\\s*\\$(?:self|class)\\b")
 (#eq? @_incoming "@_"))
((subroutine_declaration_statement
  name: (bareword) @function.method
  body: (block . (expression_statement
    (assignment_expression
      left: (variable_declaration variable: (scalar (varname) @_invocant))
      right: (func1op_call_expression) @_shift))))
 (#any-of? @_invocant "self" "class")
 (#match? @_shift "^shift(?:\\s*\\(\\s*\\))?$"))

; Signature references are matched by name and sigil family.
; The first assignment's RHS precedes later lexical declarations.
((subroutine_declaration_statement
  (signature [(mandatory_parameter (scalar (varname) @_parameter)) (optional_parameter (scalar (varname) @_parameter))])
  body: (block . (expression_statement (assignment_expression right: [
    (scalar (varname) @_name) @variable.parameter
    (_ [
      (scalar (varname) @_name) @variable.parameter
      (_ [
        (scalar (varname) @_name) @variable.parameter
        (_ [
          (scalar (varname) @_name) @variable.parameter
          (_ [
            (scalar (varname) @_name) @variable.parameter
            (_ [
              (scalar (varname) @_name) @variable.parameter
            ])
          ])
        ])
      ])
    ])
  ] @_rhs))))
 (#eq? @_parameter @_name)
 (#not-match? @_rhs "\\b(?:my|our|state|local|sub|method)\\b"))

((subroutine_declaration_statement
  (signature [(mandatory_parameter (scalar (varname) @_parameter)) (optional_parameter (scalar (varname) @_parameter))])
  body: (block [
    (scalar (varname) @_name) @variable.parameter
    (_ [
      (scalar (varname) @_name) @variable.parameter
      (_ [
        (scalar (varname) @_name) @variable.parameter
        (_ [
          (scalar (varname) @_name) @variable.parameter
          (_ [
            (scalar (varname) @_name) @variable.parameter
            (_ [
              (scalar (varname) @_name) @variable.parameter
            ])
          ])
        ])
      ])
    ])
  ]) @_body)
 (#eq? @_parameter @_name)
 (#not-match? @_body "\\b(?:my|our|state|local|sub|method)\\b"))

; Signature references are matched by name and sigil family.
; The first assignment's RHS precedes later lexical declarations.
((subroutine_declaration_statement
  (signature (slurpy_parameter (hash (varname) @_parameter)))
  body: (block . (expression_statement (assignment_expression right: [
    (hash "%" @variable.parameter (varname) @_name) @variable.parameter
    (hash_element_expression hash: (container_variable (varname) @_name) @variable.parameter)
    (slice_expression hash: (slice_container_variable (varname) @_name) @variable.parameter)
    (_ [
      (hash "%" @variable.parameter (varname) @_name) @variable.parameter
      (hash_element_expression hash: (container_variable (varname) @_name) @variable.parameter)
      (slice_expression hash: (slice_container_variable (varname) @_name) @variable.parameter)
      (_ [
        (hash "%" @variable.parameter (varname) @_name) @variable.parameter
        (hash_element_expression hash: (container_variable (varname) @_name) @variable.parameter)
        (slice_expression hash: (slice_container_variable (varname) @_name) @variable.parameter)
        (_ [
          (hash "%" @variable.parameter (varname) @_name) @variable.parameter
          (hash_element_expression hash: (container_variable (varname) @_name) @variable.parameter)
          (slice_expression hash: (slice_container_variable (varname) @_name) @variable.parameter)
          (_ [
            (hash "%" @variable.parameter (varname) @_name) @variable.parameter
            (hash_element_expression hash: (container_variable (varname) @_name) @variable.parameter)
            (slice_expression hash: (slice_container_variable (varname) @_name) @variable.parameter)
            (_ [
              (hash "%" @variable.parameter (varname) @_name) @variable.parameter
              (hash_element_expression hash: (container_variable (varname) @_name) @variable.parameter)
              (slice_expression hash: (slice_container_variable (varname) @_name) @variable.parameter)
            ])
          ])
        ])
      ])
    ])
  ] @_rhs))))
 (#eq? @_parameter @_name)
 (#not-match? @_rhs "\\b(?:my|our|state|local|sub|method)\\b"))

((subroutine_declaration_statement
  (signature (slurpy_parameter (hash (varname) @_parameter)))
  body: (block [
    (hash "%" @variable.parameter (varname) @_name) @variable.parameter
    (hash_element_expression hash: (container_variable (varname) @_name) @variable.parameter)
    (slice_expression hash: (slice_container_variable (varname) @_name) @variable.parameter)
    (_ [
      (hash "%" @variable.parameter (varname) @_name) @variable.parameter
      (hash_element_expression hash: (container_variable (varname) @_name) @variable.parameter)
      (slice_expression hash: (slice_container_variable (varname) @_name) @variable.parameter)
      (_ [
        (hash "%" @variable.parameter (varname) @_name) @variable.parameter
        (hash_element_expression hash: (container_variable (varname) @_name) @variable.parameter)
        (slice_expression hash: (slice_container_variable (varname) @_name) @variable.parameter)
        (_ [
          (hash "%" @variable.parameter (varname) @_name) @variable.parameter
          (hash_element_expression hash: (container_variable (varname) @_name) @variable.parameter)
          (slice_expression hash: (slice_container_variable (varname) @_name) @variable.parameter)
          (_ [
            (hash "%" @variable.parameter (varname) @_name) @variable.parameter
            (hash_element_expression hash: (container_variable (varname) @_name) @variable.parameter)
            (slice_expression hash: (slice_container_variable (varname) @_name) @variable.parameter)
            (_ [
              (hash "%" @variable.parameter (varname) @_name) @variable.parameter
              (hash_element_expression hash: (container_variable (varname) @_name) @variable.parameter)
              (slice_expression hash: (slice_container_variable (varname) @_name) @variable.parameter)
            ])
          ])
        ])
      ])
    ])
  ]) @_body)
 (#eq? @_parameter @_name)
 (#not-match? @_body "\\b(?:my|our|state|local|sub|method)\\b"))

; Signature references are matched by name and sigil family.
; The first assignment's RHS precedes later lexical declarations.
((subroutine_declaration_statement
  (signature (slurpy_parameter (array (varname) @_parameter)))
  body: (block . (expression_statement (assignment_expression right: [
    (array (varname) @_name) @variable.parameter
    (array_element_expression array: (container_variable (varname) @_name) @variable.parameter)
    (slice_expression array: (slice_container_variable (varname) @_name) @variable.parameter)
    (_ [
      (array (varname) @_name) @variable.parameter
      (array_element_expression array: (container_variable (varname) @_name) @variable.parameter)
      (slice_expression array: (slice_container_variable (varname) @_name) @variable.parameter)
      (_ [
        (array (varname) @_name) @variable.parameter
        (array_element_expression array: (container_variable (varname) @_name) @variable.parameter)
        (slice_expression array: (slice_container_variable (varname) @_name) @variable.parameter)
        (_ [
          (array (varname) @_name) @variable.parameter
          (array_element_expression array: (container_variable (varname) @_name) @variable.parameter)
          (slice_expression array: (slice_container_variable (varname) @_name) @variable.parameter)
          (_ [
            (array (varname) @_name) @variable.parameter
            (array_element_expression array: (container_variable (varname) @_name) @variable.parameter)
            (slice_expression array: (slice_container_variable (varname) @_name) @variable.parameter)
            (_ [
              (array (varname) @_name) @variable.parameter
              (array_element_expression array: (container_variable (varname) @_name) @variable.parameter)
              (slice_expression array: (slice_container_variable (varname) @_name) @variable.parameter)
            ])
          ])
        ])
      ])
    ])
  ] @_rhs))))
 (#eq? @_parameter @_name)
 (#not-match? @_rhs "\\b(?:my|our|state|local|sub|method)\\b"))

((subroutine_declaration_statement
  (signature (slurpy_parameter (array (varname) @_parameter)))
  body: (block [
    (array (varname) @_name) @variable.parameter
    (array_element_expression array: (container_variable (varname) @_name) @variable.parameter)
    (slice_expression array: (slice_container_variable (varname) @_name) @variable.parameter)
    (_ [
      (array (varname) @_name) @variable.parameter
      (array_element_expression array: (container_variable (varname) @_name) @variable.parameter)
      (slice_expression array: (slice_container_variable (varname) @_name) @variable.parameter)
      (_ [
        (array (varname) @_name) @variable.parameter
        (array_element_expression array: (container_variable (varname) @_name) @variable.parameter)
        (slice_expression array: (slice_container_variable (varname) @_name) @variable.parameter)
        (_ [
          (array (varname) @_name) @variable.parameter
          (array_element_expression array: (container_variable (varname) @_name) @variable.parameter)
          (slice_expression array: (slice_container_variable (varname) @_name) @variable.parameter)
          (_ [
            (array (varname) @_name) @variable.parameter
            (array_element_expression array: (container_variable (varname) @_name) @variable.parameter)
            (slice_expression array: (slice_container_variable (varname) @_name) @variable.parameter)
            (_ [
              (array (varname) @_name) @variable.parameter
              (array_element_expression array: (container_variable (varname) @_name) @variable.parameter)
              (slice_expression array: (slice_container_variable (varname) @_name) @variable.parameter)
            ])
          ])
        ])
      ])
    ])
  ]) @_body)
 (#eq? @_parameter @_name)
 (#not-match? @_body "\\b(?:my|our|state|local|sub|method)\\b"))

; Perl's $a and $b are implicit sort comparator variables.
((sort_expression callback: (block [
    (scalar) @variable.builtin
    (container_variable) @variable.builtin
    (_ [
      (scalar) @variable.builtin
      (container_variable) @variable.builtin
      (_ [
        (scalar) @variable.builtin
        (container_variable) @variable.builtin
        (_ [
          (scalar) @variable.builtin
          (container_variable) @variable.builtin
          (_ [
            (scalar) @variable.builtin
            (container_variable) @variable.builtin
            (_ [
              (scalar) @variable.builtin
              (container_variable) @variable.builtin
            ])
          ])
        ])
      ])
    ])
  ]) @_sortbody)
 (#any-of? @variable.builtin "$a" "$b")
 (#not-match? @_sortbody "\\b(?:my|our|state|local|sub|method)\\b"))
