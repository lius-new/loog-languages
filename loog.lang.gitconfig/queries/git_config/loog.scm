; Supplements the upstream tree-sitter-git-config highlights
; (queries/git_config/highlights.scm), which is listed first so these patterns win ties.
; Sections group configuration properties as namespaces. Include directives keep
; their distinct role, including Git's case-insensitive section spellings.
; The quotes around a subsection are part of the string, escapes are marked, and the
; boolean spellings yes/no/on/off are constants like true/false.

(section_name) @module

((section_name) @function.builtin
  (#match? @function.builtin "^(?i:include)$"))

((section_header
   (section_name) @function.builtin
   (subsection_name))
 (#match? @function.builtin "^(?i:includeif)$"))

(section_header "\"" @string)

(escape_sequence) @string.escape
(string "\\" @string.escape)

(string "\"" @string)

; The assignment marker has the same role as assignments in the other config packs.
"=" @operator

; Git accepts signed, optionally size-suffixed numbers. The pinned grammar's
; integer token has no sign, so those values otherwise fall through as strings.
((string) @number
  (#match? @number "^\\s*[+-]?[0-9]+[kmgtpezyKMGTPEZY]?\\s*$"))

; A value followed by a space and a comment is one string that includes the space,
; so the `(true)`/`(false)` nodes do not apply to it.
((string) @constant.builtin
  (#match? @constant.builtin "^\\s*(?i:true|false|yes|no|on|off)\\s*$"))

; A config string is still a string everywhere else. These child captures only
; activate in known command, format and refspec contexts.
((section
  (section_header (section_name) @_section)
  (variable value: (string (shell_command) (variable_reference) @variable)))
 (#match? @_section "^(?i:alias)$"))

((section
  (section_header (section_name) @_section)
  (variable (name) @_key value: (string (variable_reference) @variable)))
 (#match? @_section "^(?i:mergetool|difftool)$")
 (#match? @_key "^(?i:cmd)$"))

((section
  (section_header (section_name) @_section)
  (variable (name) @_key value: (string (variable_reference) @variable)))
 (#match? @_section "^(?i:filter)$")
 (#match? @_key "^(?i:clean|smudge|process)$"))

((section
  (section_header (section_name) @_section)
  (variable value: (string (shell_command) (variable_reference) @variable.parameter)))
 (#match? @_section "^(?i:alias)$")
 (#match? @variable.parameter "^\\$[0-9]+$"))

((section
  (section_header (section_name) @_section)
  (variable (name) @_key value: (string (variable_reference) @variable.parameter)))
 (#match? @_section "^(?i:mergetool|difftool)$")
 (#match? @_key "^(?i:cmd)$")
 (#match? @variable.parameter "^\\$[0-9]+$"))

((section
  (section_header (section_name) @_section)
  (variable (name) @_key value: (string (variable_reference) @variable.parameter)))
 (#match? @_section "^(?i:filter)$")
 (#match? @_key "^(?i:clean|smudge|process)$")
 (#match? @variable.parameter "^\\$[0-9]+$"))

; Pretty formats substitute commit fields and interpret formatting escapes.
((section
  (section_header (section_name) @_section)
  (variable value: (string (format_field) @variable.builtin)))
 (#match? @_section "^(?i:pretty)$"))

((section
  (section_header (section_name) @_section)
  (variable value: (string (format_escape) @string.escape)))
 (#match? @_section "^(?i:pretty)$"))

((section
  (section_header (section_name) @_section)
  (variable value: (string (format_field) @variable.builtin) @_format))
 (#match? @_section "^(?i:alias)$")
 (#match? @_format "--(pretty|format)="))

((section
  (section_header (section_name) @_section)
  (variable value: (string (format_escape) @string.escape) @_format))
 (#match? @_section "^(?i:alias)$")
 (#match? @_format "--(pretty|format)="))

; The parser exposes only a leading force/negative-ref marker. Plus characters
; within reference names and colons in URLs retain the ordinary string role.
((section
  (section_header (section_name) @_section)
  (variable (name) @_key value: (string (refspec_prefix) @operator)))
 (#match? @_section "^(?i:remote)$")
 (#match? @_key "^(?i:fetch|push)$"))

((section
  (section_header (section_name) @_section)
  (variable (name) @_key value: (string ":" @punctuation)))
 (#match? @_section "^(?i:remote)$")
 (#match? @_key "^(?i:fetch|push)$"))
