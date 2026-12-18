; YAML 1.2 core scalars retain their typed or textual roles. Anchor and
; alias names denote a reusable value; their sigils are structural punctuation.
["&" "*"] @punctuation
(anchor_name) @variable
(alias_name) @variable

(escape_sequence) @string.escape

; The explicit string tag takes precedence over implicit scalar resolution.
((flow_node
  (tag) @_tag
  (plain_scalar
    [
      (boolean_scalar)
      (null_scalar)
      (integer_scalar)
      (float_scalar)
      (timestamp_scalar)
    ] @string))
  (#any-of? @_tag "!!str" "!<tag:yaml.org,2002:str>"))

; Numeric and boolean-looking mapping keys are still keys. Preserve their
; scalar types in value positions, and quote escape detail in quoted keys.
; Key captures follow explicit-tag captures so a tagged key remains a key.
(block_mapping_pair
  key: (flow_node
    (plain_scalar
      [
        (integer_scalar)
        (float_scalar)
        (boolean_scalar)
        (null_scalar)
        (timestamp_scalar)
      ] @property)))
(flow_pair
  key: (flow_node
    (plain_scalar
      [
        (string_scalar)
        (integer_scalar)
        (float_scalar)
        (boolean_scalar)
        (null_scalar)
        (timestamp_scalar)
      ] @property)))
(flow_pair
  key: (flow_node [ (double_quote_scalar) (single_quote_scalar) ] @property))

; Directives identify the document format; version numbers are values.
(yaml_directive) @keyword
(yaml_version) @number
(tag_directive) @keyword
(tag_handle) @type
(tag_prefix) @string
(directive_name) @keyword
(directive_parameter) @string

; This recovery node is explicitly invalid YAML. Keep its visible text
; separate while allowing the next legitimate mapping pairs and comments.
(invalid_mapping_text) @string
