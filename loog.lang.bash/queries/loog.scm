; Bash highlights, based on the pinned tree-sitter-bash query (MIT).
; General captures come before more specific captures of the same range.
; The token query is loaded first; this file supplies context-sensitive roles.

[(string) (raw_string) (ansi_c_string) (heredoc_body)] @string
(comment) @comment
(command_name) @function
(function_definition name: (word) @function)

["case" "do" "done" "elif" "else" "esac" "fi" "for" "function" "if" "in"
 "select" "then" "until" "while"] @keyword

[(number) (file_descriptor)] @number
((word) @number
  (#match? @number "^[0-9]+$"))

; Ordinary variable names, including assignments, loop variables and references.
(variable_name) @variable
(special_variable_name) @variable.builtin

; A positional parameter has a numeric name only inside an expansion.
([(simple_expansion (variable_name) @variable.parameter)
  (expansion (variable_name) @variable.parameter)]
  (#match? @variable.parameter "^[0-9]+$"))

; Names with an intrinsic meaning to the shell. Environment variables with
; arbitrary application-defined meanings retain the ordinary variable role.
((variable_name) @variable.builtin
  (#any-of? @variable.builtin
    "BASH" "BASHOPTS" "BASHPID" "BASH_ALIASES" "BASH_ARGC" "BASH_ARGV"
    "BASH_ARGV0" "BASH_CMDS" "BASH_COMMAND" "BASH_COMPAT" "BASH_LINENO"
    "BASH_LOADABLES_PATH" "BASH_REMATCH" "BASH_SOURCE" "BASH_SUBSHELL"
    "BASH_VERSION" "BASH_VERSINFO" "COMP_CWORD" "COMP_LINE" "COMP_POINT"
    "COMP_TYPE" "COMP_KEY" "COMP_WORDBREAKS" "COMP_WORDS" "COMPREPLY"
    "DIRSTACK" "EPOCHREALTIME" "EPOCHSECONDS" "EUID" "FUNCNAME" "GROUPS"
    "HISTCMD" "HOME" "IFS" "LINENO" "OLDPWD" "OPTARG" "OPTIND" "PIPESTATUS" "PPID"
    "PWD" "RANDOM" "REPLY" "SECONDS" "SHELLOPTS" "SHLVL" "SRANDOM" "UID"))

; A readonly declaration is known syntactically; resolving later references
; to that declaration would require shell scope and execution information.
(declaration_command ["declare" "typeset" "export" "local" "readonly"] @function.builtin)
(unset_command "unset" @function.builtin)
(declaration_command "readonly" (variable_assignment name: (variable_name) @constant))
(declaration_command "readonly" (variable_name) @constant)
((declaration_command ["declare" "typeset"]
   (word) @_readonly
   (variable_assignment name: (variable_name) @constant))
  (#match? @_readonly "^-[a-zA-Z]*r[a-zA-Z]*$"))
((declaration_command ["declare" "typeset"]
   (word) @_readonly
   (variable_name) @constant)
  (#match? @_readonly "^-[a-zA-Z]*r[a-zA-Z]*$"))

((command_name (word) @function.builtin)
  (#any-of? @function.builtin
    "." ":" "alias" "bg" "bind" "break" "builtin" "cd" "command" "compgen"
    "complete" "compopt" "continue" "dirs" "disown" "echo" "enable" "eval"
    "exec" "exit" "false" "fc" "fg" "getopts" "hash" "help" "history" "jobs"
    "kill" "let" "logout" "mapfile" "popd" "printf" "pushd" "pwd" "read"
    "readarray" "return" "set" "shift" "shopt" "source" "test" "times" "trap"
    "true" "type" "ulimit" "umask" "unalias" "wait"))

; Command options are word-shaped arguments. A bare -- is an option terminator
; and has no special meaning to the Bash parser itself. Negative numbers retain
; their numeric role and the test operators below have a separate role.
((command argument: (word) @attribute)
  (#match? @attribute "^--?[A-Za-z]"))
((declaration_command (word) @attribute)
  (#match? @attribute "^--?[A-Za-z]"))
(test_operator) @operator

; -v and -R accept variable names, including an unquoted array element.
((unary_expression operator: (test_operator) @_variable_test (word) @variable)
  (#any-of? @_variable_test "-v" "-R")
  (#match? @variable "^[A-Za-z_][A-Za-z0-9_]*$"))
((unary_expression operator: (test_operator) @_variable_test
   (concatenation . (word) @variable . (word) @_bracket))
  (#any-of? @_variable_test "-v" "-R")
  (#eq? @_bracket "[")
  (#match? @variable "^[A-Za-z_][A-Za-z0-9_]*$"))

; Expansion syntax and compound delimiters.
["$" "${" "$(" "$((" "$[" "<(" ">("] @operator
["[[" "]]" "((" "))" ";;" ";&" ";;&"] @punctuation
(expansion operator: _ @operator)

[(heredoc_start) (heredoc_end)] @constant
(regex) @string.regex
(case_item value: (word) @constant)

((command name: (command_name (word) @_trap) argument: (word) @constant)
  (#eq? @_trap "trap")
  (#match? @constant "^(EXIT|ERR|DEBUG|RETURN|SIG[A-Z0-9+-]+|HUP|INT|QUIT|TERM|USR1|USR2)$"))

; A bare trap action followed by a signal names the command run by the trap.
((command name: (command_name (word) @_trap)
   . argument: (word) @function
   . argument: (word) @_signal)
  (#eq? @_trap "trap")
  (#match? @function "^[A-Za-z_][A-Za-z0-9_.-]*$")
  (#match? @_signal "^(EXIT|ERR|DEBUG|RETURN|SIG[A-Z0-9+-]+|HUP|INT|QUIT|TERM|USR1|USR2)$"))

; getopts assigns its second argument, even when optional arguments follow.
((command name: (command_name (word) @_getopts)
   . argument: _
   . argument: (word) @variable)
  (#eq? @_getopts "getopts")
  (#match? @variable "^[A-Za-z_][A-Za-z0-9_]*$"))

; read writes to names. Recognize the unambiguous argument positions without
; treating a prompt, delimiter, timeout or other option operand as a variable.
((command name: (command_name (word) @_read)
   . argument: (word) @variable)
  (#eq? @_read "read")
  (#match? @variable "^[A-Za-z_][A-Za-z0-9_]*$"))
((command name: (command_name (word) @_read)
   argument: (word) @_flag
   . argument: (word) @variable)
  (#eq? @_read "read")
  (#match? @_flag "^-[ers]+$")
  (#match? @variable "^[A-Za-z_][A-Za-z0-9_]*$"))
((command name: (command_name (word) @_read)
   argument: (word) @_option
   . argument: _
   . argument: (word) @variable)
  (#eq? @_read "read")
  (#match? @_option "^-[ers]*[dptunN]$")
  (#match? @variable "^[A-Za-z_][A-Za-z0-9_]*$"))
