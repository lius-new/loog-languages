; A code directive names its language in its argument. Only its content is
; example source; options and surrounding prose remain RST.
((directive
  name: (type) @_directive
  body: (body (arguments) @injection.language (content (content_row)+ @injection.content)))
 (#match? @_directive "(?i)^(code-block|code|sourcecode)$")
 (#not-match? @injection.language "(?i)^(sh|shell)$")
 (#set! injection.include-children))
((directive
  name: (type) @_directive
  body: (body (arguments) @_language (content (content_row)+ @injection.content)))
 (#match? @_directive "(?i)^(code-block|code|sourcecode)$")
 (#match? @_language "(?i)^(sh|shell)$")
 (#set! injection.language "bash")
 (#set! injection.include-children))

; These directives contain RST blocks and inline markup rather than raw text.
; Parsing their content separately retains inline markup and ordinary prose.
((directive
  name: (type) @_directive
  body: (body (content (content_row)+ @injection.content)))
 (#match? @_directive "(?i)^(admonition|attention|caution|danger|error|hint|important|note|tip|warning|seealso|topic|sidebar|figure|table|list-table)$")
 (#set! injection.language "rst")
 (#set! injection.include-children))

; An inline admonition or a replacement substitution accepts inline RST.
((directive
  name: (type) @_directive
  body: (body (arguments) @injection.content))
 (#match? @_directive "(?i)^(attention|caution|danger|error|hint|important|note|tip|warning|seealso|replace)$")
 (#set! injection.language "rst")
 (#set! injection.include-children))
