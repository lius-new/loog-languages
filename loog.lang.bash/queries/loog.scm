; Supplements the upstream tree-sitter-bash query (queries/highlights.scm), which is
; written after this file is concatenated in the plugin: only gaps are filled here.
;   - variables are `variable`, not `property`; $? $@ $0 ... are built in
;   - builtins (declare/local/readonly, set, cd, printf, ...) are `function.builtin`
;   - numbers, options (-v, --release, [[ -d ]]) and here-document delimiters
;   - $'...' strings, regular expressions after =~, trap signal names, case labels
; Patterns are listed general first, specific last: for equal ranges the later one wins.

(variable_name) @variable.parameter
(special_variable_name) @variable.builtin

(declaration_command ["declare" "typeset" "local" "readonly"] @function.builtin)
(declaration_command "readonly" (variable_assignment name: (variable_name) @constant))

((command_name (word) @function.builtin)
  (#any-of? @function.builtin
    "alias" "bg" "bind" "break" "builtin" "cd" "command" "continue" "dirs" "disown" "echo"
    "enable" "eval" "exec" "exit" "false" "fg" "getopts" "hash" "help" "history" "jobs"
    "kill" "let" "logout" "mapfile" "popd" "printf" "pushd" "pwd" "read" "readarray"
    "return" "set" "shift" "shopt" "source" "test" "times" "trap" "true" "type" "ulimit"
    "umask" "unalias" "wait"))

((number) @number)
((word) @number (#match? @number "^[0-9]+$"))

(command argument: (word) @attribute (#match? @attribute "^--?[A-Za-z]"))
(declaration_command (word) @attribute (#match? @attribute "^--?[A-Za-z]"))
(test_operator) @attribute

[(heredoc_start) (heredoc_end)] @constant

(ansi_c_string) @string
(regex) @string.regex

(case_item value: (word) @constant)

((command
   name: (command_name (word) @_trap)
   argument: (word) @constant)
  (#eq? @_trap "trap")
  (#match? @constant "^(EXIT|ERR|DEBUG|RETURN|SIG[A-Z0-9+-]+|HUP|INT|QUIT|TERM|USR1|USR2)$"))

(simple_expansion "$" @variable.parameter)

; the variable getopts fills is its last argument
((command name: (command_name (word) @_getopts) argument: (word) @variable.parameter .)
  (#eq? @_getopts "getopts"))
