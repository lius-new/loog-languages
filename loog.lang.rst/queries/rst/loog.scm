; Loog supplement to the upstream (Helix) rst highlights.scm, which comes first; this file wins ties.
; The upstream query paints almost every construct as a string and the `..` / `::` of a
; directive as a function. Here titles are functions with punctuation adornments, bullets
; are operators, directive markers are punctuation, directive names are macros, field names
; and roles are attributes, references and targets get their own colours.

(title) @function
"adornment" @punctuation
"bullet" @operator
(transition) @punctuation

".." @punctuation
"::" @punctuation
(directive name: (type) @function.macro)
(directive
  name: (type) @_directive
  body: (body (arguments) @type)
  (#any-of? @_directive "code-block" "code" "sourcecode"))

(field [":" (field_name)] @attribute)

(interpreted_text) @type
(interpreted_text (role) @attribute)

(reference) @function
(target) @type
(link) @comment.documentation

(substitution_reference) @constant
(substitution) @constant

(footnote name: (label) @type)
(citation name: (label) @type)
(target ".." @type)
(footnote ".." @type)
(citation ".." @type)
(comment ".." @comment)
