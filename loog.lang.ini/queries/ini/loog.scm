; Supplements the upstream tree-sitter-ini highlights (queries/ini/highlights.scm),
; which is listed first so these patterns win ties. The grammar keeps a whole value as
; one opaque `setting_value` token (it includes the space after `=`), so upstream leaves
; values plain. Here values that are entirely a boolean, a number or a quoted string
; get their literal class.

((setting_value) @constant.builtin
  (#match? @constant.builtin "^\\s*(?i:true|false|yes|no|on|off)\\s*$"))

((setting_value) @number
  (#match? @number "^\\s*[-+]?(0[xX][0-9A-Fa-f]+|[0-9]+(\\.[0-9]+)?|\\.[0-9]+)\\s*$"))

((setting_value) @string
  (#match? @string "^\\s*(\"([^\"\\\\]|\\\\.)*\"|'[^']*')\\s*$"))
