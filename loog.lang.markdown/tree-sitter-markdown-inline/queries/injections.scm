; Inline tags are parsed together, including isolated closing tags on the
; opposite side of Markdown text. The gaps are still ordinary Markdown.
((html_tag) @injection.content
  (#set! injection.language "html")
  (#set! injection.include-children)
  (#set! injection.combined))

; Autolink delimiters and footnote references are composite inline tokens.
([(uri_autolink) (email_autolink)] @injection.content
  (#set! injection.language "markdown_marker")
  (#set! injection.include-children)
  (#set! injection.combined))

((shortcut_link) @injection.content
  (#match? @injection.content "^\\[\\^.+\\]$")
  (#set! injection.language "markdown_marker")
  (#set! injection.include-children)
  (#set! injection.combined))
