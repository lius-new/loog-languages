; Refine the upstream JavaScript and JSX captures into declaration, binding,
; property, call and operator roles.

; Ordinary shorthand expressions and destructuring bindings are variables.
(shorthand_property_identifier) @variable
(shorthand_property_identifier_pattern) @variable
(([(shorthand_property_identifier) (shorthand_property_identifier_pattern)] @constant)
 (#match? @constant "^[A-Z_][A-Z0-9_]+$"))

; Documentation, shebang, regex delimiters and escapes.
((comment) @comment.documentation (#match? @comment.documentation "^/\\*\\*"))
(hash_bang_line) @comment
(regex) @string.regex
(regex "/" @string.regex)
(escape_sequence) @string.escape

; Member access, optional access, spread/rest and conditional separators.
"." @operator
(optional_chain) @operator
"..." @operator
(ternary_expression ":" @operator)
["typeof" "instanceof" "in" "delete" "void"] @operator

; Capitalized names are conventionally types. Actual constructor invocation,
; callable declarations and JSX tags override this name heuristic below.
((identifier) @type (#match? @type "^[A-Z][A-Za-z0-9_]*[a-z][A-Za-z0-9_]*$"))
(class_declaration name: (identifier) @type)
(class_heritage (identifier) @type)
((identifier) @type.builtin
 (#any-of? @type.builtin "Array" "ArrayBuffer" "BigInt" "Boolean" "CustomEvent" "Date"
  "Error" "EvalError" "Event" "EventTarget" "AbortController" "AbortSignal" "Function"
  "Map" "Number" "Object" "Promise" "RangeError" "ReferenceError" "RegExp" "Set"
  "String" "Symbol" "SyntaxError" "TypeError" "URIError" "URL" "URLSearchParams"
  "WeakMap" "WeakSet" "Uint8Array" "Int32Array" "Float32Array" "Float64Array"))
((identifier) @variable.builtin
 (#any-of? @variable.builtin "arguments" "module" "exports" "console" "window" "document"
  "globalThis" "navigator" "process" "crypto" "Math" "JSON" "Reflect" "Intl" "Atomics"))

; Module bindings and imported API declarations.
(import_clause (identifier) @module)
(namespace_import (identifier) @module)
((import_statement
   (import_clause (identifier) @type)
   source: (string) @_source)
 (#match? @_source "^['\"](?:node:)?events['\"]$"))
((import_statement
   (import_clause (named_imports (import_specifier name: (identifier) @function)))
   source: (string) @_source)
 (#match? @_source "^['\"]react['\"]$")
 (#match? @function "^use[A-Z]"))
((import_statement
   (import_clause (named_imports (import_specifier name: (identifier) @function)))
   source: (string) @_source)
 (#match? @_source "^['\"](?:node:)?events['\"]$")
 (#any-of? @function "once" "on" "getEventListeners" "setMaxListeners"))
((import_statement
   (import_clause (named_imports (import_specifier name: (identifier) @module)))
   source: (string) @_source)
 (#match? @_source "^['\"](?:node:)?fs['\"]$")
 (#eq? @module "promises"))
((import_statement
   (import_clause (named_imports (import_specifier name: (identifier) @_namespace alias: (identifier) @module)))
   source: (string) @_source)
 (#match? @_source "^['\"](?:node:)?fs['\"]$")
 (#eq? @_namespace "promises"))

; Ordinary named calls, declarations and bindings to function-valued expressions.
(function_declaration name: (identifier) @function)
(function_expression name: (identifier) @function)
(generator_function_declaration name: (identifier) @function)
(generator_function name: (identifier) @function)
(variable_declarator name: (identifier) @function value: [(function_expression) (arrow_function) (generator_function)])
((variable_declarator name: (identifier) @function
   value: (call_expression function: (identifier) @_hook))
 (#eq? @_hook "useCallback"))
(assignment_expression left: (identifier) @function right: [(function_expression) (arrow_function) (generator_function)])
(call_expression function: (identifier) @function)
((call_expression function: (identifier) @function.builtin)
 (#any-of? @function.builtin "require" "structuredClone" "setTimeout" "clearTimeout" "setInterval"
  "clearInterval" "queueMicrotask" "fetch" "parseInt" "parseFloat" "isNaN" "isFinite"
  "encodeURI" "decodeURI" "encodeURIComponent" "decodeURIComponent" "Symbol" "Number" "String"
  "Boolean" "BigInt" "Object" "Array" "Date" "Error" "RegExp"))
(new_expression constructor: (identifier) @constructor)

; Private methods are calls/declarations, while private fields are properties.
(private_property_identifier) @property
(method_definition name: [(property_identifier) (private_property_identifier)] @function.method)
(call_expression function: (member_expression property: [(property_identifier) (private_property_identifier)] @function.method))
((class_body member: (method_definition name: (property_identifier) @constructor))
 (#eq? @constructor "constructor"))
(method_definition "get" name: [(property_identifier) (private_property_identifier)] @property)
(method_definition "set" name: [(property_identifier) (private_property_identifier)] @property)

; Both intrinsic and component JSX names appear in the markup tag role.
(jsx_opening_element name: (identifier) @tag)
(jsx_closing_element name: (identifier) @tag)
(jsx_self_closing_element name: (identifier) @tag)

; Top-level export object shorthand references declarations in the same program.
((program
   [(class_declaration name: (identifier) @_class)
    (export_statement declaration: (class_declaration name: (identifier) @_class))]
   (export_statement value: (object (shorthand_property_identifier) @type)))
 (#eq? @_class @type))
((program
   [(function_declaration name: (identifier) @_fn)
    (export_statement declaration: (function_declaration name: (identifier) @_fn))
    (lexical_declaration (variable_declarator name: (identifier) @_fn value: [(function_expression) (arrow_function) (generator_function)]))]
   (export_statement value: (object (shorthand_property_identifier) @function)))
 (#eq? @_fn @function))

; Formal parameter bindings, defaults, rest, destructuring and catches.
(formal_parameters (identifier) @variable.parameter)
(formal_parameters (assignment_pattern left: (identifier) @variable.parameter))
(formal_parameters (rest_pattern (identifier) @variable.parameter))
(formal_parameters (object_pattern (shorthand_property_identifier_pattern) @variable.parameter))
(formal_parameters (object_pattern (object_assignment_pattern left: (shorthand_property_identifier_pattern) @variable.parameter)))
(formal_parameters (object_pattern (pair_pattern value: (identifier) @variable.parameter)))
(formal_parameters (object_pattern (rest_pattern (identifier) @variable.parameter)))
(formal_parameters (array_pattern (identifier) @variable.parameter))
(arrow_function parameter: (identifier) @variable.parameter)
(formal_parameters (assignment_pattern left: (object_pattern (shorthand_property_identifier_pattern) @variable.parameter)))
(formal_parameters (assignment_pattern left: (object_pattern (object_assignment_pattern left: (shorthand_property_identifier_pattern) @variable.parameter))))
(formal_parameters (assignment_pattern left: (object_pattern (pair_pattern value: (identifier) @variable.parameter))))
(formal_parameters (assignment_pattern left: (array_pattern (identifier) @variable.parameter)))
(catch_clause parameter: (identifier) @variable.parameter)
(catch_clause parameter: (array_pattern (identifier) @variable.parameter))
(catch_clause parameter: (object_pattern (shorthand_property_identifier_pattern) @variable.parameter))

; Match references only in direct expression positions of a parameter's own
; function, arrow body or catch block. Nested scopes remain the ordinary
; variable role unless their binding is independently identified.

((arrow_function
  parameter: (identifier) @_parameter
  body: [
    (identifier) @variable.parameter
    (member_expression object: (identifier) @variable.parameter)
    (call_expression (arguments (identifier) @variable.parameter))
    (call_expression (member_expression object: (identifier) @variable.parameter))
    (binary_expression (identifier) @variable.parameter)
    (binary_expression (member_expression object: (identifier) @variable.parameter))
    (binary_expression (binary_expression (member_expression object: (identifier) @variable.parameter)))
    (binary_expression (binary_expression (parenthesized_expression (binary_expression (member_expression object: (identifier) @variable.parameter)))))
    (parenthesized_expression (object (spread_element (identifier) @variable.parameter)))
    (template_string (template_substitution (identifier) @variable.parameter))
    (template_string (template_substitution (binary_expression (identifier) @variable.parameter)))
    (jsx_element (jsx_expression (identifier) @variable.parameter))
    (jsx_element (jsx_opening_element (jsx_attribute (jsx_expression (identifier) @variable.parameter))))
    (parenthesized_expression (jsx_self_closing_element (jsx_attribute (jsx_expression (member_expression object: (identifier) @variable.parameter)))))
    (parenthesized_expression (jsx_self_closing_element (jsx_expression (spread_element (object (shorthand_property_identifier) @variable.parameter)))))
    (parenthesized_expression (jsx_self_closing_element (jsx_attribute (jsx_expression (binary_expression (member_expression object: (identifier) @variable.parameter))))))
    (subscript_expression (identifier) @variable.parameter)
  ])
 (#eq? @_parameter @variable.parameter))

((arrow_function
  parameters: (formal_parameters [
    (identifier) @_parameter
    (rest_pattern (identifier) @_parameter)
    (array_pattern (identifier) @_parameter)
    (object_pattern (shorthand_property_identifier_pattern) @_parameter)
  ])
  body: [
    (identifier) @variable.parameter
    (member_expression object: (identifier) @variable.parameter)
    (call_expression (arguments (identifier) @variable.parameter))
    (call_expression (arguments (member_expression object: (identifier) @variable.parameter)))
    (call_expression (member_expression object: (identifier) @variable.parameter))
    (binary_expression (identifier) @variable.parameter)
    (binary_expression (member_expression object: (identifier) @variable.parameter))
    (binary_expression (binary_expression (member_expression object: (identifier) @variable.parameter)))
    (parenthesized_expression (object (spread_element (identifier) @variable.parameter)))
    (parenthesized_expression (jsx_element (jsx_opening_element (jsx_attribute (jsx_expression (identifier) @variable.parameter)))))
    (template_string (template_substitution (identifier) @variable.parameter))
    (template_string (template_substitution (binary_expression (identifier) @variable.parameter)))
  ])
 (#eq? @_parameter @variable.parameter))

((_ parameters: (formal_parameters [
    (identifier) @_parameter
    (assignment_pattern left: (identifier) @_parameter)
    (rest_pattern (identifier) @_parameter)
    (array_pattern (identifier) @_parameter)
    (object_pattern (shorthand_property_identifier_pattern) @_parameter)
    (object_pattern (object_assignment_pattern left: (shorthand_property_identifier_pattern) @_parameter))
    (assignment_pattern left: (object_pattern (shorthand_property_identifier_pattern) @_parameter))
    (assignment_pattern left: (object_pattern (object_assignment_pattern left: (shorthand_property_identifier_pattern) @_parameter)))
  ])
  body: (statement_block [
    (return_statement (identifier) @variable.parameter)
    (expression_statement (assignment_expression right: (identifier) @variable.parameter))
    (expression_statement (assignment_expression right: (binary_expression (identifier) @variable.parameter)))
    (expression_statement (assignment_expression right: (call_expression (arguments (binary_expression (identifier) @variable.parameter)))))
    (expression_statement (assignment_expression right: (object (spread_element (identifier) @variable.parameter))))
    (_ (call_expression (arguments (identifier) @variable.parameter)))
    (_ (call_expression (arguments (member_expression object: (identifier) @variable.parameter))))
    (_ (call_expression (arguments (call_expression (arguments (identifier) @variable.parameter)))))
    (_ (call_expression (member_expression object: (identifier) @variable.parameter)))
    (_ (call_expression (arguments (object (shorthand_property_identifier) @variable.parameter))))
    (_ (call_expression (arguments (new_expression (arguments (identifier) @variable.parameter)))))
    (_ (call_expression (arguments (new_expression (arguments (object (shorthand_property_identifier) @variable.parameter))))))
    (lexical_declaration (variable_declarator value: (identifier) @variable.parameter))
    (lexical_declaration (variable_declarator value: (call_expression (arguments (identifier) @variable.parameter))))
    (lexical_declaration (variable_declarator value: (call_expression (member_expression object: (identifier) @variable.parameter))))
    (lexical_declaration (variable_declarator value: (call_expression (arguments (call_expression (member_expression object: (identifier) @variable.parameter))))))
    (lexical_declaration (variable_declarator value: (object (shorthand_property_identifier) @variable.parameter)))
    (lexical_declaration (variable_declarator value: (ternary_expression (identifier) @variable.parameter)))
    (lexical_declaration (variable_declarator value: (ternary_expression (call_expression (arguments (identifier) @variable.parameter)))))
    (lexical_declaration (variable_declarator value: (binary_expression (call_expression (member_expression object: (identifier) @variable.parameter)))))
    (lexical_declaration (variable_declarator value: (binary_expression (call_expression (arguments (member_expression object: (identifier) @variable.parameter))))))
    (if_statement condition: (parenthesized_expression (binary_expression (identifier) @variable.parameter)))
    (if_statement condition: (parenthesized_expression (binary_expression (member_expression object: (identifier) @variable.parameter))))
    (if_statement condition: (parenthesized_expression (binary_expression (binary_expression (member_expression object: (identifier) @variable.parameter)))))
    (return_statement (parenthesized_expression (jsx_element (jsx_expression (binary_expression (identifier) @variable.parameter)))))
    (return_statement (parenthesized_expression (jsx_element (jsx_opening_element (jsx_attribute (jsx_expression (ternary_expression (identifier) @variable.parameter)))))))
    (return_statement (parenthesized_expression (jsx_element (jsx_opening_element (jsx_attribute (jsx_expression (template_string (template_substitution (ternary_expression (identifier) @variable.parameter)))))))))
  ]))
 (#eq? @_parameter @variable.parameter))

((_ parameter: (identifier) @_parameter
  body: (statement_block [
    (return_statement (identifier) @variable.parameter)
    (expression_statement (assignment_expression right: (identifier) @variable.parameter))
    (expression_statement (assignment_expression right: (ternary_expression (member_expression object: (identifier) @variable.parameter))))
    (expression_statement (assignment_expression right: (ternary_expression (binary_expression (identifier) @variable.parameter))))
    (expression_statement (assignment_expression right: (ternary_expression (call_expression (arguments (identifier) @variable.parameter)))))
    (_ (call_expression (arguments (identifier) @variable.parameter)))
    (_ (call_expression (arguments (member_expression object: (identifier) @variable.parameter))))
    (_ (call_expression (arguments (object (shorthand_property_identifier) @variable.parameter))))
    (_ (call_expression (member_expression object: (identifier) @variable.parameter)))
    (if_statement condition: (parenthesized_expression (binary_expression (member_expression object: (identifier) @variable.parameter))))
    (if_statement condition: (parenthesized_expression (binary_expression (binary_expression (member_expression object: (identifier) @variable.parameter)))))
    (throw_statement (new_expression (arguments (object (pair value: (identifier) @variable.parameter)))))
    (throw_statement (new_expression (arguments (template_string (template_substitution (member_expression object: (identifier) @variable.parameter))))))
  ]))
 (#eq? @_parameter @variable.parameter))

; The declaration and callback reference are siblings in a containing block.
((statement_block
   (function_declaration name: (identifier) @_declared_function)
   (expression_statement (call_expression arguments: (arguments (identifier) @function))))
 (#eq? @_declared_function @function))
((statement_block
   (function_declaration name: (identifier) @_declared_function)
   (return_statement (arrow_function parameters: (formal_parameters) @_empty
      body: (call_expression arguments: (arguments (identifier) @function)))))
 (#eq? @_empty "()")
 (#eq? @_declared_function @function))
((statement_block
   (lexical_declaration (variable_declarator name: (identifier) @_declared_function
     value: (call_expression function: (identifier) @_hook)))
   (expression_statement (call_expression arguments: (arguments (array (identifier) @function)))))
 (#eq? @_hook "useCallback")
 (#eq? @_declared_function @function))

