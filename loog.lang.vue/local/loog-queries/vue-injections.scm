; Unqualified script/style blocks. The anchored expression consumes complete
; preceding attributes, including quoted values, so data-lang and text such as
; title="contains lang=ts" do not prevent the default.
((script_element (start_tag) @_start (raw_text) @injection.content)
 (#not-match? @_start "(?i)^<[^\\s>]+(?:\\s+[^\\s=/>'\"]+(?:\\s*=\\s*(?:\"[^\"]*\"|'[^']*'|[^\\s>\"']+))?)*\\s+lang\\s*=")
 (#set! injection.language "javascript"))
((style_element (start_tag) @_start (raw_text) @injection.content)
 (#not-match? @_start "(?i)^<[^\\s>]+(?:\\s+[^\\s=/>'\"]+(?:\\s*=\\s*(?:\"[^\"]*\"|'[^']*'|[^\\s>\"']+))?)*\\s+lang\\s*=")
 (#set! injection.language "css"))

; Explicit quoted or bare language attributes use the installed registry.
((script_element
   (start_tag (attribute (attribute_name) @_name
     [(quoted_attribute_value (attribute_value) @injection.language) (attribute_value) @injection.language]))
   (raw_text) @injection.content)
 (#eq? @_name "lang"))
((style_element
   (start_tag (attribute (attribute_name) @_name
     [(quoted_attribute_value (attribute_value) @injection.language) (attribute_value) @injection.language]))
   (raw_text) @injection.content)
 (#eq? @_name "lang"))
((interpolation (raw_text) @injection.content)
 (#set! injection.language "javascript"))
((directive_attribute
  [(quoted_attribute_value (attribute_value) @injection.content) (attribute_value) @injection.content])
 (#set! injection.language "javascript"))
((dynamic_directive_inner_value) @injection.content
 (#set! injection.language "javascript"))

((attribute (attribute_name) @_name
  [(quoted_attribute_value (attribute_value) @injection.content) (attribute_value) @injection.content])
 (#eq? @_name "style")
 (#set! injection.language "css"))

; A top-level custom block (<i18n lang="json">, <docs lang="markdown">) declares
; its language like script and style do. Its text is parsed as one document;
; only blocks that name a language are injected, and an unknown name is ignored.
((document
   (element
     (start_tag
       (attribute (attribute_name) @_name
         [(quoted_attribute_value (attribute_value) @injection.language) (attribute_value) @injection.language]))
     (text) @injection.content))
 (#eq? @_name "lang")
 (#set! injection.combined))
