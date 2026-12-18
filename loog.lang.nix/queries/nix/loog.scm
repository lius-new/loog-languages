; Loog supplement to the upstream highlights.scm, ordered from generic to specific.

(binding
  attrpath: (attrpath
    attr: [(identifier) (string_expression)] @property))

(select_expression
  attrpath: (attrpath
    attr: [(identifier) (string_expression)] @property))

(has_attr_expression
  attrpath: (attrpath
    attr: [(identifier) (string_expression)] @property))

; An inherit-from selects attributes. Plain inherit uses lexical names.
(inherit_from attrs: (inherited_attrs attr: [(identifier) (string_expression)] @property))
(inherit attrs: (inherited_attrs attr: (identifier) @variable))

; Restated from upstream: a called attribute is a function ...
(apply_expression
  function: (select_expression
    attrpath: (attrpath
      attr: [(identifier) (string_expression)] @function.method .)))

; ... a binding to a lambda defines a function ...
; A let name is a lexical binding, while an attrset key remains a property
; even if the expression bound to it evaluates to a function.
(let_expression
  (binding_set (binding attrpath: (attrpath . (identifier) @variable))))
(let_expression
  (binding_set
    (binding attrpath: (attrpath . (identifier) @function .)
      expression: (function_expression))))
(let_attrset_expression
  (binding_set (binding attrpath: (attrpath . (identifier) @variable))))
(let_attrset_expression
  (binding_set
    (binding attrpath: (attrpath . (identifier) @function .)
      expression: (function_expression))))

