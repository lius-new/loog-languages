; Loog supplement to the upstream highlights.scm, appended after it so these win ties.
; Upstream paints atoms, keywords and booleans as plain strings/constants; Loog
; wants atoms as constants, keyword-list keys as properties, `do:`/`else:` as
; keywords, booleans as builtin constants, typespec heads as types, and regex
; sigil escapes as regex.

; Atoms are constants, not strings (quoted atoms stay strings).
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

; Parameters of `def`/`defp`/`defmacro` heads and `fn` clauses: the variables in the argument
; patterns, down to seven levels of tuples, lists, maps, structs and `=` / `|` / `\\` operators.
; The grammar has no node for "pattern", so the nesting is a plain wildcard and the
; names that only occur as bitstring modifiers or `__MODULE__`-style forms are skipped;
; uses of the names in the body would need scope analysis and are not marked.
(call
  target: (identifier) @_def
  (arguments . (call target: (identifier) (arguments (identifier) @variable.parameter)))
  (#any-of? @_def "def" "defp" "defmacro" "defmacrop" "defguard" "defguardp")
  (#not-match? @variable.parameter "^__") (#not-any-of? @variable.parameter "binary" "bitstring" "bits" "bytes" "integer" "float" "utf8" "utf16" "utf32" "size" "unit" "signed" "unsigned" "big" "little" "native"))
(call
  target: (identifier) @_def
  (arguments . (binary_operator left: (call target: (identifier) (arguments (identifier) @variable.parameter)) operator: "when"))
  (#any-of? @_def "def" "defp" "defmacro" "defmacrop" "defguard" "defguardp")
  (#not-match? @variable.parameter "^__") (#not-any-of? @variable.parameter "binary" "bitstring" "bits" "bytes" "integer" "float" "utf8" "utf16" "utf32" "size" "unit" "signed" "unsigned" "big" "little" "native"))
(anonymous_function (stab_clause left: (arguments (identifier) @variable.parameter)
  (#not-match? @variable.parameter "^__") (#not-any-of? @variable.parameter "binary" "bitstring" "bits" "bytes" "integer" "float" "utf8" "utf16" "utf32" "size" "unit" "signed" "unsigned" "big" "little" "native")))
(call
  target: (identifier) @_def
  (arguments . (call target: (identifier) (arguments (_ (identifier) @variable.parameter))))
  (#any-of? @_def "def" "defp" "defmacro" "defmacrop" "defguard" "defguardp")
  (#not-match? @variable.parameter "^__") (#not-any-of? @variable.parameter "binary" "bitstring" "bits" "bytes" "integer" "float" "utf8" "utf16" "utf32" "size" "unit" "signed" "unsigned" "big" "little" "native"))
(call
  target: (identifier) @_def
  (arguments . (binary_operator left: (call target: (identifier) (arguments (_ (identifier) @variable.parameter))) operator: "when"))
  (#any-of? @_def "def" "defp" "defmacro" "defmacrop" "defguard" "defguardp")
  (#not-match? @variable.parameter "^__") (#not-any-of? @variable.parameter "binary" "bitstring" "bits" "bytes" "integer" "float" "utf8" "utf16" "utf32" "size" "unit" "signed" "unsigned" "big" "little" "native"))
(anonymous_function (stab_clause left: (arguments (_ (identifier) @variable.parameter))
  (#not-match? @variable.parameter "^__") (#not-any-of? @variable.parameter "binary" "bitstring" "bits" "bytes" "integer" "float" "utf8" "utf16" "utf32" "size" "unit" "signed" "unsigned" "big" "little" "native")))
(call
  target: (identifier) @_def
  (arguments . (call target: (identifier) (arguments (_ (_ (identifier) @variable.parameter)))))
  (#any-of? @_def "def" "defp" "defmacro" "defmacrop" "defguard" "defguardp")
  (#not-match? @variable.parameter "^__") (#not-any-of? @variable.parameter "binary" "bitstring" "bits" "bytes" "integer" "float" "utf8" "utf16" "utf32" "size" "unit" "signed" "unsigned" "big" "little" "native"))
(call
  target: (identifier) @_def
  (arguments . (binary_operator left: (call target: (identifier) (arguments (_ (_ (identifier) @variable.parameter)))) operator: "when"))
  (#any-of? @_def "def" "defp" "defmacro" "defmacrop" "defguard" "defguardp")
  (#not-match? @variable.parameter "^__") (#not-any-of? @variable.parameter "binary" "bitstring" "bits" "bytes" "integer" "float" "utf8" "utf16" "utf32" "size" "unit" "signed" "unsigned" "big" "little" "native"))
(anonymous_function (stab_clause left: (arguments (_ (_ (identifier) @variable.parameter)))
  (#not-match? @variable.parameter "^__") (#not-any-of? @variable.parameter "binary" "bitstring" "bits" "bytes" "integer" "float" "utf8" "utf16" "utf32" "size" "unit" "signed" "unsigned" "big" "little" "native")))
(call
  target: (identifier) @_def
  (arguments . (call target: (identifier) (arguments (_ (_ (_ (identifier) @variable.parameter))))))
  (#any-of? @_def "def" "defp" "defmacro" "defmacrop" "defguard" "defguardp")
  (#not-match? @variable.parameter "^__") (#not-any-of? @variable.parameter "binary" "bitstring" "bits" "bytes" "integer" "float" "utf8" "utf16" "utf32" "size" "unit" "signed" "unsigned" "big" "little" "native"))
(call
  target: (identifier) @_def
  (arguments . (binary_operator left: (call target: (identifier) (arguments (_ (_ (_ (identifier) @variable.parameter))))) operator: "when"))
  (#any-of? @_def "def" "defp" "defmacro" "defmacrop" "defguard" "defguardp")
  (#not-match? @variable.parameter "^__") (#not-any-of? @variable.parameter "binary" "bitstring" "bits" "bytes" "integer" "float" "utf8" "utf16" "utf32" "size" "unit" "signed" "unsigned" "big" "little" "native"))
(anonymous_function (stab_clause left: (arguments (_ (_ (_ (identifier) @variable.parameter))))
  (#not-match? @variable.parameter "^__") (#not-any-of? @variable.parameter "binary" "bitstring" "bits" "bytes" "integer" "float" "utf8" "utf16" "utf32" "size" "unit" "signed" "unsigned" "big" "little" "native")))
(call
  target: (identifier) @_def
  (arguments . (call target: (identifier) (arguments (_ (_ (_ (_ (identifier) @variable.parameter)))))))
  (#any-of? @_def "def" "defp" "defmacro" "defmacrop" "defguard" "defguardp")
  (#not-match? @variable.parameter "^__") (#not-any-of? @variable.parameter "binary" "bitstring" "bits" "bytes" "integer" "float" "utf8" "utf16" "utf32" "size" "unit" "signed" "unsigned" "big" "little" "native"))
(call
  target: (identifier) @_def
  (arguments . (binary_operator left: (call target: (identifier) (arguments (_ (_ (_ (_ (identifier) @variable.parameter)))))) operator: "when"))
  (#any-of? @_def "def" "defp" "defmacro" "defmacrop" "defguard" "defguardp")
  (#not-match? @variable.parameter "^__") (#not-any-of? @variable.parameter "binary" "bitstring" "bits" "bytes" "integer" "float" "utf8" "utf16" "utf32" "size" "unit" "signed" "unsigned" "big" "little" "native"))
(anonymous_function (stab_clause left: (arguments (_ (_ (_ (_ (identifier) @variable.parameter)))))
  (#not-match? @variable.parameter "^__") (#not-any-of? @variable.parameter "binary" "bitstring" "bits" "bytes" "integer" "float" "utf8" "utf16" "utf32" "size" "unit" "signed" "unsigned" "big" "little" "native")))
(call
  target: (identifier) @_def
  (arguments . (call target: (identifier) (arguments (_ (_ (_ (_ (_ (identifier) @variable.parameter))))))))
  (#any-of? @_def "def" "defp" "defmacro" "defmacrop" "defguard" "defguardp")
  (#not-match? @variable.parameter "^__") (#not-any-of? @variable.parameter "binary" "bitstring" "bits" "bytes" "integer" "float" "utf8" "utf16" "utf32" "size" "unit" "signed" "unsigned" "big" "little" "native"))
(call
  target: (identifier) @_def
  (arguments . (binary_operator left: (call target: (identifier) (arguments (_ (_ (_ (_ (_ (identifier) @variable.parameter))))))) operator: "when"))
  (#any-of? @_def "def" "defp" "defmacro" "defmacrop" "defguard" "defguardp")
  (#not-match? @variable.parameter "^__") (#not-any-of? @variable.parameter "binary" "bitstring" "bits" "bytes" "integer" "float" "utf8" "utf16" "utf32" "size" "unit" "signed" "unsigned" "big" "little" "native"))
(anonymous_function (stab_clause left: (arguments (_ (_ (_ (_ (_ (identifier) @variable.parameter))))))
  (#not-match? @variable.parameter "^__") (#not-any-of? @variable.parameter "binary" "bitstring" "bits" "bytes" "integer" "float" "utf8" "utf16" "utf32" "size" "unit" "signed" "unsigned" "big" "little" "native")))
(call
  target: (identifier) @_def
  (arguments . (call target: (identifier) (arguments (_ (_ (_ (_ (_ (_ (identifier) @variable.parameter)))))))))
  (#any-of? @_def "def" "defp" "defmacro" "defmacrop" "defguard" "defguardp")
  (#not-match? @variable.parameter "^__") (#not-any-of? @variable.parameter "binary" "bitstring" "bits" "bytes" "integer" "float" "utf8" "utf16" "utf32" "size" "unit" "signed" "unsigned" "big" "little" "native"))
(call
  target: (identifier) @_def
  (arguments . (binary_operator left: (call target: (identifier) (arguments (_ (_ (_ (_ (_ (_ (identifier) @variable.parameter)))))))) operator: "when"))
  (#any-of? @_def "def" "defp" "defmacro" "defmacrop" "defguard" "defguardp")
  (#not-match? @variable.parameter "^__") (#not-any-of? @variable.parameter "binary" "bitstring" "bits" "bytes" "integer" "float" "utf8" "utf16" "utf32" "size" "unit" "signed" "unsigned" "big" "little" "native"))
(anonymous_function (stab_clause left: (arguments (_ (_ (_ (_ (_ (_ (identifier) @variable.parameter)))))))
  (#not-match? @variable.parameter "^__") (#not-any-of? @variable.parameter "binary" "bitstring" "bits" "bytes" "integer" "float" "utf8" "utf16" "utf32" "size" "unit" "signed" "unsigned" "big" "little" "native")))
(call
  target: (identifier) @_def
  (arguments . (call target: (identifier) (arguments (_ (_ (_ (_ (_ (_ (_ (identifier) @variable.parameter))))))))))
  (#any-of? @_def "def" "defp" "defmacro" "defmacrop" "defguard" "defguardp")
  (#not-match? @variable.parameter "^__") (#not-any-of? @variable.parameter "binary" "bitstring" "bits" "bytes" "integer" "float" "utf8" "utf16" "utf32" "size" "unit" "signed" "unsigned" "big" "little" "native"))
(call
  target: (identifier) @_def
  (arguments . (binary_operator left: (call target: (identifier) (arguments (_ (_ (_ (_ (_ (_ (_ (identifier) @variable.parameter))))))))) operator: "when"))
  (#any-of? @_def "def" "defp" "defmacro" "defmacrop" "defguard" "defguardp")
  (#not-match? @variable.parameter "^__") (#not-any-of? @variable.parameter "binary" "bitstring" "bits" "bytes" "integer" "float" "utf8" "utf16" "utf32" "size" "unit" "signed" "unsigned" "big" "little" "native"))
(anonymous_function (stab_clause left: (arguments (_ (_ (_ (_ (_ (_ (_ (identifier) @variable.parameter))))))))
  (#not-match? @variable.parameter "^__") (#not-any-of? @variable.parameter "binary" "bitstring" "bits" "bytes" "integer" "float" "utf8" "utf16" "utf32" "size" "unit" "signed" "unsigned" "big" "little" "native")))
