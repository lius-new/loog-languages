; Supplements the upstream tree-sitter-rust highlights, which come first.
; Upstream's all-caps constant rule never matches (stray quote in its regex),
; numbers share the boolean class, lifetimes/attributes/paths are coarse, and
; macro arguments are unparsed token trees. Patterns here are narrow and win
; ties because they come later.

; Numbers are numbers (upstream: constant.builtin).
(integer_literal) @number
(float_literal) @number

; Paths: lower-case segments are modules, imported capitalised names are types.
((scoped_identifier path: (identifier) @module) (#match? @module "^[a-z_]"))
((scoped_identifier path: (scoped_identifier name: (identifier) @module)) (#match? @module "^[a-z_]"))
((scoped_type_identifier path: (identifier) @module) (#match? @module "^[a-z_]"))
((scoped_type_identifier path: (scoped_identifier name: (identifier) @module)) (#match? @module "^[a-z_]"))
((scoped_use_list path: (identifier) @module) (#match? @module "^[a-z_]"))
((scoped_use_list path: (scoped_identifier name: (identifier) @module)) (#match? @module "^[a-z_]"))
(mod_item name: (identifier) @module)
((use_list (identifier) @type) (#match? @type "^[A-Z].*[a-z]"))
((use_declaration argument: (scoped_identifier name: (identifier) @type)) (#match? @type "^[A-Z].*[a-z]"))
((use_declaration argument: (scoped_use_list list: (use_list (scoped_identifier name: (identifier) @type)))) (#match? @type "^[A-Z].*[a-z]"))

; All-caps names are constants (not constructors).
((identifier) @constant (#match? @constant "^[A-Z][A-Z0-9_]+$"))

; Calling a capitalised name builds a value: Ok(..), Err(..), Sku(..), Error::Full(..).
((call_expression function: (identifier) @constructor) (#match? @constructor "^[A-Z].*[a-z]"))
((call_expression function: (scoped_identifier name: (identifier) @constructor)) (#match? @constructor "^[A-Z].*[a-z]"))

; Self is the built-in alias of the implementing type, like self.
((type_identifier) @variable.builtin (#eq? @variable.builtin "Self"))
((token_tree (identifier) @variable.builtin) (#eq? @variable.builtin "Self"))

; Declarations.
(macro_definition name: (identifier) @function.macro)
(let_declaration pattern: (identifier) @variable)

; Lifetimes and loop labels, whole including the quote.
(lifetime "'" @attribute (identifier) @attribute)
(label "'" @attribute (identifier) @attribute)

; Attributes: keep the brackets, arguments and paths in the attribute class.
(attribute_item "#" @attribute "[" @attribute "]" @attribute)
(inner_attribute_item "#" @attribute "!" @attribute "[" @attribute "]" @attribute)
(attribute (identifier) @attribute)
(attribute (token_tree (identifier) @attribute))
(attribute (token_tree "(" @attribute ")" @attribute))
(attribute (token_tree "," @attribute))
(attribute (token_tree "::" @attribute))
(attribute (scoped_identifier "::" @attribute))
(attribute "=" @attribute)

; Macro arguments are unparsed: recognise method calls, nested macro calls.
(token_tree "." . (identifier) @function.method . (token_tree "(" ")"))
(token_tree (identifier) @function.macro . "!" @function.macro)
