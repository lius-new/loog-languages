; Supplements the Helix CMake query (queries/cmake/highlights.scm), which comes before
; this file, so for equal ranges these patterns win.
; The upstream query only knows the keywords of a handful of commands. CMake keyword
; arguments (VERSION, REQUIRED, PUBLIC, DESTINATION, ...) are all-caps words after the
; first argument, which is normally a name, so they are constants here for every command.
;   - keyword arguments, and the first argument of commands whose first argument is one
;   - version numbers and plain integers
;   - the module or package named by include() and find_package()

((normal_command (argument_list . (argument) (argument (unquoted_argument) @constant)))
  (#match? @constant "^[A-Z][A-Z0-9_]+$")
  (#not-match? @constant "^(ON|OFF|YES|NO|TRUE|FALSE|IGNORE|NOTFOUND)$"))

((normal_command
   (identifier) @_command
   (argument_list . (argument (unquoted_argument) @constant)))
  (#match? @_command "^(?i:cmake_minimum_required|cmake_policy|cmake_language|cmake_path|list|install|export|message|string|file|math|set_property|get_property|execute_process|add_custom_command|add_test)$")
  (#match? @constant "^[A-Z][A-Z0-9_]+$"))

((foreach_command (argument_list . (argument) (argument (unquoted_argument) @constant)))
  (#match? @constant "^(IN|ITEMS|LISTS|RANGE|ZIP_LISTS)$"))

((unquoted_argument) @number
  (#match? @number "^[0-9]+(\\.[0-9]+)*$"))

((normal_command
   (identifier) @_command
   (argument_list . (argument (unquoted_argument) @module)))
  (#match? @_command "^(?i:include|find_package)$")
  (#match? @module "^[A-Za-z][A-Za-z0-9_]*$"))
