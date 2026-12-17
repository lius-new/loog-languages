; Loog supplement to the upstream highlights.scm, appended after it so these win ties.
; Upstream only colours keywords, type names, strings and numbers; field names, enum
; values, rpc names, package/type qualifiers, escapes, builtin scalar types and the
; remaining keywords were left plain.

["public" "weak" "max" "extensions"] @keyword

((field_option
  name: (option_name
    (identifier) @keyword))
  (#eq? @keyword "default"))

; Scalar types.
[
  "double" "float" "int32" "int64" "uint32" "uint64" "sint32" "sint64"
  "fixed32" "fixed64" "sfixed32" "sfixed64" "bool" "string" "bytes"
] @type.builtin

(field_name) @property

(enum_variant_name) @constant

(rpc_name) @function

; `shop.inventory.v1` and the qualifiers of `shop.common.v1.Money` are packages.
(package
  (full_ident
    (identifier) @module))

(message_or_enum_type
  (identifier) @module
  .
  (identifier))

(message_or_enum_type
  (identifier) @type
  .)

; `option deprecated = ...`, `[(validate.rules).string = ...]`, `(custom.file_option)`.
(option_name
  (identifier) @property)

(option_name
  (full_ident
    (identifier) @property
    .))

["\"proto2\"" "\"proto3\""] @string

; `[default = 0]` is the keyword, not an option name (restated after the rule above).
((field_option
  name: (option_name
    (identifier) @keyword))
  (#eq? @keyword "default"))

(escape_sequence) @string.escape
