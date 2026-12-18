; Semantic Make captures loaded after the upstream highlight query.

; Literal target names and their path components. Computed names retain their
; nested variable/function captures. Special targets control the build engine.
(targets (word) @function)
(targets (concatenation (word) @function))
(pattern_list (word) @function)
(pattern_list (concatenation (word) @function))
((targets (word) @keyword)
 (#match? @keyword "^\\.(PHONY|SUFFIXES|DEFAULT|PRECIOUS|INTERMEDIATE|NOTINTERMEDIATE|SECONDARY|SECONDEXPANSION|DELETE_ON_ERROR|IGNORE|LOW_RESOLUTION_TIME|SILENT|EXPORT_ALL_VARIABLES|NOTPARALLEL|ONESHELL|POSIX|WAIT)$"))
(prerequisites (word) @string)
(prerequisites (concatenation (word) @string))
((rule
   (targets (word) @_special)
   normal: (prerequisites (word) @function))
 (#eq? @_special ".PHONY"))
((rule
   (targets (word) @_special)
   normal: (prerequisites (concatenation (word) @function)))
 (#eq? @_special ".PHONY"))
(rule [":" "::" "&:" "|"] @operator)

; Assignment and reference names are variables. The automatically maintained
; Make environment bindings are distinct from ordinary configurable flags.
(variable_assignment name: (word) @variable)
(shell_assignment name: (word) @variable)
(variable_reference (word) @variable)
(substitution_reference text: (word) @variable)
(substitution_reference ":" @operator)
(define_directive name: (word) @variable)
(export_directive variables: (list (word) @variable))
(unexport_directive variables: (list (word) @variable))
(undefine_directive variable: (word) @variable)
(ifdef_directive variable: (word) @variable)
(ifndef_directive variable: (word) @variable)
(VPATH_assignment "VPATH" @variable.builtin)
(RECIPEPREFIX_assignment ".RECIPEPREFIX" @variable.builtin)
([
   (variable_assignment name: (word) @variable.builtin)
   (shell_assignment name: (word) @variable.builtin)
   (variable_reference (word) @variable.builtin)
   (substitution_reference text: (word) @variable.builtin)
   (ifdef_directive variable: (word) @variable.builtin)
   (ifndef_directive variable: (word) @variable.builtin)
 ]
 (#any-of? @variable.builtin
  "SHELL" "MAKE" "MAKEFLAGS" "MAKEFILE_LIST" "MAKECMDGOALS" "MAKELEVEL" "MAKE_VERSION"
  "MAKE_RESTARTS" "MAKE_TERMOUT" "MAKE_TERMERR" "CURDIR" ".DEFAULT_GOAL" ".RECIPEPREFIX"
  ".EXTRA_PREREQS" ".VARIABLES" ".FEATURES" ".INCLUDE_DIRS" ".LOADED"))
((variable_reference (word) @variable.parameter)
 (#match? @variable.parameter "^[0-9]+$"))

; Function and macro calls.
(function_call function: _ @function.builtin)
(shell_function "shell" @function.builtin)
((function_call
   function: "foreach"
   (arguments . argument: (text) @variable.parameter))
 (#match? @variable.parameter "^[a-zA-Z_][a-zA-Z0-9_.-]*$"))
((function_call
   function: "call"
   (arguments . argument: (text) @function.macro))
 (#match? @function.macro "^[a-zA-Z_][a-zA-Z0-9_.-]*$"))

; Automatic variables are one built-in reference, including a deferred dollar
; and any directory/file suffix.
(automatic_variable) @variable.builtin
(automatic_variable
 ["$" "$$" "@" "%" "<" "?" "^" "+" "/" "*" "D" "F" "(" ")" "{" "}"] @variable.builtin)
(escape) @string.escape
"\\" @string.escape

((variable_assignment value: (text) @number)
 (#match? @number "^[0-9]+(\\.[0-9]+)?$"))
(ifeq_directive arg0: (word) @string)
(ifeq_directive arg1: (word) @string)
(ifneq_directive arg0: (word) @string)
(ifneq_directive arg1: (word) @string)

; The locally exposed quote nodes preserve Make expansion scopes.
(shell_string) @string
(shell_string ["\"" "'"] @string)
((shell_string
   (variable_reference "$$" @string.escape (word) @variable) @_escaped)
 (#match? @_escaped "^\\$\\$[a-zA-Z_]$"))
((shell_string
   (variable_reference "$$" @string.escape (word) @string) @_escaped)
 (#match? @_escaped "^\\$\\$[0-9]$"))

; Pattern placeholders in pattern-bearing functions are Make operators.
(function_call
  function: ["patsubst" "filter" "filter-out"]
  (arguments (text "%" @operator)))
