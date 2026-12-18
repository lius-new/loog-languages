; Extend upstream Dart highlighting with declarations and distinct call roles.
; Captures below override the upstream patterns when they cover the same range.

(void_type) @type.builtin
"Function" @type.builtin

((type_identifier) @type.builtin
  (#match? @type.builtin "^(int|double|num|String|bool|dynamic|Object|Never|Null|List|Set|Map|Iterable|Iterator|Runes|Symbol|Comparable|Future|FutureOr|Stream|StreamController|StreamSubscription|RegExp|DateTime|Duration|BigInt|Uri|Pattern|Match|FormatException|ArgumentError|StateError|Exception|Error)$"))

(documentation_comment) @comment.documentation
(null_literal) @constant.builtin
(super) @variable.builtin

; Selectors and spreads are operators. Only the conditional expression uses
; a colon as an operator. Keep the upstream generic argument delimiters.
["." "?." ".." "?.." "..."] @operator
":" @punctuation
(conditional_expression ":" @operator)
(annotation "@" @punctuation)

(extension_declaration name: (identifier) @type)
(mixin_declaration name: (identifier) @type)
(import_specification "as" (identifier) @module)

; Type, field and function declarations have distinct syntactic positions.
[(class_body (declaration (initialized_identifier_list (initialized_identifier . (identifier) @property))))
 (extension_body (declaration (initialized_identifier_list (initialized_identifier . (identifier) @property))))
 (enum_body (declaration (initialized_identifier_list (initialized_identifier . (identifier) @property))))]
(field_initializer . (identifier) @property)
(getter_signature name: (identifier) @property)
(setter_signature name: (identifier) @property)
(method_signature (function_signature name: (identifier) @function.method))
(declaration (function_signature name: (identifier) @function.method))
(record_type_named_field (typed_identifier (identifier) @property .))
(record_field (label (identifier) @property))

; A formal parameter may be typed, inferred, field-formal, super-formal,
; or appear in a function type or a catch clause.
(formal_parameter (identifier) @variable.parameter)
(constructor_param (identifier) @variable.parameter)
(super_formal_parameter (identifier) @variable.parameter)
(normal_parameter_type (typed_identifier (identifier) @variable.parameter .))
(catch_parameters (identifier) @variable.parameter)

; References expressed with a member selector default to property. Only the
; selector immediately preceding arguments is a method, even in long chains.
(unconditional_assignable_selector (identifier) @property)
(conditional_assignable_selector (identifier) @property)
(cascade_selector (identifier) @property)
((selector [(unconditional_assignable_selector (identifier) @function.method)
            (conditional_assignable_selector (identifier) @function.method)])
  . (selector (argument_part)))
(cascade_section (cascade_selector (identifier) @function.method) (argument_part))

; A direct capitalized callee is conventionally a constructor. Type-qualified
; names are kept in the type role if the constructor or static member is named.
(((identifier) @constructor (#match? @constructor "^_?[A-Z]"))
  . (selector . (argument_part)))

(constructor_signature name: (identifier) @constructor)
(constant_constructor_signature . (const_builtin) . (identifier) @constructor)
(factory_constructor_signature . (identifier) @constructor . (formal_parameter_list))
(factory_constructor_signature . (identifier) @type . (identifier) @constructor)
(const_object_expression (type_identifier) @constructor)
((const_object_expression (identifier) @constructor) (#match? @constructor "^_?[A-Z]"))
(new_expression (type_identifier) @constructor)
(constructor_invocation . (type_identifier) @type (identifier) @constructor)
((constructor_invocation . (type_identifier) @type.builtin (identifier))
  (#match? @type.builtin "^(int|double|num|String|bool|Object|Never|Null|List|Set|Map|Iterable|Iterator|Runes|Symbol|Comparable|Future|FutureOr|Stream|StreamController|StreamSubscription|RegExp|DateTime|Duration|BigInt|Uri|Pattern|Match|FormatException|ArgumentError|StateError|Exception|Error)$"))

; Static member selection uses an identifier rather than a type_identifier in
; the grammar for simple expressions. The core library supplies known names.
(((identifier) @type.builtin (#match? @type.builtin "^(int|double|num|String|bool|Object|List|Set|Map|Iterable|Iterator|Future|FutureOr|Stream|StreamController|StreamSubscription|RegExp|DateTime|Duration|BigInt|Uri|ArgumentError|FormatException|StateError|Exception|Error)$"))
  . (selector [(unconditional_assignable_selector) (conditional_assignable_selector)]))
(((identifier) @_type (#eq? @_type "DateTime"))
  . (selector (unconditional_assignable_selector (identifier) @constructor))
  . (selector (argument_part))
  (#any-of? @constructor "now" "utc" "fromMillisecondsSinceEpoch" "fromMicrosecondsSinceEpoch"))
(((identifier) @_type (#eq? @_type "ArgumentError"))
  . (selector (unconditional_assignable_selector (identifier) @constructor))
  . (selector (argument_part))
  (#eq? @constructor "value"))
(((identifier) @_type (#eq? @_type "Future"))
  . (selector (unconditional_assignable_selector (identifier) @constructor))
  . (selector (argument_part))
  (#any-of? @constructor "value" "delayed" "sync" "error" "microtask"))
(((identifier) @_type (#eq? @_type "Stream"))
  . (selector (unconditional_assignable_selector (identifier) @constructor))
  . (selector (argument_part))
  (#any-of? @constructor "value" "error" "empty" "eventTransformed" "fromIterable" "fromFuture" "fromFutures" "periodic" "multi"))
(((identifier) @_type (#eq? @_type "StreamController"))
  . (selector (unconditional_assignable_selector (identifier) @constructor))
  . (selector (argument_part))
  (#eq? @constructor "broadcast"))

; Dart core and common dart:convert functions. Qualifying with a receiver is
; still a member call, and declaration names stay in their declaration role.
(((identifier) @function.builtin (#any-of? @function.builtin "print" "identical" "identityHashCode" "jsonDecode" "jsonEncode"))
  . (selector (argument_part)))
((import_specification
   (configurable_uri (uri (string_literal) @_uri))
   (combinator (identifier) @function.builtin))
  (#match? @_uri "^['\"]dart:convert['\"]$")
  (#any-of? @function.builtin "jsonDecode" "jsonEncode"))

; Constant declarations require an adjacent const token, so a preceding const
; declaration cannot spill its role into later final declarations.
((const_builtin) . (type_identifier)? . (type_arguments)? . (nullable_type)?
  . (static_final_declaration_list (static_final_declaration . (identifier) @constant)))
(initialized_variable_definition (const_builtin) name: (identifier) @constant)

; Typed pattern matches bind variables and preserve the object type.
(object_pattern (type_identifier) @type)
(variable_pattern (identifier) @variable)

; Binding names in immediate expression bodies can be matched without relying
; on an unscoped name heuristic. Nested blocks and nested closures are excluded.
((function_expression
   parameters: (formal_parameter_list (formal_parameter (identifier) @_parameter))
   body: (function_expression_body
     [(identifier) @variable.parameter
      (equality_expression (identifier) @variable.parameter)
      (additive_expression (identifier) @variable.parameter)
      (multiplicative_expression (identifier) @variable.parameter)]))
  (#eq? @_parameter @variable.parameter))
((method_signature (function_signature
    (formal_parameter_list (formal_parameter (identifier) @_parameter))))
  . (function_body (identifier) @variable.parameter)
  (#eq? @_parameter @variable.parameter))
((function_signature (formal_parameter_list (formal_parameter (identifier) @_parameter)))
  . (function_body (identifier) @variable.parameter)
  (#eq? @_parameter @variable.parameter))

; A direct getter can resolve a preceding field of its class without local
; shadowing, since an expression-bodied getter declares no parameters.
((class_body
   (declaration (initialized_identifier_list (initialized_identifier . (identifier) @_field)))
   (method_signature (getter_signature))
   . (function_body (identifier) @property))
  (#eq? @_field @property))

; Reserved words recovered as identifiers in incomplete source are still words
; of the language. Dart cannot declare an identifier named if.
((identifier) @keyword (#eq? @keyword "if"))