; ... and `builtins.name` is a builtin function.
((select_expression
  expression: (variable_expression
    name: (identifier) @_id)
  attrpath: (attrpath
    attr: (identifier) @function.builtin))
  (#eq? @_id "builtins"))

; The built-in attrset is a namespace; its documented scalar values are
; constants, distinct from callable entries.
((variable_expression name: (identifier) @module)
 (#eq? @module "builtins"))
((select_expression
  expression: (variable_expression name: (identifier) @_builtins)
  attrpath: (attrpath attr: (identifier) @constant.builtin))
 (#eq? @_builtins "builtins")
 (#any-of? @constant.builtin "currentSystem" "currentTime" "langVersion" "nixVersion" "nixPath" "storeDir"))

; The import primitive is a callable value, and formals have real separators.
((variable_expression name: (identifier) @function.builtin)
 (#eq? @function.builtin "import"))
(ellipses) @punctuation
(formal "?" @operator)

; The external scanner emits the literal dollar separately from its escape
; introducer. They are both part of the escaped interpolation marker.
((string_expression (dollar_escape) . (string_fragment) @string.escape)
 (#eq? @string.escape "$"))
((indented_string_expression (dollar_escape) . (string_fragment) @string.escape)
 (#eq? @string.escape "$"))

; A non-recursive attrset returned by a function cannot shadow its formal
; parameter names in a direct string or path interpolation.
((function_expression
  [(identifier) @_formal (formals (formal name: (identifier) @_formal))]
  body: (attrset_expression (binding_set (binding expression: [
    (string_expression
      (interpolation expression: (variable_expression name: (identifier) @variable.parameter)))
    (indented_string_expression
      (interpolation expression: (variable_expression name: (identifier) @variable.parameter)))
    (path_expression
      (interpolation expression: (variable_expression name: (identifier) @variable.parameter)))
    (hpath_expression
      (interpolation expression: (variable_expression name: (identifier) @variable.parameter)))
  ]))))
 (#eq? @_formal @variable.parameter))

; Parameter references in an ordinary function body. Nested binding scopes
; are either handled separately or retained conservatively.
((function_expression
  [
    (identifier) @_name
    (formals (formal name: (identifier) @_name))
  ]
  body: [
    (variable_expression name: (identifier) @variable.parameter)
    (inherit attrs: (inherited_attrs attr: (identifier) @variable.parameter))
    (_ [
      (variable_expression name: (identifier) @variable.parameter)
      (inherit attrs: (inherited_attrs attr: (identifier) @variable.parameter))
      (_ [
        (variable_expression name: (identifier) @variable.parameter)
        (inherit attrs: (inherited_attrs attr: (identifier) @variable.parameter))
        (_ [
          (variable_expression name: (identifier) @variable.parameter)
          (inherit attrs: (inherited_attrs attr: (identifier) @variable.parameter))
          (_ [
            (variable_expression name: (identifier) @variable.parameter)
            (inherit attrs: (inherited_attrs attr: (identifier) @variable.parameter))
          ]) @_path
        ]) @_path
      ]) @_path
    ]) @_path
  ])
 (#eq? @_name @variable.parameter)
 (#not-match? @_path "^\\s*(?:let\\b|rec\\s*\\{|[A-Za-z_][A-Za-z0-9_'-]*\\s*:|(?:[A-Za-z_][A-Za-z0-9_'-]*\\s*@\\s*)?\\{[\\s\\S]*\\}\\s*(?:@\\s*[A-Za-z_][A-Za-z0-9_'-]*\\s*)?:)"))

; Parameter references in an direct let body. Nested binding scopes
; are either handled separately or retained conservatively.
((function_expression
  [
    (identifier) @_name
    (formals (formal name: (identifier) @_name))
  ]
  body: (let_expression [
    (variable_expression name: (identifier) @variable.parameter)
    (inherit attrs: (inherited_attrs attr: (identifier) @variable.parameter))
    (_ [
      (variable_expression name: (identifier) @variable.parameter)
      (inherit attrs: (inherited_attrs attr: (identifier) @variable.parameter))
      (_ [
        (variable_expression name: (identifier) @variable.parameter)
        (inherit attrs: (inherited_attrs attr: (identifier) @variable.parameter))
        (_ [
          (variable_expression name: (identifier) @variable.parameter)
          (inherit attrs: (inherited_attrs attr: (identifier) @variable.parameter))
          (_ [
            (variable_expression name: (identifier) @variable.parameter)
            (inherit attrs: (inherited_attrs attr: (identifier) @variable.parameter))
          ]) @_path
        ]) @_path
      ]) @_path
    ]) @_path
  ]))
 (#eq? @_name @variable.parameter)
 (#not-match? @_path "^\\s*(?:let\\b|rec\\s*\\{|[A-Za-z_][A-Za-z0-9_'-]*\\s*:|(?:[A-Za-z_][A-Za-z0-9_'-]*\\s*@\\s*)?\\{[\\s\\S]*\\}\\s*(?:@\\s*[A-Za-z_][A-Za-z0-9_'-]*\\s*)?:)"))

; Parameter references in an with-protected direct let body. Nested binding scopes
; are either handled separately or retained conservatively.
((function_expression
  [
    (identifier) @_name
    (formals (formal name: (identifier) @_name))
  ]
  body: (with_expression body: (let_expression [
    (variable_expression name: (identifier) @variable.parameter)
    (inherit attrs: (inherited_attrs attr: (identifier) @variable.parameter))
    (_ [
      (variable_expression name: (identifier) @variable.parameter)
      (inherit attrs: (inherited_attrs attr: (identifier) @variable.parameter))
      (_ [
        (variable_expression name: (identifier) @variable.parameter)
        (inherit attrs: (inherited_attrs attr: (identifier) @variable.parameter))
        (_ [
          (variable_expression name: (identifier) @variable.parameter)
          (inherit attrs: (inherited_attrs attr: (identifier) @variable.parameter))
          (_ [
            (variable_expression name: (identifier) @variable.parameter)
            (inherit attrs: (inherited_attrs attr: (identifier) @variable.parameter))
          ]) @_path
        ]) @_path
      ]) @_path
    ]) @_path
  ])))
 (#eq? @_name @variable.parameter)
 (#not-match? @_path "^\\s*(?:let\\b|rec\\s*\\{|[A-Za-z_][A-Za-z0-9_'-]*\\s*:|(?:[A-Za-z_][A-Za-z0-9_'-]*\\s*@\\s*)?\\{[\\s\\S]*\\}\\s*(?:@\\s*[A-Za-z_][A-Za-z0-9_'-]*\\s*)?:)"))

; Parameter references in an curried function body. Nested binding scopes
; are either handled separately or retained conservatively.
((function_expression
  [
    (identifier) @_name
    (formals (formal name: (identifier) @_name))
  ]
  body: (function_expression body: [
    (variable_expression name: (identifier) @variable.parameter)
    (inherit attrs: (inherited_attrs attr: (identifier) @variable.parameter))
    (_ [
      (variable_expression name: (identifier) @variable.parameter)
      (inherit attrs: (inherited_attrs attr: (identifier) @variable.parameter))
      (_ [
        (variable_expression name: (identifier) @variable.parameter)
        (inherit attrs: (inherited_attrs attr: (identifier) @variable.parameter))
        (_ [
          (variable_expression name: (identifier) @variable.parameter)
          (inherit attrs: (inherited_attrs attr: (identifier) @variable.parameter))
          (_ [
            (variable_expression name: (identifier) @variable.parameter)
            (inherit attrs: (inherited_attrs attr: (identifier) @variable.parameter))
          ]) @_path
        ]) @_path
      ]) @_path
    ]) @_path
  ]))
 (#eq? @_name @variable.parameter)
 (#not-match? @_path "^\\s*(?:let\\b|rec\\s*\\{|[A-Za-z_][A-Za-z0-9_'-]*\\s*:|(?:[A-Za-z_][A-Za-z0-9_'-]*\\s*@\\s*)?\\{[\\s\\S]*\\}\\s*(?:@\\s*[A-Za-z_][A-Za-z0-9_'-]*\\s*)?:)"))

; Parameter references in an curried function with a direct let. Nested binding scopes
; are either handled separately or retained conservatively.
((function_expression
  [
    (identifier) @_name
    (formals (formal name: (identifier) @_name))
  ]
  body: (function_expression body: (let_expression [
    (variable_expression name: (identifier) @variable.parameter)
    (inherit attrs: (inherited_attrs attr: (identifier) @variable.parameter))
    (_ [
      (variable_expression name: (identifier) @variable.parameter)
      (inherit attrs: (inherited_attrs attr: (identifier) @variable.parameter))
      (_ [
        (variable_expression name: (identifier) @variable.parameter)
        (inherit attrs: (inherited_attrs attr: (identifier) @variable.parameter))
        (_ [
          (variable_expression name: (identifier) @variable.parameter)
          (inherit attrs: (inherited_attrs attr: (identifier) @variable.parameter))
          (_ [
            (variable_expression name: (identifier) @variable.parameter)
            (inherit attrs: (inherited_attrs attr: (identifier) @variable.parameter))
          ]) @_path
        ]) @_path
      ]) @_path
    ]) @_path
  ])))
 (#eq? @_name @variable.parameter)
 (#not-match? @_path "^\\s*(?:let\\b|rec\\s*\\{|[A-Za-z_][A-Za-z0-9_'-]*\\s*:|(?:[A-Za-z_][A-Za-z0-9_'-]*\\s*@\\s*)?\\{[\\s\\S]*\\}\\s*(?:@\\s*[A-Za-z_][A-Za-z0-9_'-]*\\s*)?:)"))

; Formal defaults share the function's lexical parameter names.
((function_expression formals: (formals (formal name: (identifier) @_name) (formal default: [
    (variable_expression name: (identifier) @variable.parameter)
    (inherit attrs: (inherited_attrs attr: (identifier) @variable.parameter))
    (_ [
      (variable_expression name: (identifier) @variable.parameter)
      (inherit attrs: (inherited_attrs attr: (identifier) @variable.parameter))
      (_ [
        (variable_expression name: (identifier) @variable.parameter)
        (inherit attrs: (inherited_attrs attr: (identifier) @variable.parameter))
        (_ [
          (variable_expression name: (identifier) @variable.parameter)
          (inherit attrs: (inherited_attrs attr: (identifier) @variable.parameter))
          (_ [
            (variable_expression name: (identifier) @variable.parameter)
            (inherit attrs: (inherited_attrs attr: (identifier) @variable.parameter))
            (_ [
              (variable_expression name: (identifier) @variable.parameter)
              (inherit attrs: (inherited_attrs attr: (identifier) @variable.parameter))
            ]) @_path
          ]) @_path
        ]) @_path
      ]) @_path
    ]) @_path
  ])))
 (#eq? @_name @variable.parameter)
 (#not-match? @_path "^\\s*(?:let\\b|rec\\s*\\{|[A-Za-z_][A-Za-z0-9_'-]*\\s*:|(?:[A-Za-z_][A-Za-z0-9_'-]*\\s*@\\s*)?\\{[\\s\\S]*\\}\\s*(?:@\\s*[A-Za-z_][A-Za-z0-9_'-]*\\s*)?:)"))

; Formal defaults share the function's lexical parameter names.
((function_expression formals: (formals (formal default: [
    (variable_expression name: (identifier) @variable.parameter)
    (inherit attrs: (inherited_attrs attr: (identifier) @variable.parameter))
    (_ [
      (variable_expression name: (identifier) @variable.parameter)
      (inherit attrs: (inherited_attrs attr: (identifier) @variable.parameter))
      (_ [
        (variable_expression name: (identifier) @variable.parameter)
        (inherit attrs: (inherited_attrs attr: (identifier) @variable.parameter))
        (_ [
          (variable_expression name: (identifier) @variable.parameter)
          (inherit attrs: (inherited_attrs attr: (identifier) @variable.parameter))
          (_ [
            (variable_expression name: (identifier) @variable.parameter)
            (inherit attrs: (inherited_attrs attr: (identifier) @variable.parameter))
            (_ [
              (variable_expression name: (identifier) @variable.parameter)
              (inherit attrs: (inherited_attrs attr: (identifier) @variable.parameter))
            ]) @_path
          ]) @_path
        ]) @_path
      ]) @_path
    ]) @_path
  ]) (formal name: (identifier) @_name)))
 (#eq? @_name @variable.parameter)
 (#not-match? @_path "^\\s*(?:let\\b|rec\\s*\\{|[A-Za-z_][A-Za-z0-9_'-]*\\s*:|(?:[A-Za-z_][A-Za-z0-9_'-]*\\s*@\\s*)?\\{[\\s\\S]*\\}\\s*(?:@\\s*[A-Za-z_][A-Za-z0-9_'-]*\\s*)?:)"))

((function_expression formals: (formals
  (formal name: (identifier) @_name default: [
    (variable_expression name: (identifier) @variable.parameter)
    (inherit attrs: (inherited_attrs attr: (identifier) @variable.parameter))
    (_ [
      (variable_expression name: (identifier) @variable.parameter)
      (inherit attrs: (inherited_attrs attr: (identifier) @variable.parameter))
      (_ [
        (variable_expression name: (identifier) @variable.parameter)
        (inherit attrs: (inherited_attrs attr: (identifier) @variable.parameter))
        (_ [
          (variable_expression name: (identifier) @variable.parameter)
          (inherit attrs: (inherited_attrs attr: (identifier) @variable.parameter))
          (_ [
            (variable_expression name: (identifier) @variable.parameter)
            (inherit attrs: (inherited_attrs attr: (identifier) @variable.parameter))
            (_ [
              (variable_expression name: (identifier) @variable.parameter)
              (inherit attrs: (inherited_attrs attr: (identifier) @variable.parameter))
            ]) @_path
          ]) @_path
        ]) @_path
      ]) @_path
    ]) @_path
  ])))
 (#eq? @_name @variable.parameter)
 (#not-match? @_path "^\\s*(?:let\\b|rec\\s*\\{|[A-Za-z_][A-Za-z0-9_'-]*\\s*:|(?:[A-Za-z_][A-Za-z0-9_'-]*\\s*@\\s*)?\\{[\\s\\S]*\\}\\s*(?:@\\s*[A-Za-z_][A-Za-z0-9_'-]*\\s*)?:)"))

; variable references belonging to the immediate let bindings.
((let_expression
  (binding_set (binding attrpath: (attrpath . (identifier) @_name .)))
  body: [
    (variable_expression name: (identifier) @variable)
    (inherit attrs: (inherited_attrs attr: (identifier) @variable))
    (_ [
      (variable_expression name: (identifier) @variable)
      (inherit attrs: (inherited_attrs attr: (identifier) @variable))
      (_ [
        (variable_expression name: (identifier) @variable)
        (inherit attrs: (inherited_attrs attr: (identifier) @variable))
        (_ [
          (variable_expression name: (identifier) @variable)
          (inherit attrs: (inherited_attrs attr: (identifier) @variable))
          (_ [
            (variable_expression name: (identifier) @variable)
            (inherit attrs: (inherited_attrs attr: (identifier) @variable))
          ]) @_path
        ]) @_path
      ]) @_path
    ]) @_path
  ])
 (#eq? @_name @variable)
 (#not-match? @_path "^\\s*(?:let\\b|rec\\s*\\{|[A-Za-z_][A-Za-z0-9_'-]*\\s*:|(?:[A-Za-z_][A-Za-z0-9_'-]*\\s*@\\s*)?\\{[\\s\\S]*\\}\\s*(?:@\\s*[A-Za-z_][A-Za-z0-9_'-]*\\s*)?:)"))

((let_expression
  (binding_set (binding attrpath: (attrpath . (identifier) @_name .) expression: [
    (variable_expression name: (identifier) @variable)
    (inherit attrs: (inherited_attrs attr: (identifier) @variable))
    (_ [
      (variable_expression name: (identifier) @variable)
      (inherit attrs: (inherited_attrs attr: (identifier) @variable))
      (_ [
        (variable_expression name: (identifier) @variable)
        (inherit attrs: (inherited_attrs attr: (identifier) @variable))
        (_ [
          (variable_expression name: (identifier) @variable)
          (inherit attrs: (inherited_attrs attr: (identifier) @variable))
          (_ [
            (variable_expression name: (identifier) @variable)
            (inherit attrs: (inherited_attrs attr: (identifier) @variable))
          ]) @_path
        ]) @_path
      ]) @_path
    ]) @_path
  ])))
 (#eq? @_name @variable)
 (#not-match? @_path "^\\s*(?:let\\b|rec\\s*\\{|[A-Za-z_][A-Za-z0-9_'-]*\\s*:|(?:[A-Za-z_][A-Za-z0-9_'-]*\\s*@\\s*)?\\{[\\s\\S]*\\}\\s*(?:@\\s*[A-Za-z_][A-Za-z0-9_'-]*\\s*)?:)"))

((let_expression
  (binding_set
    (binding attrpath: (attrpath . (identifier) @_name .))
    (binding expression: [
    (variable_expression name: (identifier) @variable)
    (inherit attrs: (inherited_attrs attr: (identifier) @variable))
    (_ [
      (variable_expression name: (identifier) @variable)
      (inherit attrs: (inherited_attrs attr: (identifier) @variable))
      (_ [
        (variable_expression name: (identifier) @variable)
        (inherit attrs: (inherited_attrs attr: (identifier) @variable))
        (_ [
          (variable_expression name: (identifier) @variable)
          (inherit attrs: (inherited_attrs attr: (identifier) @variable))
          (_ [
            (variable_expression name: (identifier) @variable)
            (inherit attrs: (inherited_attrs attr: (identifier) @variable))
          ]) @_path
        ]) @_path
      ]) @_path
    ]) @_path
  ])))
 (#eq? @_name @variable)
 (#not-match? @_path "^\\s*(?:let\\b|rec\\s*\\{|[A-Za-z_][A-Za-z0-9_'-]*\\s*:|(?:[A-Za-z_][A-Za-z0-9_'-]*\\s*@\\s*)?\\{[\\s\\S]*\\}\\s*(?:@\\s*[A-Za-z_][A-Za-z0-9_'-]*\\s*)?:)"))

((let_expression
  (binding_set
    (binding expression: [
    (variable_expression name: (identifier) @variable)
    (inherit attrs: (inherited_attrs attr: (identifier) @variable))
    (_ [
      (variable_expression name: (identifier) @variable)
      (inherit attrs: (inherited_attrs attr: (identifier) @variable))
      (_ [
        (variable_expression name: (identifier) @variable)
        (inherit attrs: (inherited_attrs attr: (identifier) @variable))
        (_ [
          (variable_expression name: (identifier) @variable)
          (inherit attrs: (inherited_attrs attr: (identifier) @variable))
          (_ [
            (variable_expression name: (identifier) @variable)
            (inherit attrs: (inherited_attrs attr: (identifier) @variable))
          ]) @_path
        ]) @_path
      ]) @_path
    ]) @_path
  ])
    (binding attrpath: (attrpath . (identifier) @_name .))))
 (#eq? @_name @variable)
 (#not-match? @_path "^\\s*(?:let\\b|rec\\s*\\{|[A-Za-z_][A-Za-z0-9_'-]*\\s*:|(?:[A-Za-z_][A-Za-z0-9_'-]*\\s*@\\s*)?\\{[\\s\\S]*\\}\\s*(?:@\\s*[A-Za-z_][A-Za-z0-9_'-]*\\s*)?:)"))

; function references belonging to the immediate let bindings.
((let_expression
  (binding_set (binding attrpath: (attrpath . (identifier) @_name .) expression: (function_expression)))
  body: [
    (variable_expression name: (identifier) @function)
    (inherit attrs: (inherited_attrs attr: (identifier) @function))
    (_ [
      (variable_expression name: (identifier) @function)
      (inherit attrs: (inherited_attrs attr: (identifier) @function))
      (_ [
        (variable_expression name: (identifier) @function)
        (inherit attrs: (inherited_attrs attr: (identifier) @function))
        (_ [
          (variable_expression name: (identifier) @function)
          (inherit attrs: (inherited_attrs attr: (identifier) @function))
          (_ [
            (variable_expression name: (identifier) @function)
            (inherit attrs: (inherited_attrs attr: (identifier) @function))
          ]) @_path
        ]) @_path
      ]) @_path
    ]) @_path
  ])
 (#eq? @_name @function)
 (#not-match? @_path "^\\s*(?:let\\b|rec\\s*\\{|[A-Za-z_][A-Za-z0-9_'-]*\\s*:|(?:[A-Za-z_][A-Za-z0-9_'-]*\\s*@\\s*)?\\{[\\s\\S]*\\}\\s*(?:@\\s*[A-Za-z_][A-Za-z0-9_'-]*\\s*)?:)"))

((let_expression
  (binding_set
    (binding attrpath: (attrpath . (identifier) @_name .) expression: (function_expression))
    (binding expression: [
    (variable_expression name: (identifier) @function)
    (inherit attrs: (inherited_attrs attr: (identifier) @function))
    (_ [
      (variable_expression name: (identifier) @function)
      (inherit attrs: (inherited_attrs attr: (identifier) @function))
      (_ [
        (variable_expression name: (identifier) @function)
        (inherit attrs: (inherited_attrs attr: (identifier) @function))
        (_ [
          (variable_expression name: (identifier) @function)
          (inherit attrs: (inherited_attrs attr: (identifier) @function))
          (_ [
            (variable_expression name: (identifier) @function)
            (inherit attrs: (inherited_attrs attr: (identifier) @function))
          ]) @_path
        ]) @_path
      ]) @_path
    ]) @_path
  ])))
 (#eq? @_name @function)
 (#not-match? @_path "^\\s*(?:let\\b|rec\\s*\\{|[A-Za-z_][A-Za-z0-9_'-]*\\s*:|(?:[A-Za-z_][A-Za-z0-9_'-]*\\s*@\\s*)?\\{[\\s\\S]*\\}\\s*(?:@\\s*[A-Za-z_][A-Za-z0-9_'-]*\\s*)?:)"))

((let_expression
  (binding_set
    (binding expression: [
    (variable_expression name: (identifier) @function)
    (inherit attrs: (inherited_attrs attr: (identifier) @function))
    (_ [
      (variable_expression name: (identifier) @function)
      (inherit attrs: (inherited_attrs attr: (identifier) @function))
      (_ [
        (variable_expression name: (identifier) @function)
        (inherit attrs: (inherited_attrs attr: (identifier) @function))
        (_ [
          (variable_expression name: (identifier) @function)
          (inherit attrs: (inherited_attrs attr: (identifier) @function))
          (_ [
            (variable_expression name: (identifier) @function)
            (inherit attrs: (inherited_attrs attr: (identifier) @function))
          ]) @_path
        ]) @_path
      ]) @_path
    ]) @_path
  ])
    (binding attrpath: (attrpath . (identifier) @_name .) expression: (function_expression))))
 (#eq? @_name @function)
 (#not-match? @_path "^\\s*(?:let\\b|rec\\s*\\{|[A-Za-z_][A-Za-z0-9_'-]*\\s*:|(?:[A-Za-z_][A-Za-z0-9_'-]*\\s*@\\s*)?\\{[\\s\\S]*\\}\\s*(?:@\\s*[A-Za-z_][A-Za-z0-9_'-]*\\s*)?:)"))

; Unqualified recursive attributes refer to keys declared by the same set.
((rec_attrset_expression
  (binding_set
    (binding attrpath: (attrpath . (identifier) @_name .))
    (binding expression: [
    (variable_expression name: (identifier) @property)
    (inherit attrs: (inherited_attrs attr: (identifier) @property))
    (_ [
      (variable_expression name: (identifier) @property)
      (inherit attrs: (inherited_attrs attr: (identifier) @property))
      (_ [
        (variable_expression name: (identifier) @property)
        (inherit attrs: (inherited_attrs attr: (identifier) @property))
        (_ [
          (variable_expression name: (identifier) @property)
          (inherit attrs: (inherited_attrs attr: (identifier) @property))
          (_ [
            (variable_expression name: (identifier) @property)
            (inherit attrs: (inherited_attrs attr: (identifier) @property))
          ]) @_path
        ]) @_path
      ]) @_path
    ]) @_path
  ])))
 (#eq? @_name @property)
 (#not-match? @_path "^\\s*(?:let\\b|rec\\s*\\{|[A-Za-z_][A-Za-z0-9_'-]*\\s*:|(?:[A-Za-z_][A-Za-z0-9_'-]*\\s*@\\s*)?\\{[\\s\\S]*\\}\\s*(?:@\\s*[A-Za-z_][A-Za-z0-9_'-]*\\s*)?:)"))

((rec_attrset_expression
  (binding_set
    (binding expression: [
    (variable_expression name: (identifier) @property)
    (inherit attrs: (inherited_attrs attr: (identifier) @property))
    (_ [
      (variable_expression name: (identifier) @property)
      (inherit attrs: (inherited_attrs attr: (identifier) @property))
      (_ [
        (variable_expression name: (identifier) @property)
        (inherit attrs: (inherited_attrs attr: (identifier) @property))
        (_ [
          (variable_expression name: (identifier) @property)
          (inherit attrs: (inherited_attrs attr: (identifier) @property))
          (_ [
            (variable_expression name: (identifier) @property)
            (inherit attrs: (inherited_attrs attr: (identifier) @property))
          ]) @_path
        ]) @_path
      ]) @_path
    ]) @_path
  ])
    (binding attrpath: (attrpath . (identifier) @_name .))))
 (#eq? @_name @property)
 (#not-match? @_path "^\\s*(?:let\\b|rec\\s*\\{|[A-Za-z_][A-Za-z0-9_'-]*\\s*:|(?:[A-Za-z_][A-Za-z0-9_'-]*\\s*@\\s*)?\\{[\\s\\S]*\\}\\s*(?:@\\s*[A-Za-z_][A-Za-z0-9_'-]*\\s*)?:)"))
