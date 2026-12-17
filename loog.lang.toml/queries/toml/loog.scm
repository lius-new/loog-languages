; Supplements the upstream tree-sitter-toml highlights (queries/toml/highlights.scm),
; which is listed first so these patterns win ties. Upstream draws every bare key as a
; type, so keys and [table] names look the same. Here keys are properties and table
; names stay types; dates and times are numbers rather than strings; escapes are marked.

(pair (bare_key) @property)
(pair (quoted_key) @property)
(pair (dotted_key (bare_key) @property))
(pair (dotted_key (quoted_key) @property))

(table (bare_key) @type)
(table (quoted_key) @type)
(table (dotted_key (bare_key) @type))
(table (dotted_key (quoted_key) @type))
(table_array_element (bare_key) @type)
(table_array_element (quoted_key) @type)
(table_array_element (dotted_key (bare_key) @type))
(table_array_element (dotted_key (quoted_key) @type))

[
  (offset_date_time)
  (local_date_time)
  (local_date)
  (local_time)
] @number

(escape_sequence) @string.escape
