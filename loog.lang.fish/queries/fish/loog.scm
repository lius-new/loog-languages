; Supplements the upstream tree-sitter-fish query (queries/fish/highlights.scm), which
; comes before this file, so for equal ranges these patterns win.
;   - `$name` expansions are variables, not constants
;   - options (-gx, --description) and the variable a `set` command names
;   - builtin commands as `function.builtin`

((variable_expansion) @variable.parameter (#match? @variable.parameter "^\\$[A-Za-z_]"))

((command name: (word) @function.builtin)
  (#any-of? @function.builtin
    "abbr" "alias" "argparse" "bg" "bind" "builtin" "cd" "command" "commandline" "complete"
    "contains" "count" "echo" "emit" "eval" "exec" "exit" "fg" "functions" "history" "jobs"
    "math" "popd" "printf" "pushd" "pwd" "random" "read" "realpath" "set" "set_color"
    "source" "status" "string" "test" "type" "ulimit" "umask" "wait"))

(command argument: (word) @attribute (#match? @attribute "^--?[A-Za-z]"))
(function_definition option: (word) @attribute (#match? @attribute "^--?[A-Za-z]"))

((command name: (word) @_set . argument: (word) @variable)
  (#eq? @_set "set")
  (#not-match? @variable "^-"))
((command name: (word) @_set argument: (word) @_option . argument: (word) @variable)
  (#eq? @_set "set")
  (#match? @_option "^--?[A-Za-z]")
  (#not-match? @variable "^-"))
