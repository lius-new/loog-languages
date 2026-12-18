; Select exactly one language for each script/style. A language declaration
; takes precedence over the default, whether its value is quoted or bare.
((element
   (start_tag name: (tag_name) @_tag
     (attribute name: (attribute_name) @_lang
       value: [(quoted_attribute_value (attribute_value) @_language) (attribute_value) @_language]))
   (raw_text) @injection.content)
  (#eq? @_tag "script")
  (#eq? @_lang "lang")
  (#match? @_language "^(?i:ts|typescript)$")
  (#set! injection.language "typescript"))

((element
   (start_tag name: (tag_name) @_tag
     (attribute name: (attribute_name) @_lang
       value: [(quoted_attribute_value (attribute_value) @_language) (attribute_value) @_language]))
   (raw_text) @injection.content)
  (#eq? @_tag "script")
  (#eq? @_lang "lang")
  (#match? @_language "^(?i:js|javascript)$")
  (#set! injection.language "javascript"))

((element (start_tag name: (tag_name) @_tag) @_start (raw_text) @injection.content)
  (#eq? @_tag "script")
  (#not-match? @_start "(?i)^<[^\\s>]+(?:\\s+[^\\s=/>'\"]+(?:\\s*=\\s*(?:\"[^\"]*\"|'[^']*'|[^\\s>\"']+))?)*\\s+lang\\s*=")
  (#set! injection.language "javascript"))

((element
   (start_tag name: (tag_name) @_tag
     (attribute name: (attribute_name) @_lang
       value: [(quoted_attribute_value (attribute_value) @_language) (attribute_value) @_language]))
   (raw_text) @injection.content)
  (#eq? @_tag "style")
  (#eq? @_lang "lang")
  (#match? @_language "^(?i:css)$")
  (#set! injection.language "css"))

((element
   (start_tag name: (tag_name) @_tag
     (attribute name: (attribute_name) @_lang
       value: [(quoted_attribute_value (attribute_value) @injection.language) (attribute_value) @injection.language]))
   (raw_text) @injection.content)
  (#eq? @_tag "style")
  (#eq? @_lang "lang")
  (#match? @injection.language "^(?i:scss|sass|less)$"))

((element (start_tag name: (tag_name) @_tag) @_start (raw_text) @injection.content)
  (#eq? @_tag "style")
  (#not-match? @_start "(?i)^<[^\\s>]+(?:\\s+[^\\s=/>'\"]+(?:\\s*=\\s*(?:\"[^\"]*\"|'[^']*'|[^\\s>\"']+))?)*\\s+lang\\s*=")
  (#set! injection.language "css"))

((attribute name: (attribute_name) @_name
   value: [(quoted_attribute_value (attribute_value) @injection.content) (attribute_value) @injection.content])
  (#eq? @_name "style")
  (#set! injection.language "css"))

; These four node types cover each ordinary expression, block expression,
; binding and shorthand attribute exactly once. Redundant parent-specific
; paths consume the live injection-layer budget without adding any syntax.
([
   (expression content: (js) @injection.content)
   (expression_value content: (js) @injection.content)
   (shorthand_attribute content: (js) @injection.content)
   (pattern content: (js) @injection.content)
  ]
  (#set! injection.language "javascript"))

([
   (expression content: (ts) @injection.content)
   (expression_value content: (ts) @injection.content)
   (shorthand_attribute content: (ts) @injection.content)
   (pattern content: (ts) @injection.content)
  ]
  (#set! injection.language "typescript"))

((snippet_block type_parameters: (snippet_type_parameters) @injection.content)
  (#set! injection.language "typescript"))
