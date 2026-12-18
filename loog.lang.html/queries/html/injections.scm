; A classic script has no type attribute, or explicitly declares a recognized
; JavaScript MIME type. The anchored repetition examines every attribute name,
; so a data-type attribute or a query parameter in src cannot select a grammar.
((script_element
  (start_tag (tag_name) .)
  (raw_text) @injection.content)
 (#set! injection.language "javascript"))

((script_element
  (start_tag (tag_name) . (attribute (attribute_name) @_attribute)+)
  (raw_text) @injection.content)
 (#not-match? @_attribute "(?i)^type$")
 (#set! injection.language "javascript"))

((script_element
  (start_tag (attribute (attribute_name) @_name .))
  (raw_text) @injection.content)
 (#match? @_name "(?i)^type$")
 (#set! injection.language "javascript"))

((script_element
  (start_tag (attribute (attribute_name) @_name (quoted_attribute_value) @_value))
  (raw_text) @injection.content)
 (#match? @_name "(?i)^type$")
 (#match? @_value "^['\"][ \\t\\r\\n]*['\"]$")
 (#set! injection.language "javascript"))

((script_element
  (start_tag (attribute (attribute_name) @_name
    [(attribute_value) @_type (quoted_attribute_value (attribute_value) @_type)]))
  (raw_text) @injection.content)
 (#match? @_name "(?i)^type$")
 (#match? @_type "(?i)^[ \\t]*(module|(?:(?:text|application)/(?:x-)?(?:javascript|ecmascript)(?:1\\.[0-5])?|text/(?:jscript|livescript|babel|jsx))(?:[ \\t]*;.*)?)[ \\t]*$")
 (#set! injection.language "javascript"))

; JSON data blocks, import maps and speculation rules use the JSON grammar.
((script_element
  (start_tag (attribute (attribute_name) @_name
    [(attribute_value) @_type (quoted_attribute_value (attribute_value) @_type)]))
  (raw_text) @injection.content)
 (#match? @_name "(?i)^type$")
 (#match? @_type "(?i)^[ \\t]*(application/(?:[a-z0-9._+-]+\\+)?json(?:[ \\t]*;.*)?|importmap|speculationrules)[ \\t]*$")
 (#set! injection.language "json"))

((style_element (raw_text) @injection.content)
 (#set! injection.language "css"))

; Event-handler attributes contain JavaScript source rather than ordinary
; attribute strings. HTML entity decoding is not a parser injection operation,
; so encoded handler text retains its host highlighting.
((attribute (attribute_name) @_handler
  [(attribute_value) @injection.content
   (quoted_attribute_value (attribute_value) @injection.content)])
 (#match? @_handler "(?i)^on(?:abort|afterprint|animationcancel|animationend|animationiteration|animationstart|auxclick|beforeinput|beforeprint|beforetoggle|beforeunload|blur|cancel|canplay|canplaythrough|change|click|close|contextmenu|copy|cuechange|cut|dblclick|drag|dragend|dragenter|dragleave|dragover|dragstart|drop|durationchange|emptied|ended|error|focus|focusin|focusout|formdata|gotpointercapture|hashchange|input|invalid|keydown|keypress|keyup|load|loadeddata|loadedmetadata|loadstart|lostpointercapture|message|messageerror|mousedown|mouseenter|mouseleave|mousemove|mouseout|mouseover|mouseup|offline|online|pagehide|pageshow|paste|pause|play|playing|pointercancel|pointerdown|pointerenter|pointerleave|pointermove|pointerout|pointerover|pointerup|popstate|progress|ratechange|reset|resize|scroll|scrollend|securitypolicyviolation|seeked|seeking|select|selectionchange|selectstart|slotchange|stalled|storage|submit|suspend|timeupdate|toggle|touchcancel|touchend|touchmove|touchstart|transitioncancel|transitionend|transitionrun|transitionstart|unhandledrejection|unload|volumechange|waiting|wheel)$")
 (#not-match? @injection.content "&(?:#[xX][0-9A-Fa-f]+|#[0-9]+|[A-Za-z][A-Za-z0-9]*);")
 (#set! injection.language "javascript"))
