; Refine the pinned Rust highlights. Ordinary words are classified before
; the upstream query; the rules here describe specific structural contexts.

(integer_literal) @number
(float_literal) @number
["->" "=>" "_"] @punctuation
[".." "..=" "$"] @operator

; Paths: imported lower-case names are modules. Capitalized items in use
; declarations are types, while explicit all-caps constants retain that role.
((scoped_identifier path: (identifier) @module) (#match? @module "^[a-z_]"))
((scoped_identifier path: (scoped_identifier name: (identifier) @module)) (#match? @module "^[a-z_]"))
((scoped_type_identifier path: (identifier) @module) (#match? @module "^[a-z_]"))
((scoped_type_identifier path: (scoped_identifier name: (identifier) @module)) (#match? @module "^[a-z_]"))
((scoped_use_list path: (identifier) @module) (#match? @module "^[a-z_]"))
((scoped_use_list path: (scoped_identifier name: (identifier) @module)) (#match? @module "^[a-z_]"))
(mod_item name: (identifier) @module)
((use_list (identifier) @module) (#match? @module "^[a-z_]"))
((use_list (identifier) @type) (#match? @type "^[A-Z].*[a-z]"))
((use_declaration argument: (scoped_identifier name: (identifier) @module)) (#match? @module "^[a-z_]"))
((use_declaration argument: (scoped_identifier name: (identifier) @type)) (#match? @type "^[A-Z].*[a-z]"))
((use_declaration argument: (scoped_use_list list: (use_list (scoped_identifier name: (identifier) @type)))) (#match? @type "^[A-Z].*[a-z]"))
[(super) (crate)] @module
(use_list (self) @module)
(scoped_use_list (self) @module)
(scoped_identifier path: (self) @module)
(scoped_type_identifier path: (self) @module)
((scoped_identifier path: (identifier) @type.builtin)
  (#any-of? @type.builtin "i8" "i16" "i32" "i64" "i128" "isize" "u8" "u16" "u32" "u64" "u128" "usize" "f32" "f64" "bool" "char" "str"))

((identifier) @constant (#match? @constant "^[A-Z][A-Z0-9_]+$"))

; Constructor calls and record construction, including shorthand fields.
(enum_variant name: (identifier) @constructor)
((call_expression function: (identifier) @constructor) (#match? @constructor "^[A-Z].*[a-z]"))
((call_expression function: (scoped_identifier name: (identifier) @constructor)) (#match? @constructor "^[A-Z].*[a-z]"))
(struct_expression name: (type_identifier) @constructor)
(struct_expression name: (scoped_type_identifier name: (type_identifier) @constructor))
(shorthand_field_initializer (identifier) @property)
(shorthand_field_identifier) @property
(field_expression field: (integer_literal) @property)

; Function definitions with self receivers are methods. Closure bindings
; and nested parameter patterns are distinct from ordinary match bindings.
(function_item name: (identifier) @function.method parameters: (parameters (self_parameter)))
(function_signature_item name: (identifier) @function.method parameters: (parameters (self_parameter)))
(parameter pattern: (identifier) @variable.parameter)
(parameter pattern: (_ (identifier) @variable.parameter))
(parameter pattern: (_ (_ (identifier) @variable.parameter)))
(closure_parameters "|" @punctuation)
(closure_parameters (identifier) @variable.parameter)
(closure_parameters (tuple_pattern (identifier) @variable.parameter))
(closure_parameters (reference_pattern (identifier) @variable.parameter))
(let_declaration pattern: (identifier) @variable)

; Lifetimes are type-level symbols; loop labels are fixed local names.
(lifetime "'" @type (identifier) @type)
(label "'" @constant (identifier) @constant)

; Attributes expose their delimiters, names and conventional argument roles.
(attribute_item "#" @punctuation "[" @punctuation "]" @punctuation)
(inner_attribute_item "#" @punctuation "!" @punctuation "[" @punctuation "]" @punctuation)
(attribute (identifier) @attribute)
(attribute (scoped_identifier name: (identifier) @attribute))
((attribute (identifier) @_attribute (token_tree (identifier) @type))
  (#eq? @_attribute "derive"))
((attribute (identifier) @_attribute (token_tree (identifier) @property))
  (#eq? @_attribute "allow"))
((attribute (identifier) @_attribute (token_tree (identifier) @module . "::"))
  (#eq? @_attribute "allow"))
((attribute (identifier) @_attribute (token_tree (identifier) @constant))
  (#eq? @_attribute "cfg"))

; Macro token trees support Rust expression-shaped fragments, but retain
; their own punctuation and metavariable bindings.
(macro_definition name: (identifier) @function.macro)
(macro_invocation "!" @operator)
(macro_invocation macro: (scoped_identifier name: (identifier) @function.macro))
(token_binding_pattern name: (metavariable) @variable.parameter type: (fragment_specifier) @type)
(token_tree "." . (identifier) @property)
(token_tree "." . (integer_literal) @property)
(token_tree "." . (identifier) @function.method . (token_tree "(" ")"))
((token_tree (identifier) @module . "::") (#match? @module "^[a-z_]"))
((token_tree (identifier) @type . "::") (#match? @type "^[A-Z]"))
((token_tree (identifier) @function . (token_tree "(" ")")) (#match? @function "^[a-z_]"))
(token_tree (identifier) @function.macro . "!" @operator)

; Self denotes the implementing type on both sides of a path.
((type_identifier) @type.builtin (#eq? @type.builtin "Self"))
((identifier) @type.builtin (#eq? @type.builtin "Self"))

; Include the documentation-specific delimiter, and keep inferred-type
; placeholders visually quiet just like pattern wildcards.
[(inner_doc_comment_marker) (outer_doc_comment_marker)] @comment.documentation
((type_identifier) @punctuation (#eq? @punctuation "_"))

