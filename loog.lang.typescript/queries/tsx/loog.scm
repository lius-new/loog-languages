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

; Member access, optional access, expansion/rest and conditional operators
; follow the JavaScript role convention. Angle brackets and optional markers
; in type syntax are structural punctuation.
["." "..." (optional_chain)] @operator
(ternary_expression ["?" ":"] @operator)
(conditional_type ["?" ":"] @operator)
(binary_expression operator: ["in" "instanceof"] @operator)
(unary_expression operator: ["typeof" "delete" "void"] @operator)
(type_query "typeof" @operator)
(type_parameters ["<" ">"] @punctuation)
(type_arguments ["<" ">"] @punctuation)
(property_signature "?" @punctuation)
(public_field_definition "?" @punctuation)
(optional_parameter "?" @punctuation)
(optional_type "?" @punctuation)
(method_signature "?" @punctuation)
(opting_type_annotation "?:" @punctuation)
(adding_type_annotation "+?:" @punctuation)
(omitting_type_annotation "-?:" @punctuation)

; Template literal types have the same visible boundaries as JS templates.
(template_literal_type ["`" (string_fragment)] @string)
(template_type ["${" "}"] @punctuation)
((predefined_type "unique symbol" @keyword)
 (#eq? @keyword "unique"))
(escape_sequence) @string.escape

; Ordinary shorthand values and destructuring bindings.
([
  (shorthand_property_identifier)
  (shorthand_property_identifier_pattern)
 ] @variable
 (#not-match? @variable "^[A-Z][A-Z\\d_]+$"))
(pair key: (property_identifier) @property)
(method_definition ["get" "set"] name: (property_identifier) @property)
((method_definition name: (property_identifier) @constructor)
 (#eq? @constructor "constructor"))
(method_definition name: (private_property_identifier) @function.method)
(call_expression function: (member_expression property: (private_property_identifier) @function.method))
(new_expression constructor: (identifier) @constructor)
(new_expression constructor: (member_expression property: (property_identifier) @constructor))

; ECMAScript / TypeScript standard utility types and widely used DOM types.
((type_identifier) @type.builtin
 (#any-of? @type.builtin "Array" "ReadonlyArray" "ArrayBuffer" "SharedArrayBuffer"
   "BigInt" "Boolean" "Date" "DataView" "Error" "EvalError" "Function" "Map"
   "Number" "Object" "Promise" "PromiseLike" "Proxy" "RangeError" "ReferenceError"
   "RegExp" "Set" "String" "Symbol" "SyntaxError" "TypeError" "URIError"
   "WeakMap" "WeakSet" "WeakRef" "Iterable" "Iterator" "IterableIterator"
   "AsyncIterable" "AsyncIterator" "Generator" "AsyncGenerator"
   "Awaited" "Partial" "Required" "Readonly" "Pick" "Record" "Exclude" "Extract"
   "Omit" "NonNullable" "Parameters" "ConstructorParameters" "ReturnType"
   "InstanceType" "Uppercase" "Lowercase" "Capitalize" "Uncapitalize"
   "ThisParameterType" "OmitThisParameter" "ThisType" "NoInfer"
   "PropertyKey" "MethodDecorator" "ClassDecorator" "PropertyDecorator" "ParameterDecorator"
   "AbortSignal" "AbortController" "EventTarget" "CustomEvent"
   "Element" "HTMLElement" "Document" "NodeList" "Window" "URL" "URLSearchParams"))
((member_expression object: (identifier) @type.builtin)
 (#any-of? @type.builtin "Array" "ArrayBuffer" "BigInt" "Boolean" "Date" "DataView"
  "Error" "Function" "Map" "Number" "Object" "Promise" "Proxy" "Reflect"
  "RegExp" "Set" "String" "Symbol" "WeakMap" "WeakSet" "URL"))
((binary_expression operator: "instanceof" right: (identifier) @type.builtin)
 (#any-of? @type.builtin "Array" "ArrayBuffer" "Date" "Error" "Function" "Map"
  "Promise" "RangeError" "ReferenceError" "RegExp" "Set" "TypeError" "SyntaxError"
  "URIError" "WeakMap" "WeakSet" "AbortSignal" "AbortController" "Event" "EventTarget"
  "Element" "HTMLElement" "URL"))
((call_expression function: (identifier) @function.builtin)
 (#any-of? @function.builtin "Array" "BigInt" "Boolean" "Number" "Object" "String"
   "Symbol" "atob" "btoa" "clearInterval" "clearTimeout" "decodeURI"
   "decodeURIComponent" "encodeURI" "encodeURIComponent" "eval" "fetch" "isFinite"
   "isNaN" "parseFloat" "parseInt" "queueMicrotask" "setInterval" "setTimeout"
   "structuredClone"))
((identifier) @variable.builtin
 (#any-of? @variable.builtin "Math" "JSON" "document" "console" "window" "process"))

; Namespace imports, qualified type names and known callable imports.
(namespace_import (identifier) @module)
(nested_type_identifier module: (identifier) @module)
((import_statement (import_clause (identifier) @module) source: (string) @_module)
 (#match? @_module "^['\"]react['\"]$"))
((import_statement
  (import_clause (named_imports (import_specifier name: (identifier) @function)))
  source: (string) @_module)
 (#match? @_module "^['\"]react['\"]$")
 (#any-of? @function "useEffect" "useMemo" "useReducer" "useState" "useCallback" "useRef"
   "useLayoutEffect" "useContext" "useId" "useImperativeHandle" "useSyncExternalStore"
   "useTransition" "useDeferredValue" "createContext" "createElement" "forwardRef" "memo"))
((import_statement
  (import_clause (named_imports (import_specifier name: (identifier) @function)))
  source: (string) @_module)
 (#match? @_module "^['\"]@nestjs/common['\"]$")
 (#any-of? @function "Injectable" "Inject" "Controller" "Module" "Global" "UseGuards"
   "Get" "Post" "Patch" "Put" "Delete" "Param" "Query" "Body"))
((member_expression object: (identifier) @module)
 (#any-of? @module "React" "crypto"))

; Enum member accesses whose receiver matches an enum declared in this scope.
((enum_declaration
  name: (identifier) @_enum
  body: (enum_body (enum_assignment value: [
    (member_expression object: (identifier) @_receiver property: (property_identifier) @constant)
    (binary_expression (member_expression object: (identifier) @_receiver property: (property_identifier) @constant))
  ])))
 (#eq? @_enum @_receiver))
((program
  [(enum_declaration name: (identifier) @_enum)
   (export_statement declaration: (enum_declaration name: (identifier) @_enum))]
  [(function_declaration parameters: (formal_parameters (required_parameter
      value: (member_expression object: (identifier) @_receiver property: (property_identifier) @constant))))
   (export_statement declaration: (function_declaration parameters: (formal_parameters (required_parameter
      value: (member_expression object: (identifier) @_receiver property: (property_identifier) @constant)))))])
 (#eq? @_enum @_receiver))
((program
  [(enum_declaration name: (identifier) @_enum)
   (export_statement declaration: (enum_declaration name: (identifier) @_enum))]
  [(class_declaration body: (class_body (decorator (call_expression (arguments
      (member_expression object: (identifier) @_receiver property: (property_identifier) @constant))))))
   (export_statement declaration: (class_declaration body: (class_body (decorator (call_expression (arguments
      (member_expression object: (identifier) @_receiver property: (property_identifier) @constant)))))))])
 (#eq? @_enum @_receiver))

; Keep the annotation delimiter distinct from its decorated identifier.
(decorator "@" @punctuation)
(decorator (identifier) @attribute)
(decorator (call_expression function: (identifier) @attribute))

; Incomplete function declarations should retain their declared name.
(ERROR "function" . (identifier) @function)

; Formal binding patterns including explicit this and catch bindings.
(required_parameter pattern: (this) @variable.parameter)
(required_parameter pattern: (identifier) @variable.parameter)
(optional_parameter pattern: (identifier) @variable.parameter)
(required_parameter pattern: (rest_pattern (identifier) @variable.parameter))
(required_parameter pattern: (object_pattern (shorthand_property_identifier_pattern) @variable.parameter))
(required_parameter pattern: (object_pattern (pair_pattern value: (identifier) @variable.parameter)))
(required_parameter pattern: (object_pattern (object_assignment_pattern left: (shorthand_property_identifier_pattern) @variable.parameter)))
(required_parameter pattern: (array_pattern (identifier) @variable.parameter))
(arrow_function parameter: (identifier) @variable.parameter)
(catch_clause parameter: (identifier) @variable.parameter)

; A predicate's named binding and an index signature's key are parameter roles.
(type_predicate name: (identifier) @variable.parameter)
(index_signature name: (identifier) @variable.parameter)

; React's useReducer accepts a callable first argument.
((call_expression function: (identifier) @_hook arguments: (arguments . (identifier) @function))
 (#eq? @_hook "useReducer"))

; Match only direct uses with their own declared parameter.
((arrow_function parameter: (identifier) @_parameter
  body: [
    (identifier) @variable.parameter
    (member_expression object: (identifier) @variable.parameter)
    (call_expression (arguments (identifier) @variable.parameter))
    (call_expression (arguments (member_expression object: (identifier) @variable.parameter)))
  ])
 (#eq? @_parameter @variable.parameter))
((arrow_function parameters: (formal_parameters (required_parameter pattern: (identifier) @_parameter))
  body: [
    (identifier) @variable.parameter
    (member_expression object: (identifier) @variable.parameter)
    (call_expression (arguments (identifier) @variable.parameter))
    (call_expression (arguments (object (shorthand_property_identifier) @variable.parameter)))
  ])
 (#eq? @_parameter @variable.parameter))
((method_definition parameters: (formal_parameters (required_parameter pattern: (identifier) @_parameter))
  body: (statement_block [
    (expression_statement (call_expression (arguments (identifier) @variable.parameter)))
    (return_statement (call_expression (arguments (identifier) @variable.parameter)))
    (return_statement (identifier) @variable.parameter)
  ]))
 (#eq? @_parameter @variable.parameter))
((function_declaration parameters: (formal_parameters (required_parameter pattern: (identifier) @_parameter))
  body: (statement_block [
    (return_statement (identifier) @variable.parameter)
    (return_statement (as_expression (identifier) @variable.parameter))
    (return_statement (call_expression (arguments (identifier) @variable.parameter)))
  ]))
 (#eq? @_parameter @variable.parameter))
((catch_clause parameter: (identifier) @_parameter body: (statement_block [
  (return_statement (identifier) @variable.parameter)
  (expression_statement (assignment_expression right: (identifier) @variable.parameter))
  (expression_statement (assignment_expression right: (member_expression object: (identifier) @variable.parameter)))
  (expression_statement (call_expression (arguments (identifier) @variable.parameter)))
  (expression_statement (call_expression (arguments (member_expression object: (identifier) @variable.parameter))))
  (return_statement (object (pair value: (ternary_expression
      condition: (binary_expression (identifier) @variable.parameter)))))
  (return_statement (object (pair value: (ternary_expression
      consequence: (member_expression object: (identifier) @variable.parameter)))))
 ]))
 (#eq? @_parameter @variable.parameter))

; JSX tag names are tags for both intrinsic elements and user components.
(jsx_opening_element name: (identifier) @tag)
(jsx_closing_element name: (identifier) @tag)
(jsx_self_closing_element name: (identifier) @tag)

((arrow_function parameter: (identifier) @_parameter
  body: (jsx_element [
    (jsx_expression (identifier) @variable.parameter)
    (jsx_expression (member_expression object: (identifier) @variable.parameter))
    (jsx_opening_element (jsx_attribute (jsx_expression (identifier) @variable.parameter)))
    (jsx_opening_element (jsx_attribute (jsx_expression (member_expression object: (identifier) @variable.parameter))))
  ]))
 (#eq? @_parameter @variable.parameter))
