[
  (code_span)
  (link_title)
  (emphasis)
] @string

(strong_emphasis) @keyword
(strikethrough) @comment

[
  (emphasis_delimiter)
  (code_span_delimiter)
  (latex_span_delimiter)
] @punctuation

(link_destination) @string

[
  (link_text)
  (image_description)
] @property
(link_label) @constant

[
  (backslash_escape)
  (hard_line_break)
  (entity_reference)
  (numeric_character_reference)
] @string.escape

(image ["!" "[" "]" "(" ")"] @punctuation)
(inline_link ["[" "]" "(" ")"] @punctuation)
(shortcut_link ["[" "]"] @punctuation)
(full_reference_link ["[" "]"] @punctuation)
(collapsed_reference_link ["[" "]"] @punctuation)
(link_label ["[" "]"] @punctuation)

; A footnote reference is represented by a shortcut link whose label starts
; with a caret. Ordinary shortcut links retain the link text role.
((shortcut_link (link_text) @constant)
  (#match? @constant "^\\^"))
(shortcut_link (link_text "^" @punctuation))

((html_tag) @comment
  (#match? @comment "^<!--"))
