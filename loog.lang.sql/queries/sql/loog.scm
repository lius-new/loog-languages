; Loog supplement to the upstream highlights.scm, appended after it so these win ties.
; Upstream's number patterns use Lua-style `%d`, which never matches in Rust regexes,
; so every numeric literal was painted as a string. Also: NULL is a constant, the
; constraint words are keywords, and a created function's name is a function.

((literal) @number
  (#match? @number "^[-+]?[0-9]+$"))

((literal) @number
  (#match? @number "^[-+]?[0-9]*\\.[0-9]+([eE][-+]?[0-9]+)?$"))

(keyword_null) @constant.builtin

; Constraint and option words that upstream paints as a type qualifier.
[
  (keyword_restrict)
  (keyword_unbounded)
  (keyword_unique)
  (keyword_cascade)
  (keyword_check)
  (keyword_option)
  (keyword_local)
  (keyword_cascaded)
  (keyword_nothing)
  (keyword_ignore)
] @keyword

(create_function (keyword_function) . (object_reference name: (identifier) @function))

; Named extensions are schema-level modules, including quoted identifiers.
(create_extension (identifier) @module)


; Relation names, qualified column references and their schemas are different
; semantic objects. SELECT aliases are output-column names; FROM aliases are variables.
(object_reference schema: (identifier) @module)
(object_reference database: (identifier) @module)
(field (object_reference name: (identifier) @variable))
(all_fields (object_reference name: (identifier) @variable))
(field column: [(identifier) (literal)] @property)
(column name: [(identifier) (literal)] @property)
(column_definition name: [(identifier) (literal)] @property)
(term alias: (identifier) @property)
(cte . (identifier) @type)
(create_index column: (identifier) @type)
(create_schema (identifier) @module)
(constraint name: (identifier) @attribute)
(column_definition (keyword_constraint) . (identifier) @attribute)

; Procedural declarations, function body boundaries and language declarations.
(function_argument (identifier) @variable.parameter)
(function_declaration (identifier) @variable)
(var_declaration (identifier) @variable)
(dollar_quote) @string
(function_language (identifier) @module)
(create_trigger (keyword_function) . (object_reference name: (identifier) @function))
(create_function (keyword_returns) . (keyword_trigger) @type.builtin)
(create_type (keyword_enum) @keyword)
(timestamp (keyword_time) @keyword)

; PostgreSQL generated columns and declarative syntax.
[
 (keyword_default) (keyword_generated) (keyword_always) (keyword_concurrently)
 (keyword_preceding) (keyword_following) (keyword_first) (keyword_last)
 (keyword_strict) (keyword_asc) (keyword_desc) (keyword_nulls)
] @keyword
((column_definition (keyword_as) . (field name: (identifier) @keyword))
 (#match? @keyword "^(?i:identity)$"))
(keyword_current_timestamp) @constant.builtin
(keyword_current_user) @constant.builtin
(keyword_session_user) @constant.builtin
((field name: (identifier) @constant.builtin)
 (#match? @constant.builtin "^(?i:current_user|current_timestamp|current_date|current_time|session_user|localtime|localtimestamp)$"))

; Settings, including PostgreSQL's conventional explicit search-path schemas.
(set_statement (object_reference name: (identifier) @attribute))
((set_statement (object_reference name: (identifier) @_setting) (identifier) @module)
 (#match? @_setting "^(?i:search_path)$"))

; The standard unqualified aggregate, scalar, window and date/JSON functions
; have a builtin role. An explicitly schema-qualified custom function retains
; the ordinary function role.
((invocation (object_reference !schema !database name: (identifier) @function.builtin))
 (#match? @function.builtin "^(?i:count|sum|avg|min|max|greatest|least|coalesce|nullif|now|date_trunc|date_part|row_number|dense_rank|rank|percent_rank|cume_dist|ntile|lag|lead|first_value|last_value|nth_value|percentile_cont|percentile_disc|jsonb_build_object|json_build_object|jsonb_agg|json_agg|array_agg|string_agg|extract|lower|upper|length|round|abs|ceil|floor|substring|trim)$"))

; Trigger pseudo-records and the ON CONFLICT excluded row are special values.
((field (object_reference name: (identifier) @variable.builtin))
 (#match? @variable.builtin "^(?i:new|old|excluded)$"))
((ERROR (keyword_new) @variable.builtin))
((ERROR (keyword_old) @variable.builtin))

; Limited recovery highlighting for visible, unquoted reserved PL/SQL words.
; Do not treat the entire error range as code of one role.
((ERROR (identifier) @keyword)
 (#match? @keyword "^(?i:if|then|else|elsif|raise|exception|return|end|select|using|errcode|strict|on|declare)$"))
((ERROR (object_reference name: (identifier) @keyword))
 (#match? @keyword "^(?i:if|then|else|elsif|raise|exception|return|end|select|using|errcode|strict|on|declare)$"))
((ERROR (field name: (identifier) @keyword))
 (#match? @keyword "^(?i:if|then|else|elsif|raise|exception|return|end|select|using|errcode|strict|on|declare|insert|update|commit|into)$"))
((ERROR (field (object_reference name: (identifier) @keyword)))
 (#match? @keyword "^(?i:if|then|else|elsif|raise|exception|return|end|select|using|errcode|strict|on|declare|insert|update|commit|into)$"))
((ERROR (object_reference schema: (identifier) @keyword))
 (#match? @keyword "^(?i:if|then|else|elsif|raise|exception|return|end|select|using|errcode|strict|on|declare|insert|update|commit|into)$"))
((term value: (invocation) alias: (identifier) @keyword)
 (#match? @keyword "^(?i:within)$"))
((ERROR (identifier) @type.builtin) (#match? @type.builtin "^(?i:rowtype)$"))
"::" @operator
