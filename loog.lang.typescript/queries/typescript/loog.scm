; Loog supplement to the upstream tree-sitter-javascript + tree-sitter-typescript
; highlights. Written after them so these patterns win ties. The upstream
; "^[A-Z] is a type" rule swallows constants, function names and decorators;
; this restores them, and adds roles upstream leaves plain or coarse.

; Constants beat the capitalised-identifier type rule.
([
    (identifier)
    (shorthand_property_identifier)
    (shorthand_property_identifier_pattern)
    (property_identifier)
  ] @constant
 (#match? @constant "^[A-Z][A-Z\\d_]+$"))

; Enum members.
(enum_body name: (property_identifier) @constant)
(enum_assignment name: (property_identifier) @constant)

; A capitalised function declaration is still a function.
(function_declaration name: (identifier) @function)
(function_signature name: (identifier) @function)

; Interface / abstract method signatures.
(method_signature name: (property_identifier) @function.method)
(abstract_method_signature name: (property_identifier) @function.method)

; Decorators are attributes, including the "@".
(decorator "@" @attribute)
(decorator (identifier) @attribute)
(decorator (call_expression function: (identifier) @attribute))
(decorator (call_expression function: (member_expression property: (property_identifier) @attribute)))

(private_property_identifier) @property

; Keywords upstream leaves plain.
["module" "global" "infer" "is" "asserts"] @keyword

; JSDoc block comments are documentation.
((comment) @comment.documentation
 (#match? @comment.documentation "^/\\*\\*"))

; Keep the "/" delimiters of a regex in the regex class.
(regex) @string.regex
(regex "/" @string.regex)

; Parameters: functions, methods, arrows, signatures, with defaults, rest and
; destructuring. Uses in the body are not marked: that needs scope analysis.
(required_parameter pattern: (identifier) @variable.parameter)
(optional_parameter pattern: (identifier) @variable.parameter)
(required_parameter pattern: (rest_pattern (identifier) @variable.parameter))
(required_parameter pattern: (object_pattern (shorthand_property_identifier_pattern) @variable.parameter))
(required_parameter pattern: (object_pattern (object_assignment_pattern left: (shorthand_property_identifier_pattern) @variable.parameter)))
(required_parameter pattern: (array_pattern (identifier) @variable.parameter))
(arrow_function parameter: (identifier) @variable.parameter)
