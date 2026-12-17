; Loog supplement to the upstream tree-sitter-javascript highlights.scm.
; Written after it so these patterns win ties. Adds the roles upstream leaves
; plain or coarse: private fields, doc comments, regex delimiters.

(private_property_identifier) @property

; JSDoc block comments are documentation, not ordinary comments.
((comment) @comment.documentation
 (#match? @comment.documentation "^/\\*\\*"))

; Upstream marks the whole regex special, but the "/" delimiters fall to the
; generic operator pattern; keep delimiters, pattern and flags one class.
(regex) @string.regex
(regex "/" @string.regex)

; Parameters: functions, methods, arrows, with defaults, rest and destructuring.
; Uses in the body are not marked: that needs scope analysis.
(formal_parameters (identifier) @variable.parameter)
(formal_parameters (assignment_pattern left: (identifier) @variable.parameter))
(formal_parameters (rest_pattern (identifier) @variable.parameter))
(formal_parameters (object_pattern (shorthand_property_identifier_pattern) @variable.parameter))
(formal_parameters (object_pattern (object_assignment_pattern left: (shorthand_property_identifier_pattern) @variable.parameter)))
(formal_parameters (array_pattern (identifier) @variable.parameter))
(arrow_function parameter: (identifier) @variable.parameter)
(formal_parameters (assignment_pattern left: (object_pattern (shorthand_property_identifier_pattern) @variable.parameter)))
(formal_parameters (assignment_pattern left: (object_pattern (object_assignment_pattern left: (shorthand_property_identifier_pattern) @variable.parameter))))
(formal_parameters (assignment_pattern left: (array_pattern (identifier) @variable.parameter)))
