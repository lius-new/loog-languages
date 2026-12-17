; Supplements the upstream tree-sitter-dart highlights, which come first.
; Upstream calls every capitalised callee a type, treats `void` as a keyword,
; highlights every selector before a call as a function (including plain
; property reads in a chain), and leaves doc comments and const names generic.
; Later patterns win ties.

(void_type) @type.builtin

((type_identifier) @type.builtin
  (#match? @type.builtin "^(int|double|num|String|bool|dynamic|Object|Never|Null|List|Set|Map|Runes|Symbol)$"))

(documentation_comment) @comment.documentation

; Properties read in the middle of a selector chain: p.tags.join(..)
((selector
  (unconditional_assignable_selector
    (identifier) @property))
  .
  (selector
    (unconditional_assignable_selector)))

; Fields initialised by `this.x` parameters.
(constructor_param
  (identifier) @property)

; Capitalised callees build values.
(((identifier) @constructor
  (#match? @constructor "^_?[A-Z]"))
  .
  (selector
    .
    (argument_part)))

(constructor_signature
  name: (identifier) @constructor)

(constant_constructor_signature
  (identifier) @constructor)

(const_object_expression
  (type_identifier) @constructor)

((const_object_expression
  (identifier) @constructor)
  (#match? @constructor "^_?[A-Z]"))

(new_expression
  (type_identifier) @constructor)

; Names bound by a `const` declaration are constants.
((const_builtin)
  (static_final_declaration_list
    (static_final_declaration
      .
      (identifier) @constant)))

; Named and factory constructors: Type.name(..), StreamController<T>.broadcast().
(factory_constructor_signature
  (identifier) @constructor)

(constructor_invocation
  (type_identifier) @constructor
  (identifier) @function.method)
