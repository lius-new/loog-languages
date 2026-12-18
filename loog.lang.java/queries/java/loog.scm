; Loog supplement to the upstream tree-sitter-java highlights.scm, listed after it so
; these patterns win ties. Adds what it leaves out or gets wrong: package and import
; paths (modules and types), constructors, field accesses, annotation @, javadoc
; comments, super and var.

; Packages and imports: lower-case segments are modules, a capitalised last segment
; of an import is a type.
(package_declaration (identifier) @module)
(package_declaration (scoped_identifier name: (identifier) @module))
(package_declaration (scoped_identifier scope: (identifier) @module))
((scoped_identifier scope: (identifier) @module)
 (#match? @module "^[a-z]"))
((scoped_identifier scope: (scoped_identifier name: (identifier) @module))
 (#match? @module "^[a-z]"))
(import_declaration (scoped_identifier name: (identifier) @type
 (#match? @type "^[A-Z][A-Za-z0-9]*$")))
(import_declaration (scoped_identifier scope: (scoped_identifier name: (identifier) @type
 (#match? @type "^[A-Z][A-Za-z0-9]*$"))))

(import_declaration (scoped_identifier name: (identifier) @module) (asterisk))

; Records are types (upstream only names classes, interfaces and enums).
(record_declaration name: (identifier) @type)

; Constructors: declarations and `new T(...)`.
(constructor_declaration name: (identifier) @constructor)
(compact_constructor_declaration name: (identifier) @constructor)
(object_creation_expression type: (type_identifier) @constructor)
(object_creation_expression type: (generic_type (type_identifier) @constructor))
(object_creation_expression type: (scoped_type_identifier (type_identifier) @constructor))

; Fields accessed through an object.
(field_access field: (identifier) @property)
((field_access field: (identifier) @constant)
 (#match? @constant "^[A-Z][A-Z0-9_]+$"))

; super is a self reference like this.
(super) @variable.builtin

; `var` is an inferred type placeholder.
((type_identifier) @type.builtin
 (#eq? @type.builtin "var"))
"@interface" @keyword

; Annotations: the @ belongs to the annotation.
(annotation "@" @attribute)
(marker_annotation "@" @attribute)

; Javadoc comments.
((block_comment) @comment.documentation
 (#match? @comment.documentation "^/\\*\\*[^/]"))

; Parameters: methods, constructors, records, lambdas. Uses in the body are not marked:
; that needs scope analysis.
(formal_parameter name: (identifier) @variable.parameter)
(spread_parameter (variable_declarator name: (identifier) @variable.parameter))
(lambda_expression parameters: (identifier) @variable.parameter)
(inferred_parameters (identifier) @variable.parameter)

; A declaration of a field has the same role as its explicit accesses.
(field_declaration declarator: (variable_declarator name: (identifier) @property))
((field_declaration declarator: (variable_declarator name: (identifier) @constant))
 (#match? @constant "^_*[A-Z][A-Z0-9_]+$"))

; Record headers declare the component properties, while compact constructor
; parameters are implicit and ordinary formal parameters keep their own role.
(record_declaration parameters: (formal_parameters (formal_parameter name: (identifier) @property)))
(catch_formal_parameter name: (identifier) @variable.parameter)

; Annotation declarations and named annotation elements.
(annotation_type_declaration name: (identifier) @type)
(annotation_type_element_declaration name: (identifier) @function.method)
(element_value_pair key: (identifier) @property)

; Separate generic delimiters from relational operators and bounded wildcards
; from the standalone super reference.
(type_arguments ["<" ">"] @punctuation)
(type_parameters ["<" ">"] @punctuation)
(wildcard "?" @punctuation)
(wildcard (super) @keyword)
(void_type) @keyword

; Method references have a separator and a callable target rather than an
; ordinary variable access.
(method_reference "::" @operator (identifier) @function.method)
((method_reference (field_access object: (identifier) @_owner field: (identifier) @type))
 (#match? @_owner "^[A-Z]")
 (#match? @type "^[A-Z][A-Za-z0-9]*[a-z][A-Za-z0-9]*$"))
((import_declaration "static" (scoped_identifier name: (identifier) @function.method))
 (#match? @function.method "^[a-z]"))

; Common acronym types used as a method receiver are types, while capitalized
; values such as an enum case or Pattern field retain their constant role.
((method_invocation object: (identifier) @type)
 (#any-of? @type "URI" "URL" "UUID"))

(enhanced_for_statement ":" @operator)
(ternary_expression ":" @operator)
(labeled_statement (identifier) @tag)
(break_statement (identifier) @tag)
(continue_statement (identifier) @tag)

; Pattern.compile accepts a regex in its first string argument.
((method_invocation object: (identifier) @_pattern name: (identifier) @_compile
   arguments: (argument_list . (string_literal) @string.regex))
 (#eq? @_pattern "Pattern") (#eq? @_compile "compile"))

; Recovery: a truncated declaration still exposes its class and method header.
(ERROR ["class" "interface" "record" "enum"] . (identifier) @type)
(ERROR type: (_) name: (identifier) @function.method parameters: (formal_parameters))

; Contextual when is represented as an identifier outside switch guards by
; the local grammar patch, so ordinary identifier captures handle it.

; References to formal/implicit/catch/lambda parameters in their lexical bodies.
; Only the expression subtype identifier can refer to a parameter; a field or
; method name in the same expression is a different grammar symbol. Conservatively
; retain the ordinary role when a matched path crosses a possible nested type
; scope, without suppressing unrelated statements in the surrounding method.
((method_declaration
  parameters: (formal_parameters [
    (formal_parameter name: (identifier) @_parameter)
    (spread_parameter (variable_declarator name: (identifier) @_parameter))
  ])
  body: (block (_ [
      (primary_expression/identifier) @variable.parameter
      (assignment_expression left: (identifier) @variable.parameter)
      (_ [
        (primary_expression/identifier) @variable.parameter
        (assignment_expression left: (identifier) @variable.parameter)
        (_ [
          (primary_expression/identifier) @variable.parameter
          (assignment_expression left: (identifier) @variable.parameter)
          (_ [
            (primary_expression/identifier) @variable.parameter
            (assignment_expression left: (identifier) @variable.parameter)
            (_ [
              (primary_expression/identifier) @variable.parameter
              (assignment_expression left: (identifier) @variable.parameter)
              (_ [
                (primary_expression/identifier) @variable.parameter
                (assignment_expression left: (identifier) @variable.parameter)
                (_ [
                  (primary_expression/identifier) @variable.parameter
                  (assignment_expression left: (identifier) @variable.parameter)
                  (_ [
                    (primary_expression/identifier) @variable.parameter
                    (assignment_expression left: (identifier) @variable.parameter)
                    (_ [
                      (primary_expression/identifier) @variable.parameter
                      (assignment_expression left: (identifier) @variable.parameter)
                      (_ [
                        (primary_expression/identifier) @variable.parameter
                        (assignment_expression left: (identifier) @variable.parameter)
                        (_ [
                          (primary_expression/identifier) @variable.parameter
                          (assignment_expression left: (identifier) @variable.parameter)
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
    ]) @_path) @_body)
 (#eq? @_parameter @variable.parameter)
 (#not-match? @_path "\\b(?:class|interface|enum|record)\\b(?:\\s|/\\*[\\s\\S]*?\\*/|//[^\\r\\n]*\\r?\\n)+[A-Za-z_$]")
 (#not-match? @_path "\\bnew\\b[\\s\\S]*\\)[\\s\\S]*\\{"))

((constructor_declaration
  parameters: (formal_parameters [
    (formal_parameter name: (identifier) @_parameter)
    (spread_parameter (variable_declarator name: (identifier) @_parameter))
  ])
  body: (constructor_body (_ [
      (primary_expression/identifier) @variable.parameter
      (assignment_expression left: (identifier) @variable.parameter)
      (_ [
        (primary_expression/identifier) @variable.parameter
        (assignment_expression left: (identifier) @variable.parameter)
        (_ [
          (primary_expression/identifier) @variable.parameter
          (assignment_expression left: (identifier) @variable.parameter)
          (_ [
            (primary_expression/identifier) @variable.parameter
            (assignment_expression left: (identifier) @variable.parameter)
            (_ [
              (primary_expression/identifier) @variable.parameter
              (assignment_expression left: (identifier) @variable.parameter)
              (_ [
                (primary_expression/identifier) @variable.parameter
                (assignment_expression left: (identifier) @variable.parameter)
                (_ [
                  (primary_expression/identifier) @variable.parameter
                  (assignment_expression left: (identifier) @variable.parameter)
                  (_ [
                    (primary_expression/identifier) @variable.parameter
                    (assignment_expression left: (identifier) @variable.parameter)
                    (_ [
                      (primary_expression/identifier) @variable.parameter
                      (assignment_expression left: (identifier) @variable.parameter)
                      (_ [
                        (primary_expression/identifier) @variable.parameter
                        (assignment_expression left: (identifier) @variable.parameter)
                        (_ [
                          (primary_expression/identifier) @variable.parameter
                          (assignment_expression left: (identifier) @variable.parameter)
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
    ]) @_path) @_body)
 (#eq? @_parameter @variable.parameter)
 (#not-match? @_path "\\b(?:class|interface|enum|record)\\b(?:\\s|/\\*[\\s\\S]*?\\*/|//[^\\r\\n]*\\r?\\n)+[A-Za-z_$]")
 (#not-match? @_path "\\bnew\\b[\\s\\S]*\\)[\\s\\S]*\\{"))

((record_declaration
  parameters: (formal_parameters [
    (formal_parameter name: (identifier) @_parameter)
    (spread_parameter (variable_declarator name: (identifier) @_parameter))
  ])
  body: (class_body (compact_constructor_declaration body: (block (_ [
      (primary_expression/identifier) @variable.parameter
      (assignment_expression left: (identifier) @variable.parameter)
      (_ [
        (primary_expression/identifier) @variable.parameter
        (assignment_expression left: (identifier) @variable.parameter)
        (_ [
          (primary_expression/identifier) @variable.parameter
          (assignment_expression left: (identifier) @variable.parameter)
          (_ [
            (primary_expression/identifier) @variable.parameter
            (assignment_expression left: (identifier) @variable.parameter)
            (_ [
              (primary_expression/identifier) @variable.parameter
              (assignment_expression left: (identifier) @variable.parameter)
              (_ [
                (primary_expression/identifier) @variable.parameter
                (assignment_expression left: (identifier) @variable.parameter)
                (_ [
                  (primary_expression/identifier) @variable.parameter
                  (assignment_expression left: (identifier) @variable.parameter)
                  (_ [
                    (primary_expression/identifier) @variable.parameter
                    (assignment_expression left: (identifier) @variable.parameter)
                    (_ [
                      (primary_expression/identifier) @variable.parameter
                      (assignment_expression left: (identifier) @variable.parameter)
                      (_ [
                        (primary_expression/identifier) @variable.parameter
                        (assignment_expression left: (identifier) @variable.parameter)
                        (_ [
                          (primary_expression/identifier) @variable.parameter
                          (assignment_expression left: (identifier) @variable.parameter)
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
    ]) @_path) @_body)))
 (#eq? @_parameter @variable.parameter)
 (#not-match? @_path "\\b(?:class|interface|enum|record)\\b(?:\\s|/\\*[\\s\\S]*?\\*/|//[^\\r\\n]*\\r?\\n)+[A-Za-z_$]")
 (#not-match? @_path "\\bnew\\b[\\s\\S]*\\)[\\s\\S]*\\{"))

((catch_clause
  (catch_formal_parameter name: (identifier) @_parameter)
  body: (block (_ [
      (primary_expression/identifier) @variable.parameter
      (assignment_expression left: (identifier) @variable.parameter)
      (_ [
        (primary_expression/identifier) @variable.parameter
        (assignment_expression left: (identifier) @variable.parameter)
        (_ [
          (primary_expression/identifier) @variable.parameter
          (assignment_expression left: (identifier) @variable.parameter)
          (_ [
            (primary_expression/identifier) @variable.parameter
            (assignment_expression left: (identifier) @variable.parameter)
            (_ [
              (primary_expression/identifier) @variable.parameter
              (assignment_expression left: (identifier) @variable.parameter)
              (_ [
                (primary_expression/identifier) @variable.parameter
                (assignment_expression left: (identifier) @variable.parameter)
                (_ [
                  (primary_expression/identifier) @variable.parameter
                  (assignment_expression left: (identifier) @variable.parameter)
                  (_ [
                    (primary_expression/identifier) @variable.parameter
                    (assignment_expression left: (identifier) @variable.parameter)
                    (_ [
                      (primary_expression/identifier) @variable.parameter
                      (assignment_expression left: (identifier) @variable.parameter)
                      (_ [
                        (primary_expression/identifier) @variable.parameter
                        (assignment_expression left: (identifier) @variable.parameter)
                        (_ [
                          (primary_expression/identifier) @variable.parameter
                          (assignment_expression left: (identifier) @variable.parameter)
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
    ]) @_path) @_body)
 (#eq? @_parameter @variable.parameter)
 (#not-match? @_path "\\b(?:class|interface|enum|record)\\b(?:\\s|/\\*[\\s\\S]*?\\*/|//[^\\r\\n]*\\r?\\n)+[A-Za-z_$]")
 (#not-match? @_path "\\bnew\\b[\\s\\S]*\\)[\\s\\S]*\\{"))

((lambda_expression
  parameters: [
    (identifier) @_parameter
    (inferred_parameters (identifier) @_parameter)
    (formal_parameters [
    (formal_parameter name: (identifier) @_parameter)
    (spread_parameter (variable_declarator name: (identifier) @_parameter))
  ])
  ]
  body: [
      (primary_expression/identifier) @variable.parameter
      (assignment_expression left: (identifier) @variable.parameter)
      (_ [
        (primary_expression/identifier) @variable.parameter
        (assignment_expression left: (identifier) @variable.parameter)
        (_ [
          (primary_expression/identifier) @variable.parameter
          (assignment_expression left: (identifier) @variable.parameter)
          (_ [
            (primary_expression/identifier) @variable.parameter
            (assignment_expression left: (identifier) @variable.parameter)
            (_ [
              (primary_expression/identifier) @variable.parameter
              (assignment_expression left: (identifier) @variable.parameter)
              (_ [
                (primary_expression/identifier) @variable.parameter
                (assignment_expression left: (identifier) @variable.parameter)
                (_ [
                  (primary_expression/identifier) @variable.parameter
                  (assignment_expression left: (identifier) @variable.parameter)
                  (_ [
                    (primary_expression/identifier) @variable.parameter
                    (assignment_expression left: (identifier) @variable.parameter)
                    (_ [
                      (primary_expression/identifier) @variable.parameter
                      (assignment_expression left: (identifier) @variable.parameter)
                      (_ [
                        (primary_expression/identifier) @variable.parameter
                        (assignment_expression left: (identifier) @variable.parameter)
                        (_ [
                          (primary_expression/identifier) @variable.parameter
                          (assignment_expression left: (identifier) @variable.parameter)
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
    ] @_body)
 (#eq? @_parameter @variable.parameter)
 (#not-match? @_path "\\b(?:class|interface|enum|record)\\b(?:\\s|/\\*[\\s\\S]*?\\*/|//[^\\r\\n]*\\r?\\n)+[A-Za-z_$]")
 (#not-match? @_path "\\bnew\\b[\\s\\S]*\\)[\\s\\S]*\\{"))
