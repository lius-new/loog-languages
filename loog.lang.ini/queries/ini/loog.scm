; A section names a configuration namespace. Ordinary setting values are
; literal strings unless their complete token is a number or boolean.
(section_name (text) @module)
(section_subsection) @string
(setting (setting_name) @property)
(setting_value) @string
(continuation (setting_name) @string)
(setting_value (value_interpolation) @variable)
(continuation (setting_name (value_interpolation) @variable))
(setting_value [(value_escape) (value_continuation)] @string.escape)
(continuation (setting_name (value_escape) @string.escape))

((setting_value) @constant.builtin
  (#match? @constant.builtin "^\\s*(?i:true|false|yes|no|on|off)\\s*$"))

((setting_value) @number
  (#match? @number "^\\s*[-+]?(?:0[xX][0-9A-Fa-f]+|(?:[0-9]+(?:\\.[0-9]*)?|\\.[0-9]+)(?:[eE][-+]?[0-9]+)?)\\s*$"))
