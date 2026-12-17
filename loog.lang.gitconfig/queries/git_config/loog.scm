; Supplements the upstream tree-sitter-git-config highlights
; (queries/git_config/highlights.scm), which is listed first so these patterns win ties.
; Section names are types, as in the TOML and INI packs (upstream uses tag); the
; include/includeIf special cases are restated because the general rule would hide them.
; The quotes around a subsection are part of the string, escapes are marked, and the
; boolean spellings yes/no/on/off are constants like true/false.

(section_name) @type

((section_name) @function.builtin
  (#eq? @function.builtin "include"))

((section_header
   (section_name) @function.builtin
   (subsection_name))
 (#eq? @function.builtin "includeIf"))

(section_header "\"" @string)

(escape_sequence) @string.escape

(string "\"" @string)

; A value followed by a space and a comment is one string that includes the space,
; so the `(true)`/`(false)` nodes do not apply to it.
((string) @constant.builtin
  (#match? @constant.builtin "^\\s*(?i:true|false|yes|no|on|off)\\s*$"))
