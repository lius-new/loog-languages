; Loog supplement to this folder's highlights.scm (it comes first, this file wins ties).
; Block grammar only. Headings read like the built-in highlighter: marker is a keyword,
; the text a function. Quote markers and thematic breaks are punctuation, the language
; of a code fence is a type, and task list markers and reference definitions get a colour.

(atx_heading (inline) @function)
(setext_heading (paragraph) @function)

[
  (atx_h1_marker)
  (atx_h2_marker)
  (atx_h3_marker)
  (atx_h4_marker)
  (atx_h5_marker)
  (atx_h6_marker)
] @keyword

[
  (block_quote_marker)
  (block_continuation)
  (thematic_break)
] @punctuation

(info_string) @type

(task_list_marker_checked) @constant.builtin
(task_list_marker_unchecked) @punctuation

(link_reference_definition (link_label) @type)
(link_reference_definition (link_destination) @comment.documentation)
