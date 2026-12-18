; Loog supplement to this package's own Vue highlights (vue-highlights.scm).
; Written after it so these patterns win ties. Covers the markup grammar only;
; script, style and directive expressions are highlighted by injection.

; &amp; &#169;
(entity) @string.escape

; The quotes belong to the attribute value string.
(quoted_attribute_value) @string

; Both complete directive names and shorthand prefixes are attributes. The
; colon introducing the argument of a long directive is a separator.
(directive_name) @attribute
(directive_attribute [":" "." "@" "#"] @attribute)
(directive_attribute (directive_name) ":" @punctuation)

; The argument of a directive (:class, @click, #default, v-model:done) names
; an attribute or event; it was an ordinary variable.
(directive_attribute (directive_value) @attribute)
(directive_modifiers "." @punctuation)
(directive_modifier) @attribute
(dynamic_directive_value ["[" "]"] @punctuation)
(dynamic_directive_inner_value) @variable

(attribute "=" @operator)
(directive_attribute "=" @operator)

; {{ expr }} delimiters.
(interpolation ["{{" "}}"] @punctuation)
