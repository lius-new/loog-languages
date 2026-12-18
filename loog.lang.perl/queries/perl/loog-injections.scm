; The e modifier evaluates the replacement as Perl code. The pinned scanner
; exposes the complete replacement range, including its named child nodes.
; Plain substitutions and transliterations retain their literal highlighting.
((substitution_regexp
  (replacement) @injection.content
  modifiers: (substitution_regexp_modifiers) @_modifiers)
 (#match? @_modifiers "e")
 (#set! injection.language "perl")
 (#set! injection.include-children))
