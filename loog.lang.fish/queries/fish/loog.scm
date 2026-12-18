; Fish references use the same variable role as declarations. The sigil and
; slice punctuation retain their own lexical roles inside the expansion.
(variable_expansion) @variable
(variable_expansion "$" @punctuation)
(variable_name) @variable
((variable_name) @variable.builtin
  (#any-of? @variable.builtin "argv" "status" "pipestatus" "fish_pid" "fish_greeting" "fish_color_command" "fish_color_cwd" "HOME" "PATH" "PWD" "USER" "SHLVL" "fish_bind_mode" "fish_key_bindings" "history"))

; A Fish single-quoted string interprets only backslash and apostrophe escapes.
; Other backslashes (e.g. printf's literal %s\n format) belong to the string.
((single_quote_string (escape_sequence) @string)
  (#not-match? @string "^\\\\['\\\\]$"))

((command name: (word) @function.builtin)
  (#any-of? @function.builtin
    "abbr" "argparse" "bg" "bind" "builtin" "cd" "command" "commandline" "complete"
    "contains" "count" "echo" "emit" "eval" "exec" "fg" "functions" "history" "jobs"
    "math" "path" "popd" "printf" "pushd" "pwd" "random" "read" "realpath" "set" "set_color"
    "source" "status" "string" "test" "type" "ulimit" "umask" "wait"))
((command name: (word) @keyword) (#eq? @keyword "exit"))
["and" "or" "not" "!"] @operator

((command argument: (word) @attribute) (#match? @attribute "^--?[A-Za-z]"))
((function_definition option: (word) @attribute) (#match? @attribute "^--?[A-Za-z]"))
((command argument: (word) @punctuation) (#eq? @punctuation "--"))
((command name: (word) @_test argument: (word) @operator)
  (#eq? @_test "test")
  (#any-of? @operator "-z" "-n" "-d" "-f" "-e" "-r" "-w" "-x" "-eq" "-ne" "-lt" "-le" "-gt" "-ge" "=" "!=" "-ot" "-nt" "-ef" "-s" "-L" "-h" "-b" "-c" "-p" "-S" "-t" "-O" "-G" "-N" "-C"))
((command name: (word) @_math argument: (word) @operator)
  (#eq? @_math "math")
  (#any-of? @operator "+" "-" "=" "/" "%" "^"))

((command name: (word) @_declaration . argument: (word) @variable)
  (#any-of? @_declaration "set" "read")
  (#match? @variable "^[A-Za-z_][A-Za-z0-9_]*$"))
((command name: (word) @_declaration . argument: (word) @_option . argument: (word) @variable)
  (#any-of? @_declaration "set" "read")
  (#match? @_option "^--?[A-Za-z]")
  (#match? @variable "^[A-Za-z_][A-Za-z0-9_]*$"))
((command name: (word) @_declaration . argument: (word) @_option . argument: (word) @variable.builtin)
  (#any-of? @_declaration "set" "read")
  (#match? @_option "^--?[A-Za-z]")
  (#any-of? @variable.builtin "argv" "status" "pipestatus" "fish_pid" "fish_greeting" "fish_color_command" "fish_color_cwd" "HOME" "PATH" "PWD" "USER" "SHLVL" "fish_bind_mode" "fish_key_bindings" "history"))
((command name: (word) @_declaration . argument: (word) @variable.builtin)
  (#any-of? @_declaration "set" "read")
  (#any-of? @variable.builtin "argv" "status" "pipestatus" "fish_pid" "fish_greeting" "fish_color_command" "fish_color_cwd" "HOME" "PATH" "PWD" "USER" "SHLVL" "fish_bind_mode" "fish_key_bindings" "history"))

((function_definition option: (word) @_args . option: (word) + @variable.parameter)
  (#any-of? @_args "--argument-names" "-a")
  (#match? @variable.parameter "^[A-Za-z_][A-Za-z0-9_]*$"))
(case_clause (word) @string)
; A following flag terminates --argument-names. Keep option values distinct.
((function_definition option: (word) @_args . option: (word) + @variable.parameter . option: (word) @_next)
  (#any-of? @_args "--argument-names" "-a")
  (#match? @variable.parameter "^[A-Za-z_][A-Za-z0-9_]*$")
  (#match? @_next "^--?[A-Za-z]"))

; An indexed variable target is represented as a concatenation.
((command name: (word) @_declaration . argument: (word) @_option . argument: (concatenation . (word) @variable "["))
  (#any-of? @_declaration "set" "read")
  (#match? @_option "^--?[A-Za-z]")
  (#match? @variable "^[A-Za-z_][A-Za-z0-9_]*$"))
((command name: (word) @_declaration . argument: (concatenation . (word) @variable "["))
  (#any-of? @_declaration "set" "read")
  (#match? @variable "^[A-Za-z_][A-Za-z0-9_]*$"))
