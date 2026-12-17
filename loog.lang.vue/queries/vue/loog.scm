; Loog supplement to this package's own Vue highlights (vue-highlights.scm).
; Written after it so these patterns win ties. Covers the markup grammar only;
; script, style and directive expressions are highlighted by injection.

; &amp; &#169;
(entity) @string.escape

; The quotes belong to the attribute value string.
(quoted_attribute_value) @string

; Shorthand directives: ":" is v-bind, "@" is v-on, "#" is v-slot, so they get
; the same class as the long v-* names.
(directive_attribute [":" "@" "#"] @keyword)

; The argument of a directive (:class, @click, #default, v-model:done) names
; an attribute or event; it was an ordinary variable.
(directive_attribute (directive_value) @attribute)

; {{ expr }} delimiters.
(interpolation ["{{" "}}"] @punctuation)
