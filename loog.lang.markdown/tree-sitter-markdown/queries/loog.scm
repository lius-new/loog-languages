; Structural Markdown roles. Markers recede while headings, destinations and
; language identifiers remain distinct from ordinary prose.

(atx_heading (inline) @keyword)
(setext_heading (paragraph) @keyword)

[
  (atx_h1_marker)
  (atx_h2_marker)
  (atx_h3_marker)
  (atx_h4_marker)
  (atx_h5_marker)
  (atx_h6_marker)
  (setext_h1_underline)
  (setext_h2_underline)
  (thematic_break)
] @punctuation

(info_string (language) @module)

(pipe_table_header "|" @punctuation)
(pipe_table_row "|" @punctuation)
(pipe_table_delimiter_row "|" @punctuation)
(pipe_table_delimiter_cell) @punctuation

(link_reference_definition (link_label) @constant)
(link_reference_definition ":" @punctuation)
(link_reference_definition (link_destination) @string)
(link_reference_definition (link_title) @string)
(link_label "[" @punctuation "]" @punctuation)
