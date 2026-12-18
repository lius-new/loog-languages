; PowerShell roles complement the pinned highlights query. Bindings remain
; ordinary variables except at actual declarations or automatic-variable uses.

(command_parameter) @variable.parameter
(switch_parameter) @variable.parameter
(script_parameter (variable) @variable.parameter)
(class_method_parameter (variable) @variable.parameter)
(class_property_definition (variable) @property)

((variable) @constant.builtin
  (#match? @constant.builtin "^\\$(?i:true|false|null)$"))
((variable) @variable.builtin
  (#match? @variable.builtin "^\\$(?i:_|\\?|\\^|\\$|this|args|input|psitem|pscmdlet|psscriptroot|pscommandpath|psboundparameters|lastexitcode|matches|error|erroractionpreference|warningpreference|verbosepreference|debugpreference|progresspreference|home|pwd|host|ofs|profile|myinvocation|psversiontable|env:[a-z0-9_]+)$"))

(attribute_name) @attribute
(attribute_argument (simple_name) @property)
(key_expression (simple_name) @property)

(enum_statement "enum" . (simple_name) @type)
(class_statement "class" . (simple_name) @type)
(enum_member . (simple_name) @constant)
(class_method_definition . (simple_name) @constructor)
(class_method_definition (type_literal) (simple_name) @function.method)
(invokation_expression (member_name) @function.method)
((invokation_expression "::" (member_name) @constructor)
  (#match? @constructor "^(?i:new)$"))

(class_attribute) @keyword
"in" @keyword

((type_identifier) @type.builtin
  (#match? @type.builtin "^(?i:string|int|long|bool|boolean|double|decimal|float|single|byte|sbyte|char|datetime|timespan|object|void|array|hashtable|ordered|switch|guid|regex|xml|uri|version|securestring|scriptblock|pscustomobject|psobject|int16|int32|int64|uint16|uint32|uint64|ipaddress)$"))
(type_name "." @type)

; Literal command names used through the call operator, and positional
; command-mode words. They are distinct from expression-mode identifiers.
(command command_name: (command_name) @function)
(command command_name: (command_name_expr [(command_name) (path_command_name)] @function))
(command_elements (generic_token) @string)

; The simplified Where-Object comparison syntax puts the comparison word in
; a command parameter rather than the expression grammar.
((command command_name: (command_name) @_where
    command_elements: (command_elements (command_parameter) @operator))
  (#match? @_where "^(?i:where-object|where)$")
  (#match? @operator "^(?i:-(?:[ci]?(?:eq|ne|ge|gt|le|lt|like|notlike|match|notmatch|contains|notcontains)|in|notin|is|isnot))$"))

[(format_operator) (merging_redirection_operator) (file_redirection_operator)] @operator
["@(" "@{" "$("] @punctuation
(string_escape) @string.escape

; In expression mode these comparison operators interpret a direct literal
; operand as a pattern. An arbitrary variable's contents remain unknown.
((comparison_expression
    (comparison_operator) @_pattern_operator
    (additive_expression
      (multiplicative_expression
        (format_expression
          (range_expression
            (array_literal_expression
              (unary_expression (string_literal) @string.regex)))))))
  (#match? @_pattern_operator "^(?i:-(?:[ci]?(?:match|notmatch|replace|split)))$"))

((switch_clause_condition) @keyword
  (#match? @keyword "^(?i:default)$"))

((switch_statement
    (switch_parameters (switch_parameter) @_regex_flag)
    (switch_body (switch_clauses (switch_clause (switch_clause_condition (string_literal) @string.regex)))))
  (#match? @_regex_flag "^(?i:-regex)$"))

; When an else clause is recovered as a command, distinguish its structural
; keyword from the script block following it.
((command command_name: (command_name) @keyword
    command_elements: (command_elements (script_block_expression)))
  (#match? @keyword "^(?i:else|elseif)$"))

((comment) @comment.documentation
  (#match? @comment.documentation "(?im)^\\s*\\.(?:synopsis|description|parameter|example|notes|inputs|outputs|link)\\b"))
