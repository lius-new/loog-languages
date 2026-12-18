(fenced_code_block
  (info_string
    (language) @injection.language)
  (code_fence_content) @injection.content)

((html_block) @injection.content
  (#set! injection.language "html")
  (#set! injection.combined))

((inline) @injection.content
  (#set! injection.language "markdown_inline")
  (#set! injection.combined))

; Each table cell is an independent inline segment. Parsing a whole row as
; one fragment would allow emphasis and code spans to cross column separators.
((pipe_table_cell) @injection.content
  (#set! injection.language "markdown_inline")
  (#set! injection.include-children))
