; Loog supplement, applied after upstream captures.

; Capitalised identifiers used as expressions are class/object references.
((simple_identifier) @type
 (#match? @type "^[A-Z][A-Za-z0-9]*[a-z][A-Za-z0-9]*$"))
; ALL_CAPS identifiers are constants, also after a dot.
((simple_identifier) @constant
 (#match? @constant "^[A-Z][A-Z0-9_]+$"))

; The spelling it is a normal identifier outside an implicit lambda.
((simple_identifier) @variable (#eq? @variable "it"))
(parameter (simple_identifier) @variable.parameter)
(parameter_with_optional_type (simple_identifier) @variable.parameter)
(lambda_parameters (variable_declaration (simple_identifier) @variable.parameter))
((navigation_suffix (simple_identifier) @property) (#eq? @property "it"))

; Function names: the first simple identifier of a declaration, whatever precedes it.
(function_declaration (simple_identifier) @function)

; Calls: Foo(...) builds an object, x.foo(...) is a method call.
((call_expression . (simple_identifier) @constructor)
 (#match? @constructor "^[A-Z][A-Za-z0-9]*[a-z][A-Za-z0-9]*$"))
(call_expression
  (navigation_expression
    (navigation_suffix (simple_identifier) @function.method) .))
((call_expression
  (navigation_expression
    (navigation_suffix (simple_identifier) @constructor) .))
 (#match? @constructor "^[A-Z][A-Za-z0-9_]*$"))

; Member declarations are distinct from top-level and extension functions.
(class_body (function_declaration (simple_identifier) @function.method))
(enum_class_body (function_declaration (simple_identifier) @function.method))

; A primary constructor parameter is a property only with val or var.
(class_parameter (simple_identifier) @variable.parameter)
(class_parameter (binding_pattern_kind) (simple_identifier) @property)
(value_argument (simple_identifier) @property "=")
(lambda_parameters
  (multi_variable_declaration (variable_declaration (simple_identifier) @variable.parameter)))

; Infix calls are ordinary methods and callable references keep their own role.
(infix_expression (_) . (simple_identifier) @function.method . (_))
(callable_reference (simple_identifier) @function.method)
((callable_reference (type_identifier) @variable)
 (#match? @variable "^[a-z_]"))
((navigation_expression . (simple_identifier) @type)
 (#any-of? @type "UUID" "URI" "URL"))
((call_expression . (simple_identifier) @function.builtin)
 (#eq? @function.builtin "sequenceOf"))

; Package and import paths: lower-case segments are modules, capitalised ones types.
"package" @keyword
(package_header (identifier (simple_identifier) @module))
((import_header (identifier (simple_identifier) @module))
 (#match? @module "^[a-z]"))
((import_header (identifier (simple_identifier) @type))
 (#match? @type "^[A-Z]"))
(import_alias (type_identifier) @type)
((import_header (identifier (simple_identifier) @function .) .)
 (#match? @function "^[a-z]"))
((import_header (identifier (simple_identifier) @function .) (import_alias))
 (#match? @function "^[a-z]"))
(wildcard_import) @operator

; Soft keywords and operators that are words.
[ "companion" "by" "where" ] @keyword
[ "as" "as?" "in" "is" ] @operator
(import_alias "as" @keyword)
(variance_modifier) @keyword
(getter "get" @keyword)
(setter "set" @keyword)
(anonymous_initializer "init" @keyword)
(type_parameters ["<" ">"] @punctuation)
(type_arguments ["<" ">"] @punctuation)
(quest) @punctuation

; Builtin types the upstream list lacks.
((type_identifier) @type.builtin
 (#any-of? @type.builtin "Unit" "Any" "Nothing"))

; String templates: $name is a variable.
(interpolated_identifier) @variable

; Discarded binding names are intentionally unstyled.
((simple_identifier) @_none (#eq? @_none "_"))
(label) @tag

; KDoc comments.
((multiline_comment) @comment.documentation
 (#match? @comment.documentation "^/\\*\\*[^/]"))

; Escapes have separate ranges in the pinned scanner patch.
(string_escape_seq) @string.escape
; Both grammar forms use the callable reference operator.
(callable_reference "::" @operator)
(navigation_suffix "::" @operator (simple_identifier) @function.method)

; Binding references in actual expression positions. The lexical guards
; limit matching when a shadowing declaration could intervene.
((function_declaration
  (function_value_parameters (parameter (simple_identifier) @_name))
  (function_body [
    (_primary_expression/simple_identifier) @variable.parameter
    (interpolated_identifier) @variable.parameter
    (directly_assignable_expression (simple_identifier) @variable.parameter)
    (_ [
      (_primary_expression/simple_identifier) @variable.parameter
      (interpolated_identifier) @variable.parameter
      (directly_assignable_expression (simple_identifier) @variable.parameter)
      (_ [
        (_primary_expression/simple_identifier) @variable.parameter
        (interpolated_identifier) @variable.parameter
        (directly_assignable_expression (simple_identifier) @variable.parameter)
        (_ [
          (_primary_expression/simple_identifier) @variable.parameter
          (interpolated_identifier) @variable.parameter
          (directly_assignable_expression (simple_identifier) @variable.parameter)
          (_ [
            (_primary_expression/simple_identifier) @variable.parameter
            (interpolated_identifier) @variable.parameter
            (directly_assignable_expression (simple_identifier) @variable.parameter)
            (_ [
              (_primary_expression/simple_identifier) @variable.parameter
              (interpolated_identifier) @variable.parameter
              (directly_assignable_expression (simple_identifier) @variable.parameter)
              (_ [
                (_primary_expression/simple_identifier) @variable.parameter
                (interpolated_identifier) @variable.parameter
                (directly_assignable_expression (simple_identifier) @variable.parameter)
                (_ [
                  (_primary_expression/simple_identifier) @variable.parameter
                  (interpolated_identifier) @variable.parameter
                  (directly_assignable_expression (simple_identifier) @variable.parameter)
                  (_ [
                    (_primary_expression/simple_identifier) @variable.parameter
                    (interpolated_identifier) @variable.parameter
                    (directly_assignable_expression (simple_identifier) @variable.parameter)
                    (_ [
                      (_primary_expression/simple_identifier) @variable.parameter
                      (interpolated_identifier) @variable.parameter
                      (directly_assignable_expression (simple_identifier) @variable.parameter)
                      (_ [
                        (_primary_expression/simple_identifier) @variable.parameter
                        (interpolated_identifier) @variable.parameter
                        (directly_assignable_expression (simple_identifier) @variable.parameter)
                      ]) @_path
                    ]) @_path
                  ]) @_path
                ]) @_path
              ]) @_path
            ]) @_path
          ]) @_path
        ]) @_path
      ]) @_path
    ]) @_path
  ]) @_scope)
 (#eq? @_name @variable.parameter)
 (#not-match? @_scope "\\b(?:val|var|fun|class|interface|object)\\s|\\b(?:for|catch)\\s*\\(")
 (#not-match? @_path "^\\s*(?:\\{[^{}]*->|(?:fun|class|interface|object|for|catch)\\b)"))

; References in the first statement before later local declarations.
((function_declaration
  (function_value_parameters (parameter (simple_identifier) @_name))
  (function_body (statements . [
    (_primary_expression/simple_identifier) @variable.parameter
    (interpolated_identifier) @variable.parameter
    (directly_assignable_expression (simple_identifier) @variable.parameter)
    (_ [
      (_primary_expression/simple_identifier) @variable.parameter
      (interpolated_identifier) @variable.parameter
      (directly_assignable_expression (simple_identifier) @variable.parameter)
      (_ [
        (_primary_expression/simple_identifier) @variable.parameter
        (interpolated_identifier) @variable.parameter
        (directly_assignable_expression (simple_identifier) @variable.parameter)
        (_ [
          (_primary_expression/simple_identifier) @variable.parameter
          (interpolated_identifier) @variable.parameter
          (directly_assignable_expression (simple_identifier) @variable.parameter)
          (_ [
            (_primary_expression/simple_identifier) @variable.parameter
            (interpolated_identifier) @variable.parameter
            (directly_assignable_expression (simple_identifier) @variable.parameter)
            (_ [
              (_primary_expression/simple_identifier) @variable.parameter
              (interpolated_identifier) @variable.parameter
              (directly_assignable_expression (simple_identifier) @variable.parameter)
              (_ [
                (_primary_expression/simple_identifier) @variable.parameter
                (interpolated_identifier) @variable.parameter
                (directly_assignable_expression (simple_identifier) @variable.parameter)
                (_ [
                  (_primary_expression/simple_identifier) @variable.parameter
                  (interpolated_identifier) @variable.parameter
                  (directly_assignable_expression (simple_identifier) @variable.parameter)
                  (_ [
                    (_primary_expression/simple_identifier) @variable.parameter
                    (interpolated_identifier) @variable.parameter
                    (directly_assignable_expression (simple_identifier) @variable.parameter)
                    (_ [
                      (_primary_expression/simple_identifier) @variable.parameter
                      (interpolated_identifier) @variable.parameter
                      (directly_assignable_expression (simple_identifier) @variable.parameter)
                      (_ [
                        (_primary_expression/simple_identifier) @variable.parameter
                        (interpolated_identifier) @variable.parameter
                        (directly_assignable_expression (simple_identifier) @variable.parameter)
                      ]) @_path
                    ]) @_path
                  ]) @_path
                ]) @_path
              ]) @_path
            ]) @_path
          ]) @_path
        ]) @_path
      ]) @_path
    ]) @_path
  ] @_scope)))
 (#eq? @_name @variable.parameter)
 (#not-match? @_scope "\\b(?:val|var|fun|class|interface|object)\\s|\\b(?:for|catch)\\s*\\(")
 (#not-match? @_path "^\\s*(?:\\{[^{}]*->|(?:fun|class|interface|object|for|catch)\\b)"))

; Explicit and destructured lambda parameter references.
((lambda_literal
  (lambda_parameters [
    (variable_declaration (simple_identifier) @_name)
    (multi_variable_declaration (variable_declaration (simple_identifier) @_name))
  ])
  (statements [
    (_primary_expression/simple_identifier) @variable.parameter
    (interpolated_identifier) @variable.parameter
    (directly_assignable_expression (simple_identifier) @variable.parameter)
    (_ [
      (_primary_expression/simple_identifier) @variable.parameter
      (interpolated_identifier) @variable.parameter
      (directly_assignable_expression (simple_identifier) @variable.parameter)
      (_ [
        (_primary_expression/simple_identifier) @variable.parameter
        (interpolated_identifier) @variable.parameter
        (directly_assignable_expression (simple_identifier) @variable.parameter)
        (_ [
          (_primary_expression/simple_identifier) @variable.parameter
          (interpolated_identifier) @variable.parameter
          (directly_assignable_expression (simple_identifier) @variable.parameter)
          (_ [
            (_primary_expression/simple_identifier) @variable.parameter
            (interpolated_identifier) @variable.parameter
            (directly_assignable_expression (simple_identifier) @variable.parameter)
            (_ [
              (_primary_expression/simple_identifier) @variable.parameter
              (interpolated_identifier) @variable.parameter
              (directly_assignable_expression (simple_identifier) @variable.parameter)
              (_ [
                (_primary_expression/simple_identifier) @variable.parameter
                (interpolated_identifier) @variable.parameter
                (directly_assignable_expression (simple_identifier) @variable.parameter)
                (_ [
                  (_primary_expression/simple_identifier) @variable.parameter
                  (interpolated_identifier) @variable.parameter
                  (directly_assignable_expression (simple_identifier) @variable.parameter)
                  (_ [
                    (_primary_expression/simple_identifier) @variable.parameter
                    (interpolated_identifier) @variable.parameter
                    (directly_assignable_expression (simple_identifier) @variable.parameter)
                    (_ [
                      (_primary_expression/simple_identifier) @variable.parameter
                      (interpolated_identifier) @variable.parameter
                      (directly_assignable_expression (simple_identifier) @variable.parameter)
                      (_ [
                        (_primary_expression/simple_identifier) @variable.parameter
                        (interpolated_identifier) @variable.parameter
                        (directly_assignable_expression (simple_identifier) @variable.parameter)
                      ]) @_path
                    ]) @_path
                  ]) @_path
                ]) @_path
              ]) @_path
            ]) @_path
          ]) @_path
        ]) @_path
      ]) @_path
    ]) @_path
  ]) @_scope)
 (#eq? @_name @variable.parameter)
 (#not-match? @_scope "\\b(?:val|var|fun|class|interface|object)\\s|\\b(?:for|catch)\\s*\\(")
 (#not-match? @_path "^\\s*(?:\\{[^{}]*->|(?:fun|class|interface|object|for|catch)\\b)"))

; Implicit lambda parameters (no explicit parameter list).
((lambda_literal .
  (statements [
    (_primary_expression/simple_identifier) @variable.parameter
    (interpolated_identifier) @variable.parameter
    (directly_assignable_expression (simple_identifier) @variable.parameter)
    (_ [
      (_primary_expression/simple_identifier) @variable.parameter
      (interpolated_identifier) @variable.parameter
      (directly_assignable_expression (simple_identifier) @variable.parameter)
      (_ [
        (_primary_expression/simple_identifier) @variable.parameter
        (interpolated_identifier) @variable.parameter
        (directly_assignable_expression (simple_identifier) @variable.parameter)
        (_ [
          (_primary_expression/simple_identifier) @variable.parameter
          (interpolated_identifier) @variable.parameter
          (directly_assignable_expression (simple_identifier) @variable.parameter)
          (_ [
            (_primary_expression/simple_identifier) @variable.parameter
            (interpolated_identifier) @variable.parameter
            (directly_assignable_expression (simple_identifier) @variable.parameter)
            (_ [
              (_primary_expression/simple_identifier) @variable.parameter
              (interpolated_identifier) @variable.parameter
              (directly_assignable_expression (simple_identifier) @variable.parameter)
              (_ [
                (_primary_expression/simple_identifier) @variable.parameter
                (interpolated_identifier) @variable.parameter
                (directly_assignable_expression (simple_identifier) @variable.parameter)
                (_ [
                  (_primary_expression/simple_identifier) @variable.parameter
                  (interpolated_identifier) @variable.parameter
                  (directly_assignable_expression (simple_identifier) @variable.parameter)
                  (_ [
                    (_primary_expression/simple_identifier) @variable.parameter
                    (interpolated_identifier) @variable.parameter
                    (directly_assignable_expression (simple_identifier) @variable.parameter)
                    (_ [
                      (_primary_expression/simple_identifier) @variable.parameter
                      (interpolated_identifier) @variable.parameter
                      (directly_assignable_expression (simple_identifier) @variable.parameter)
                      (_ [
                        (_primary_expression/simple_identifier) @variable.parameter
                        (interpolated_identifier) @variable.parameter
                        (directly_assignable_expression (simple_identifier) @variable.parameter)
                      ]) @_path
                    ]) @_path
                  ]) @_path
                ]) @_path
              ]) @_path
            ]) @_path
          ]) @_path
        ]) @_path
      ]) @_path
    ]) @_path
  ]) @_scope) @_lambda
 (#eq? @variable.parameter "it")
 (#not-match? @_lambda "^\\{\\s*->")
 (#not-match? @_scope "\\b(?:val|var|fun|class|interface|object)\\s|\\b(?:for|catch)\\s*\\(")
 (#not-match? @_path "^\\s*(?:\\{[^{}]*->|(?:fun|class|interface|object|for|catch)\\b)"))

; Constructor properties in delegation arguments.
((class_declaration
  (primary_constructor (class_parameter (binding_pattern_kind) (simple_identifier) @_name))
  (delegation_specifier (_ [
    (_primary_expression/simple_identifier) @property
    (interpolated_identifier) @property
    (directly_assignable_expression (simple_identifier) @property)
    (_ [
      (_primary_expression/simple_identifier) @property
      (interpolated_identifier) @property
      (directly_assignable_expression (simple_identifier) @property)
      (_ [
        (_primary_expression/simple_identifier) @property
        (interpolated_identifier) @property
        (directly_assignable_expression (simple_identifier) @property)
        (_ [
          (_primary_expression/simple_identifier) @property
          (interpolated_identifier) @property
          (directly_assignable_expression (simple_identifier) @property)
          (_ [
            (_primary_expression/simple_identifier) @property
            (interpolated_identifier) @property
            (directly_assignable_expression (simple_identifier) @property)
            (_ [
              (_primary_expression/simple_identifier) @property
              (interpolated_identifier) @property
              (directly_assignable_expression (simple_identifier) @property)
              (_ [
                (_primary_expression/simple_identifier) @property
                (interpolated_identifier) @property
                (directly_assignable_expression (simple_identifier) @property)
                (_ [
                  (_primary_expression/simple_identifier) @property
                  (interpolated_identifier) @property
                  (directly_assignable_expression (simple_identifier) @property)
                ]) @_path
              ]) @_path
            ]) @_path
          ]) @_path
        ]) @_path
      ]) @_path
    ]) @_path
  ])) @_scope)
 (#eq? @_name @property)
 (#not-match? @_scope "\\b(?:val|var|fun|class|interface|object)\\s|\\b(?:for|catch)\\s*\\(")
 (#not-match? @_path "^\\s*(?:\\{[^{}]*->|(?:fun|class|interface|object|for|catch)\\b)"))

; Plain constructor parameters in delegation arguments.
((class_declaration
  (primary_constructor (class_parameter . (modifiers)? . (simple_identifier) @_name))
  (delegation_specifier (_ [
    (_primary_expression/simple_identifier) @variable.parameter
    (interpolated_identifier) @variable.parameter
    (directly_assignable_expression (simple_identifier) @variable.parameter)
    (_ [
      (_primary_expression/simple_identifier) @variable.parameter
      (interpolated_identifier) @variable.parameter
      (directly_assignable_expression (simple_identifier) @variable.parameter)
      (_ [
        (_primary_expression/simple_identifier) @variable.parameter
        (interpolated_identifier) @variable.parameter
        (directly_assignable_expression (simple_identifier) @variable.parameter)
        (_ [
          (_primary_expression/simple_identifier) @variable.parameter
          (interpolated_identifier) @variable.parameter
          (directly_assignable_expression (simple_identifier) @variable.parameter)
          (_ [
            (_primary_expression/simple_identifier) @variable.parameter
            (interpolated_identifier) @variable.parameter
            (directly_assignable_expression (simple_identifier) @variable.parameter)
            (_ [
              (_primary_expression/simple_identifier) @variable.parameter
              (interpolated_identifier) @variable.parameter
              (directly_assignable_expression (simple_identifier) @variable.parameter)
              (_ [
                (_primary_expression/simple_identifier) @variable.parameter
                (interpolated_identifier) @variable.parameter
                (directly_assignable_expression (simple_identifier) @variable.parameter)
                (_ [
                  (_primary_expression/simple_identifier) @variable.parameter
                  (interpolated_identifier) @variable.parameter
                  (directly_assignable_expression (simple_identifier) @variable.parameter)
                ]) @_path
              ]) @_path
            ]) @_path
          ]) @_path
        ]) @_path
      ]) @_path
    ]) @_path
  ])) @_scope)
 (#eq? @_name @variable.parameter)
 (#not-match? @_scope "\\b(?:val|var|fun|class|interface|object)\\s|\\b(?:for|catch)\\s*\\(")
 (#not-match? @_path "^\\s*(?:\\{[^{}]*->|(?:fun|class|interface|object|for|catch)\\b)"))

; Constructor properties in initializers and getter bodies.
((class_declaration
  (primary_constructor (class_parameter (binding_pattern_kind) (simple_identifier) @_name))
  (class_body [
    (anonymous_initializer (statements [
    (_primary_expression/simple_identifier) @property
    (interpolated_identifier) @property
    (directly_assignable_expression (simple_identifier) @property)
    (_ [
      (_primary_expression/simple_identifier) @property
      (interpolated_identifier) @property
      (directly_assignable_expression (simple_identifier) @property)
      (_ [
        (_primary_expression/simple_identifier) @property
        (interpolated_identifier) @property
        (directly_assignable_expression (simple_identifier) @property)
        (_ [
          (_primary_expression/simple_identifier) @property
          (interpolated_identifier) @property
          (directly_assignable_expression (simple_identifier) @property)
          (_ [
            (_primary_expression/simple_identifier) @property
            (interpolated_identifier) @property
            (directly_assignable_expression (simple_identifier) @property)
            (_ [
              (_primary_expression/simple_identifier) @property
              (interpolated_identifier) @property
              (directly_assignable_expression (simple_identifier) @property)
              (_ [
                (_primary_expression/simple_identifier) @property
                (interpolated_identifier) @property
                (directly_assignable_expression (simple_identifier) @property)
                (_ [
                  (_primary_expression/simple_identifier) @property
                  (interpolated_identifier) @property
                  (directly_assignable_expression (simple_identifier) @property)
                ]) @_path
              ]) @_path
            ]) @_path
          ]) @_path
        ]) @_path
      ]) @_path
    ]) @_path
  ])) @_scope
    (property_declaration (getter (function_body [
    (_primary_expression/simple_identifier) @property
    (interpolated_identifier) @property
    (directly_assignable_expression (simple_identifier) @property)
    (_ [
      (_primary_expression/simple_identifier) @property
      (interpolated_identifier) @property
      (directly_assignable_expression (simple_identifier) @property)
      (_ [
        (_primary_expression/simple_identifier) @property
        (interpolated_identifier) @property
        (directly_assignable_expression (simple_identifier) @property)
        (_ [
          (_primary_expression/simple_identifier) @property
          (interpolated_identifier) @property
          (directly_assignable_expression (simple_identifier) @property)
          (_ [
            (_primary_expression/simple_identifier) @property
            (interpolated_identifier) @property
            (directly_assignable_expression (simple_identifier) @property)
            (_ [
              (_primary_expression/simple_identifier) @property
              (interpolated_identifier) @property
              (directly_assignable_expression (simple_identifier) @property)
              (_ [
                (_primary_expression/simple_identifier) @property
                (interpolated_identifier) @property
                (directly_assignable_expression (simple_identifier) @property)
                (_ [
                  (_primary_expression/simple_identifier) @property
                  (interpolated_identifier) @property
                  (directly_assignable_expression (simple_identifier) @property)
                ]) @_path
              ]) @_path
            ]) @_path
          ]) @_path
        ]) @_path
      ]) @_path
    ]) @_path
  ]) @_scope))
  ]))
 (#eq? @_name @property)
 (#not-match? @_scope "\\b(?:val|var|fun|class|interface|object)\\s|\\b(?:for|catch)\\s*\\(")
 (#not-match? @_path "^\\s*(?:\\{[^{}]*->|(?:fun|class|interface|object|for|catch)\\b)"))

; Same-file extension receiver property, with no local or parameter shadow.
((source_file
  (class_declaration (type_identifier) @_class [(primary_constructor (class_parameter (binding_pattern_kind) (simple_identifier) @_name)) (class_body (property_declaration (variable_declaration (simple_identifier) @_name)))])
  (function_declaration
    receiver: (receiver_type (user_type . (type_identifier) @_receiver .))
    (function_value_parameters) @_params
    (function_body [
    (_primary_expression/simple_identifier) @property
    (interpolated_identifier) @property
    (directly_assignable_expression (simple_identifier) @property)
    (_ [
      (_primary_expression/simple_identifier) @property
      (interpolated_identifier) @property
      (directly_assignable_expression (simple_identifier) @property)
      (_ [
        (_primary_expression/simple_identifier) @property
        (interpolated_identifier) @property
        (directly_assignable_expression (simple_identifier) @property)
        (_ [
          (_primary_expression/simple_identifier) @property
          (interpolated_identifier) @property
          (directly_assignable_expression (simple_identifier) @property)
          (_ [
            (_primary_expression/simple_identifier) @property
            (interpolated_identifier) @property
            (directly_assignable_expression (simple_identifier) @property)
            (_ [
              (_primary_expression/simple_identifier) @property
              (interpolated_identifier) @property
              (directly_assignable_expression (simple_identifier) @property)
              (_ [
                (_primary_expression/simple_identifier) @property
                (interpolated_identifier) @property
                (directly_assignable_expression (simple_identifier) @property)
                (_ [
                  (_primary_expression/simple_identifier) @property
                  (interpolated_identifier) @property
                  (directly_assignable_expression (simple_identifier) @property)
                ]) @_path
              ]) @_path
            ]) @_path
          ]) @_path
        ]) @_path
      ]) @_path
    ]) @_path
  ]) @_scope))
 (#eq? @_class @_receiver)
 (#eq? @_name @property)
 (#match? @_params "^\\(\\s*\\)$")
 (#not-match? @_scope "\\b(?:val|var|fun|class|interface|object)\\s|\\b(?:for|catch)\\s*\\(")
 (#not-match? @_path "^\\s*(?:\\{[^{}]*->|(?:fun|class|interface|object|for|catch)\\b)"))

; Same-file extension receiver property, with no local or parameter shadow.
((source_file
  (function_declaration
    receiver: (receiver_type (user_type . (type_identifier) @_receiver .))
    (function_value_parameters) @_params
    (function_body [
    (_primary_expression/simple_identifier) @property
    (interpolated_identifier) @property
    (directly_assignable_expression (simple_identifier) @property)
    (_ [
      (_primary_expression/simple_identifier) @property
      (interpolated_identifier) @property
      (directly_assignable_expression (simple_identifier) @property)
      (_ [
        (_primary_expression/simple_identifier) @property
        (interpolated_identifier) @property
        (directly_assignable_expression (simple_identifier) @property)
        (_ [
          (_primary_expression/simple_identifier) @property
          (interpolated_identifier) @property
          (directly_assignable_expression (simple_identifier) @property)
          (_ [
            (_primary_expression/simple_identifier) @property
            (interpolated_identifier) @property
            (directly_assignable_expression (simple_identifier) @property)
            (_ [
              (_primary_expression/simple_identifier) @property
              (interpolated_identifier) @property
              (directly_assignable_expression (simple_identifier) @property)
              (_ [
                (_primary_expression/simple_identifier) @property
                (interpolated_identifier) @property
                (directly_assignable_expression (simple_identifier) @property)
                (_ [
                  (_primary_expression/simple_identifier) @property
                  (interpolated_identifier) @property
                  (directly_assignable_expression (simple_identifier) @property)
                ]) @_path
              ]) @_path
            ]) @_path
          ]) @_path
        ]) @_path
      ]) @_path
    ]) @_path
  ]) @_scope)
  (class_declaration (type_identifier) @_class [(primary_constructor (class_parameter (binding_pattern_kind) (simple_identifier) @_name)) (class_body (property_declaration (variable_declaration (simple_identifier) @_name)))]))
 (#eq? @_class @_receiver)
 (#eq? @_name @property)
 (#match? @_params "^\\(\\s*\\)$")
 (#not-match? @_scope "\\b(?:val|var|fun|class|interface|object)\\s|\\b(?:for|catch)\\s*\\(")
 (#not-match? @_path "^\\s*(?:\\{[^{}]*->|(?:fun|class|interface|object|for|catch)\\b)"))

; Same-file property declaration and its typed callable reference.
((source_file
  (class_declaration (type_identifier) @_class [(primary_constructor (class_parameter (binding_pattern_kind) (simple_identifier) @_name)) (class_body (property_declaration (variable_declaration (simple_identifier) @_name)))])
  [
    (callable_reference (type_identifier) @_receiver (simple_identifier) @property)
    (navigation_expression . (simple_identifier) @_receiver (navigation_suffix "::" (simple_identifier) @property))
    (_ [
      (callable_reference (type_identifier) @_receiver (simple_identifier) @property)
      (navigation_expression . (simple_identifier) @_receiver (navigation_suffix "::" (simple_identifier) @property))
      (_ [
        (callable_reference (type_identifier) @_receiver (simple_identifier) @property)
        (navigation_expression . (simple_identifier) @_receiver (navigation_suffix "::" (simple_identifier) @property))
        (_ [
          (callable_reference (type_identifier) @_receiver (simple_identifier) @property)
          (navigation_expression . (simple_identifier) @_receiver (navigation_suffix "::" (simple_identifier) @property))
          (_ [
            (callable_reference (type_identifier) @_receiver (simple_identifier) @property)
            (navigation_expression . (simple_identifier) @_receiver (navigation_suffix "::" (simple_identifier) @property))
            (_ [
              (callable_reference (type_identifier) @_receiver (simple_identifier) @property)
              (navigation_expression . (simple_identifier) @_receiver (navigation_suffix "::" (simple_identifier) @property))
              (_ [
                (callable_reference (type_identifier) @_receiver (simple_identifier) @property)
                (navigation_expression . (simple_identifier) @_receiver (navigation_suffix "::" (simple_identifier) @property))
                (_ [
                  (callable_reference (type_identifier) @_receiver (simple_identifier) @property)
                  (navigation_expression . (simple_identifier) @_receiver (navigation_suffix "::" (simple_identifier) @property))
                  (_ [
                    (callable_reference (type_identifier) @_receiver (simple_identifier) @property)
                    (navigation_expression . (simple_identifier) @_receiver (navigation_suffix "::" (simple_identifier) @property))
                    (_ [
                      (callable_reference (type_identifier) @_receiver (simple_identifier) @property)
                      (navigation_expression . (simple_identifier) @_receiver (navigation_suffix "::" (simple_identifier) @property))
                      (_ [
                        (callable_reference (type_identifier) @_receiver (simple_identifier) @property)
                        (navigation_expression . (simple_identifier) @_receiver (navigation_suffix "::" (simple_identifier) @property))
                      ]) @_path
                    ]) @_path
                  ]) @_path
                ]) @_path
              ]) @_path
            ]) @_path
          ]) @_path
        ]) @_path
      ]) @_path
    ]) @_path
  ])
 (#eq? @_class @_receiver)
 (#eq? @_name @property))

; Same-file property declaration and its typed callable reference.
((source_file
  [
    (callable_reference (type_identifier) @_receiver (simple_identifier) @property)
    (navigation_expression . (simple_identifier) @_receiver (navigation_suffix "::" (simple_identifier) @property))
    (_ [
      (callable_reference (type_identifier) @_receiver (simple_identifier) @property)
      (navigation_expression . (simple_identifier) @_receiver (navigation_suffix "::" (simple_identifier) @property))
      (_ [
        (callable_reference (type_identifier) @_receiver (simple_identifier) @property)
        (navigation_expression . (simple_identifier) @_receiver (navigation_suffix "::" (simple_identifier) @property))
        (_ [
          (callable_reference (type_identifier) @_receiver (simple_identifier) @property)
          (navigation_expression . (simple_identifier) @_receiver (navigation_suffix "::" (simple_identifier) @property))
          (_ [
            (callable_reference (type_identifier) @_receiver (simple_identifier) @property)
            (navigation_expression . (simple_identifier) @_receiver (navigation_suffix "::" (simple_identifier) @property))
            (_ [
              (callable_reference (type_identifier) @_receiver (simple_identifier) @property)
              (navigation_expression . (simple_identifier) @_receiver (navigation_suffix "::" (simple_identifier) @property))
              (_ [
                (callable_reference (type_identifier) @_receiver (simple_identifier) @property)
                (navigation_expression . (simple_identifier) @_receiver (navigation_suffix "::" (simple_identifier) @property))
                (_ [
                  (callable_reference (type_identifier) @_receiver (simple_identifier) @property)
                  (navigation_expression . (simple_identifier) @_receiver (navigation_suffix "::" (simple_identifier) @property))
                  (_ [
                    (callable_reference (type_identifier) @_receiver (simple_identifier) @property)
                    (navigation_expression . (simple_identifier) @_receiver (navigation_suffix "::" (simple_identifier) @property))
                    (_ [
                      (callable_reference (type_identifier) @_receiver (simple_identifier) @property)
                      (navigation_expression . (simple_identifier) @_receiver (navigation_suffix "::" (simple_identifier) @property))
                      (_ [
                        (callable_reference (type_identifier) @_receiver (simple_identifier) @property)
                        (navigation_expression . (simple_identifier) @_receiver (navigation_suffix "::" (simple_identifier) @property))
                      ]) @_path
                    ]) @_path
                  ]) @_path
                ]) @_path
              ]) @_path
            ]) @_path
          ]) @_path
        ]) @_path
      ]) @_path
    ]) @_path
  ]
  (class_declaration (type_identifier) @_class [(primary_constructor (class_parameter (binding_pattern_kind) (simple_identifier) @_name)) (class_body (property_declaration (variable_declaration (simple_identifier) @_name)))]))
 (#eq? @_class @_receiver)
 (#eq? @_name @property))

; Direct calls take precedence over binding reference colouring.
(call_expression . (simple_identifier) @function)
((call_expression . (simple_identifier) @constructor)
 (#match? @constructor "^[A-Z][A-Za-z0-9_]*[a-z][A-Za-z0-9_]*$"))
((call_expression . (simple_identifier) @function.builtin)
 (#any-of? @function.builtin "arrayOf" "arrayOfNulls" "byteArrayOf" "shortArrayOf" "intArrayOf" "longArrayOf" "ubyteArrayOf" "ushortArrayOf" "uintArrayOf" "ulongArrayOf" "floatArrayOf" "doubleArrayOf" "booleanArrayOf" "charArrayOf" "emptyArray" "mapOf" "setOf" "listOf" "emptyMap" "emptySet" "emptyList" "mutableMapOf" "mutableSetOf" "mutableListOf" "sequenceOf" "print" "println" "error" "TODO" "run" "runCatching" "repeat" "lazy" "lazyOf" "enumValues" "enumValueOf" "assert" "check" "checkNotNull" "require" "requireNotNull" "with" "synchronized"))
