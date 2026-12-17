; Loog supplement to the upstream highlights.scm, appended after it so these win ties.
; Upstream paints attribute/member names as variables and numbers as generic constants,
; gives every block type (even top-level `resource`/`variable`) the builtin-type colour,
; and treats type constructors such as `map(...)` as method calls.

(numeric_lit) @number

; Attribute names, object keys and traversal members are properties.
(attribute
  (identifier) @property)

(object_elem
  key: (expression
    (variable_expr
      (identifier) @property)))

(get_attr
  (identifier) @property)

; The path.* members upstream knows stay builtin (restates upstream after the rule above).
(get_attr
  (identifier) @variable.builtin
  (#match? @variable.builtin "^(root|cwd|module)$"))

; Top-level block types (`resource`, `variable`, `terraform`, ...) and `dynamic` are keywords.
(config_file
  (body
    (block
      .
      (identifier) @keyword)))

((block
  .
  (identifier) @keyword)
  (#eq? @keyword "dynamic"))

; Calls are functions; type constructors are types.
(function_call
  (identifier) @function)

((function_call
  (identifier) @type.builtin)
  (#match? @type.builtin "^(bool|string|number|object|tuple|list|map|set|any)$"))

; The heredoc's closing marker (`EOT`).
(heredoc_identifier) @constant
