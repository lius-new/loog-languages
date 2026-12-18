; Loog supplement to the upstream HCL grammar. Structural syntactic contexts
; separate block names, keys, traversal members, type constructors and calls.
(numeric_lit) @number
(variable_expr (identifier) @variable)
((variable_expr (identifier) @type.builtin)
  (#any-of? @type.builtin "bool" "string" "number" "object" "tuple" "list" "map" "set" "any"))

; Terraform named-value namespaces are distinguished only in traversal syntax.
((_ (variable_expr (identifier) @variable.builtin) . (get_attr))
  (#any-of? @variable.builtin "var" "local" "path" "each" "count" "data" "terraform" "module" "self"))
(for_intro (identifier) @variable)
(attribute (identifier) @property)
(object_elem key: (expression (variable_expr (identifier) @property)))
(get_attr (identifier) @property)
((_ (variable_expr (identifier) @_path) . (get_attr (identifier) @variable.builtin))
  (#eq? @_path "path")
  (#any-of? @variable.builtin "root" "cwd" "module"))

(block . (identifier) @keyword)
(function_call (identifier) @function)
((function_call (identifier) @type.builtin)
  (#any-of? @type.builtin "bool" "string" "number" "object" "tuple" "list" "map" "set" "any" "optional"))

; Object-comprehension arrows and both branches of the conditional are operators.
(for_object_expr "=>" @operator)
(conditional ["?" ":"] @operator)

; The enclosing template fills literal whitespace omitted by the external
; scanner. Embedded expression nodes and delimiters have their own captures.
(quoted_template) @string
(string_lit) @string
(heredoc_template) @string
(heredoc_start) @operator
(heredoc_identifier) @tag
