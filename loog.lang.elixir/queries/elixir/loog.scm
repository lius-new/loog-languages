; Loog supplement to the upstream highlights.scm, appended after it so these win ties.
; Upstream paints atoms, keywords and booleans as plain strings/constants; Loog
; wants atoms as constants, keyword-list keys as properties, `do:`/`else:` as
; keywords, booleans as builtin constants, typespec heads as types, and regex
; sigil escapes as regex.

; Atoms are constants, including quoted atoms.
(atom) @constant

; ...but an atom naming a module (`:erlang.foo()`) stays a module (restates upstream).
(call
  target: (dot
    left: (atom) @module))

; Keyword-list and call-option keys (`name: 1`) are properties; the block-like
; options are keywords.
(keyword) @property

((keyword) @keyword
  (#match? @keyword "^(do|else|after|rescue|catch):"))

[
  (boolean)
  (nil)
] @constant.builtin

; `@type name :: ...` and `@type name(arg) :: ...` define a type.
(unary_operator
  operator: "@"
  operand: (call
    target: (identifier) @_attribute
    (arguments
      (binary_operator
        left: [
          (identifier) @type
          (call
            target: (identifier) @type)
        ]
        operator: "::")))
  (#any-of? @_attribute "type" "typep" "opaque"))

; Escapes inside a ~r regex sigil belong to the regex.
(sigil
  (sigil_name) @_name
  (escape_sequence) @string.regex
  (#match? @_name "^[rR]$"))

; Parameters of function heads and anonymous function clauses, including nested
; patterns. Compile-time forms are skipped; bitstring modifiers and attribute
; references use their syntax-specific captures below.
((call target: (identifier) @_def
 (arguments . (call target: (identifier) (arguments [
      (identifier) @variable.parameter
      (_ [
        (identifier) @variable.parameter
        (_ [
          (identifier) @variable.parameter
          (_ [
            (identifier) @variable.parameter
            (_ [
              (identifier) @variable.parameter
              (_ [
                (identifier) @variable.parameter
                (_ [
                  (identifier) @variable.parameter
                  (_ (identifier) @variable.parameter)
                ])
              ])
            ])
          ])
        ])
      ])
    ]))))
 (#any-of? @_def "def" "defp" "defmacro" "defmacrop" "defguard" "defguardp") (#not-match? @variable.parameter "^__"))
((call target: (identifier) @_def
 (arguments . (binary_operator left: (call target: (identifier) (arguments [
      (identifier) @variable.parameter
      (_ [
        (identifier) @variable.parameter
        (_ [
          (identifier) @variable.parameter
          (_ [
            (identifier) @variable.parameter
            (_ [
              (identifier) @variable.parameter
              (_ [
                (identifier) @variable.parameter
                (_ [
                  (identifier) @variable.parameter
                  (_ (identifier) @variable.parameter)
                ])
              ])
            ])
          ])
        ])
      ])
    ])) operator: "when")))
 (#any-of? @_def "def" "defp" "defmacro" "defmacrop" "defguard" "defguardp") (#not-match? @variable.parameter "^__"))
((anonymous_function (stab_clause left: (arguments [
      (identifier) @variable.parameter
      (_ [
        (identifier) @variable.parameter
        (_ [
          (identifier) @variable.parameter
          (_ [
            (identifier) @variable.parameter
            (_ [
              (identifier) @variable.parameter
              (_ [
                (identifier) @variable.parameter
                (_ [
                  (identifier) @variable.parameter
                  (_ (identifier) @variable.parameter)
                ])
              ])
            ])
          ])
        ])
      ])
    ])))
 (#not-match? @variable.parameter "^__"))

; Dot separators, word operators, character-code literals and numbered captures.
(dot operator: "." @punctuation)
(binary_operator operator: ["and" "or" "in" "not in"] @operator)
(unary_operator operator: "not" @operator)
(char) @number
(unary_operator operator: "&" @variable.parameter operand: (integer) @variable.parameter)

; Keep the entire quoted atom in the same role, including its prefix and quotes.
(quoted_atom ":" @constant quoted_start: _ @constant quoted_end: _ @constant) @constant

; Sigils have a literal prefix even when "~" is also an operator token elsewhere.
(sigil "~" @string)
((sigil "~" @string.regex (sigil_name) @_regex_sigil)
 (#any-of? @_regex_sigil "r" "R"))

; These names resolve to the commonly imported Kernel functions and guards.
((call target: (identifier) @function.builtin)
 (#any-of? @function.builtin "abs" "binary_part" "bit_size" "byte_size" "ceil" "div" "elem" "floor" "hd" "inspect" "is_atom" "is_binary" "is_bitstring" "is_boolean" "is_float" "is_function" "is_integer" "is_list" "is_map" "is_map_key" "is_nil" "is_number" "is_pid" "is_port" "is_reference" "is_struct" "is_tuple" "length" "map_size" "max" "min" "node" "rem" "round" "self" "tl" "trunc" "tuple_size" "update_in"))

; A local definition can use one of those names. Its head remains a declaration.
((call target: (identifier) @_definition
 (arguments . [
   (call target: (identifier) @function)
   (binary_operator left: (call target: (identifier) @function) operator: "when")
 ]))
 (#any-of? @_definition "def" "defp" "defmacro" "defmacrop" "defguard" "defguardp"))

; Attribute references inside a default expression remain attributes.
(unary_operator operator: "@" @attribute
 operand: [(identifier) @attribute (call target: (identifier) @attribute)])

; Separate documentation labels from their documented text. The match predicate
; applies only to the attribute name (not the quoted content or @ operator).
((unary_operator operator: "@"
 operand: (call target: (identifier) @_doc
   (arguments [(string) (charlist)] @comment.documentation)))
 (#any-of? @_doc "doc" "moduledoc" "typedoc"))
((unary_operator operator: "@"
 operand: (call target: (identifier) @_doc
   (arguments (sigil quoted_start: _ @comment.documentation quoted_end: _ @comment.documentation) @comment.documentation)))
 (#any-of? @_doc "doc" "moduledoc" "typedoc"))

; The bare wildcard discards its value, including in a parameter pattern.
((identifier) @comment.unused (#eq? @comment.unused "_"))

; Modifier names are only special in bitstrings; names such as size and unit
; elsewhere can be ordinary binding identifiers.
((bitstring (binary_operator operator: "::" right: [
      (identifier) @type.builtin
      (call target: (identifier) @type.builtin)
      (binary_operator [
        (identifier) @type.builtin
        (call target: (identifier) @type.builtin)
        (binary_operator [
          (identifier) @type.builtin
          (call target: (identifier) @type.builtin)
          (binary_operator [
            (identifier) @type.builtin
            (call target: (identifier) @type.builtin)
            (binary_operator [
              (identifier) @type.builtin
              (call target: (identifier) @type.builtin)
              (binary_operator [
                (identifier) @type.builtin
                (call target: (identifier) @type.builtin)
                (binary_operator [
                  (identifier) @type.builtin
                  (call target: (identifier) @type.builtin)
                ])
              ])
            ])
          ])
        ])
      ])
    ]))
 (#any-of? @type.builtin "binary" "bitstring" "bits" "bytes" "integer" "float" "utf8" "utf16" "utf32" "signed" "unsigned" "big" "little" "native" "size" "unit"))

; The for: option of a protocol implementation is a syntactic clause.
((call target: (identifier) @_implementation
 (arguments (keywords (pair key: (keyword) @keyword))))
 (#eq? @_implementation "defimpl")
 (#match? @keyword "^for:"))

; Types in a typespec are distinct from runtime calls and variable references.
; Match descendants of the explicit @type/@spec expression, including type
; variables, unions, structured type members, and both local and remote types.
((unary_operator operator: "@" operand: (call target: (identifier) @_typespec
 (arguments (binary_operator operator: "::" right: [
      (identifier) @type
      (_ [
        (identifier) @type
        (_ [
          (identifier) @type
          (_ [
            (identifier) @type
            (_ [
              (identifier) @type
              (_ [
                (identifier) @type
                (_ [
                  (identifier) @type
                  (_ [
                    (identifier) @type
                    (_ [
                      (identifier) @type
                      (_ [
                        (identifier) @type
                        (_ [
                          (identifier) @type
                          (_ [
                            (identifier) @type
                            (_ (identifier) @type)
                          ])
                        ])
                      ])
                    ])
                  ])
                ])
              ])
            ])
          ])
        ])
      ])
    ]))))
 (#any-of? @_typespec "type" "typep" "opaque" "spec" "callback" "macrocallback") (#not-match? @type "^__"))
((unary_operator operator: "@" operand: (call target: (identifier) @_typespec
 (arguments (binary_operator left: (call (arguments [
      (identifier) @type
      (_ [
        (identifier) @type
        (_ [
          (identifier) @type
          (_ [
            (identifier) @type
            (_ [
              (identifier) @type
              (_ (identifier) @type)
            ])
          ])
        ])
      ])
    ])) operator: "::"))))
 (#any-of? @_typespec "type" "typep" "opaque" "spec" "callback" "macrocallback") (#not-match? @type "^__"))
((unary_operator operator: "@" operand: (call target: (identifier) @_typespec
 (arguments (binary_operator operator: "::" right: [
      (identifier) @type.builtin
      (_ [
        (identifier) @type.builtin
        (_ [
          (identifier) @type.builtin
          (_ [
            (identifier) @type.builtin
            (_ [
              (identifier) @type.builtin
              (_ [
                (identifier) @type.builtin
                (_ [
                  (identifier) @type.builtin
                  (_ [
                    (identifier) @type.builtin
                    (_ [
                      (identifier) @type.builtin
                      (_ [
                        (identifier) @type.builtin
                        (_ [
                          (identifier) @type.builtin
                          (_ [
                            (identifier) @type.builtin
                            (_ (identifier) @type.builtin)
                          ])
                        ])
                      ])
                    ])
                  ])
                ])
              ])
            ])
          ])
        ])
      ])
    ]))))
 (#any-of? @_typespec "type" "typep" "opaque" "spec" "callback" "macrocallback") (#any-of? @type.builtin "any" "arity" "atom" "binary" "bitstring" "boolean" "byte" "char" "charlist" "float" "function" "identifier" "integer" "iodata" "iolist" "keyword" "list" "map" "mfa" "module" "neg_integer" "nil" "no_return" "node" "non_neg_integer" "none" "number" "optional" "pid" "port" "pos_integer" "reference" "required" "struct" "term" "timeout" "tuple"))
((unary_operator operator: "@" operand: (call target: (identifier) @_typespec
 (arguments (binary_operator left: (call (arguments [
      (identifier) @type.builtin
      (_ [
        (identifier) @type.builtin
        (_ [
          (identifier) @type.builtin
          (_ [
            (identifier) @type.builtin
            (_ [
              (identifier) @type.builtin
              (_ (identifier) @type.builtin)
            ])
          ])
        ])
      ])
    ])) operator: "::"))))
 (#any-of? @_typespec "type" "typep" "opaque" "spec" "callback" "macrocallback") (#any-of? @type.builtin "any" "arity" "atom" "binary" "bitstring" "boolean" "byte" "char" "charlist" "float" "function" "identifier" "integer" "iodata" "iolist" "keyword" "list" "map" "mfa" "module" "neg_integer" "nil" "no_return" "node" "non_neg_integer" "none" "number" "optional" "pid" "port" "pos_integer" "reference" "required" "struct" "term" "timeout" "tuple"))
; A module-qualified type is defined by that module, even when its name
; coincides with a built-in type such as integer().
((unary_operator operator: "@" operand: (call target: (identifier) @_typespec
 (arguments (binary_operator operator: "::" right: [
      (call target: (dot right: (identifier) @type))
      (_ [
        (call target: (dot right: (identifier) @type))
        (_ [
          (call target: (dot right: (identifier) @type))
          (_ [
            (call target: (dot right: (identifier) @type))
            (_ [
              (call target: (dot right: (identifier) @type))
              (_ [
                (call target: (dot right: (identifier) @type))
                (_ [
                  (call target: (dot right: (identifier) @type))
                  (_ [
                    (call target: (dot right: (identifier) @type))
                    (_ [
                      (call target: (dot right: (identifier) @type))
                      (_ [
                        (call target: (dot right: (identifier) @type))
                        (_ (call target: (dot right: (identifier) @type)))
                      ])
                    ])
                  ])
                ])
              ])
            ])
          ])
        ])
      ])
    ]))))
 (#any-of? @_typespec "type" "typep" "opaque" "spec" "callback" "macrocallback"))
((unary_operator operator: "@" operand: (call target: (identifier) @_typespec
 (arguments (binary_operator left: (call (arguments [
      (call target: (dot right: (identifier) @type))
      (_ [
        (call target: (dot right: (identifier) @type))
        (_ [
          (call target: (dot right: (identifier) @type))
          (_ [
            (call target: (dot right: (identifier) @type))
            (_ (call target: (dot right: (identifier) @type)))
          ])
        ])
      ])
    ])) operator: "::"))))
 (#any-of? @_typespec "type" "typep" "opaque" "spec" "callback" "macrocallback"))
