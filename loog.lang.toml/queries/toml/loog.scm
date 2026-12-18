; Capture each key segment at its actual token boundaries, with table paths
; distinguished from ordinary assignments and nested inline-table keys.
(pair (bare_key) @property)
(pair (quoted_key) @property)
(pair (dotted_key (bare_key) @property))
(pair (dotted_key (quoted_key) @property))

(table (bare_key) @module)
(table (quoted_key) @module)
(table (dotted_key (bare_key) @module))
(table (dotted_key (quoted_key) @module))
(table_array_element (bare_key) @module)
(table_array_element (quoted_key) @module)
(table_array_element (dotted_key (bare_key) @module))
(table_array_element (dotted_key (quoted_key) @module))

; Date/time values are their own literal class; booleans and numeric values
; retain the original distinct roles. Basic string escapes include the full
; whitespace-eliding multiline continuation.
[(offset_date_time) (local_date_time) (local_date) (local_time)] @constant
(escape_sequence) @string.escape
