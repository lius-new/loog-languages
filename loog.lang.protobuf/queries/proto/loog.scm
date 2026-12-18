; Loog supplement to the upstream highlights.scm, appended after it so these win ties.
; Upstream only colours keywords, type names, strings and numbers; field names, enum
; values, rpc names, package/type qualifiers, escapes, builtin scalar types and the
; remaining keywords were left plain.

["public" "weak" "max" "extensions"] @keyword

; Scalar types.
[
  "double" "float" "int32" "int64" "uint32" "uint64" "sint32" "sint64"
  "fixed32" "fixed64" "sfixed32" "sfixed64" "bool" "string" "bytes"
] @type.builtin

(field_name) @property

(enum_variant_name) @constant

(rpc_name) @function.method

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
  (identifier) @attribute)

(option_name
  (full_ident
    (identifier) @attribute))

["\"proto2\"" "\"proto3\""] @string

(escape_sequence) @string.escape

; Map fields are a built-in container type and angle brackets delimit its types.
(map_field "map" @type.builtin ["<" ">"] @punctuation)
(oneof (identifier) @property)
; Extended message names use the same roles as other qualified types.
(extend (full_ident (identifier) @module . (identifier)))
(extend (full_ident (identifier) @type .))
