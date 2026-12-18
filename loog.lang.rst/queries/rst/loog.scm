; RST has document labels, structural markup, directive keywords and literal
; values. Running prose stays in the default text colour.
(title) @tag
"adornment" @punctuation
"bullet" @punctuation
(transition) @punctuation

".." @punctuation
"::" @punctuation
"__" @punctuation
(directive name: (type) @keyword)
((directive
  name: (type) @_directive
  body: (body (arguments) @type))
 (#match? @_directive "(?i)^(code-block|code|sourcecode)$"))
((directive
  name: (type) @_directive
  body: (body (arguments) @string))
 (#match? @_directive "(?i)^(image|figure|literalinclude|include|replace)$"))
((directive
  name: (type) @_directive
  body: (body (content) @string))
 (#match? @_directive "(?i)^(math|toctree)$"))

(literal_block) @string
(doctest_block) @string
(emphasis) @attribute
(strong) @attribute
(term) @tag
(classifier) @attribute
(literal) @string
(list_item ":" @punctuation)

(field ":" @punctuation)
(field (field_name) @property)
((field
  (field_name) @_field
  (field_body (paragraph) @string))
 (#match? @_field "(?i)^(version|date|language|status|caption|alt|width)$"))
((field (field_body (paragraph) @number))
 (#match? @number "^[0-9]+(?:[ \\t]+[0-9]+)*$"))
((field (field_name) @_field (field_body (paragraph) @type))
 (#match? @_field "^type\\s+"))
((field (field_name) @_field (field_body (paragraph) @type.builtin))
 (#match? @_field "^type\\s+")
 (#any-of? @type.builtin "str" "int" "float" "bool" "list" "dict" "tuple" "set" "bytes" "None"))

(interpreted_text) @string
(interpreted_text (role) @attribute)

(reference) @string
(standalone_hyperlink) @string
(target) @tag
(target name: (name) @tag)
(target link: (link) @string)
(inline_target) @tag

(substitution_reference) @variable
(substitution) @variable

(footnote name: (label) @tag)
(citation name: (label) @tag)
(footnote_reference) @tag
(citation_reference) @tag
(target ".." @punctuation)
(target "__" @punctuation)
(footnote ".." @punctuation)
(citation ".." @punctuation)
(comment ".." @comment)
(comment) @comment
