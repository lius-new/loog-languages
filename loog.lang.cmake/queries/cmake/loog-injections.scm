; Generator expressions are opaque to the pinned CMake grammar. Parse the
; entire argument in an internal fragment grammar, retaining host variables.
([(unquoted_argument) (quoted_argument)] @injection.content
  (#match? @injection.content "\\$<")
  (#set! injection.language "cmake_argument")
  (#set! injection.include-children))

; target_link_libraries accepts target references in its argument list.
((normal_command (identifier) @_command
   (argument_list (argument (unquoted_argument) @injection.content)))
  (#match? @_command "^(?i:target_link_libraries)$")
  (#match? @injection.content "^[A-Za-z_][A-Za-z0-9_.+\\-]*::[A-Za-z_][A-Za-z0-9_.+\\-]*$")
  (#set! injection.language "cmake_argument"))

; For other target commands, only the target operand is a target reference.
((normal_command (identifier) @_command
   (argument_list . (argument (unquoted_argument) @injection.content)))
  (#match? @_command "^(?i:add_library|add_executable|target_include_directories|target_compile_definitions|target_compile_features|target_compile_options|target_link_directories|target_link_options|target_sources|target_precompile_headers)$")
  (#match? @injection.content "^[A-Za-z_][A-Za-z0-9_.+\\-]*::[A-Za-z_][A-Za-z0-9_.+\\-]*$")
  (#set! injection.language "cmake_argument"))
((normal_command (identifier) @_command
   (argument_list . (argument) . (argument (unquoted_argument) @_alias)
     . (argument (unquoted_argument) @injection.content)))
  (#match? @_command "^(?i:add_library|add_executable)$")
  (#eq? @_alias "ALIAS")
  (#match? @injection.content "^[A-Za-z_][A-Za-z0-9_.+\\-]*::[A-Za-z_][A-Za-z0-9_.+\\-]*$")
  (#set! injection.language "cmake_argument"))

; Property values can contain arbitrary text, including C++ qualified names.
; Only operands before the PROPERTIES / PROPERTY marker denote targets.
((normal_command (identifier) @_command
   (argument_list (argument (unquoted_argument) @injection.content) (argument (unquoted_argument) @_properties)))
  (#match? @_command "^(?i:set_target_properties)$")
  (#eq? @_properties "PROPERTIES")
  (#match? @injection.content "^[A-Za-z_][A-Za-z0-9_.+\\-]*::[A-Za-z_][A-Za-z0-9_.+\\-]*$")
  (#set! injection.language "cmake_argument"))
((normal_command (identifier) @_command
   (argument_list . (argument (unquoted_argument) @_scope)
     (argument (unquoted_argument) @injection.content) (argument (unquoted_argument) @_property)))
  (#match? @_command "^(?i:set_property)$")
  (#eq? @_scope "TARGET")
  (#eq? @_property "PROPERTY")
  (#match? @injection.content "^[A-Za-z_][A-Za-z0-9_.+\\-]*::[A-Za-z_][A-Za-z0-9_.+\\-]*$")
  (#set! injection.language "cmake_argument"))
((normal_command (identifier) @_command
   (argument_list . (argument) . (argument (unquoted_argument) @injection.content)))
  (#match? @_command "^(?i:get_target_property)$")
  (#match? @injection.content "^[A-Za-z_][A-Za-z0-9_.+\\-]*::[A-Za-z_][A-Za-z0-9_.+\\-]*$")
  (#set! injection.language "cmake_argument"))
((normal_command (identifier) @_command
   (argument_list . (argument) . (argument (unquoted_argument) @_scope)
     . (argument (unquoted_argument) @injection.content)))
  (#match? @_command "^(?i:get_property)$")
  (#eq? @_scope "TARGET")
  (#match? @injection.content "^[A-Za-z_][A-Za-z0-9_.+\\-]*::[A-Za-z_][A-Za-z0-9_.+\\-]*$")
  (#set! injection.language "cmake_argument"))

; Namespace export prefixes may intentionally end in ::.
((normal_command (identifier) @_command
   (argument_list (argument (unquoted_argument) @_namespace) . (argument (unquoted_argument) @injection.content)))
  (#match? @_command "^(?i:install|export)$")
  (#eq? @_namespace "NAMESPACE")
  (#match? @injection.content "^[A-Za-z_][A-Za-z0-9_.+\\-]*::([A-Za-z_][A-Za-z0-9_.+\\-]*)?$")
  (#set! injection.language "cmake_argument"))

([(if_command (argument_list (argument (unquoted_argument) @_target) . (argument (unquoted_argument) @injection.content)))
  (elseif_command (argument_list (argument (unquoted_argument) @_target) . (argument (unquoted_argument) @injection.content)))
  (while_command (argument_list (argument (unquoted_argument) @_target) . (argument (unquoted_argument) @injection.content)))]
  (#eq? @_target "TARGET")
  (#match? @injection.content "^[A-Za-z_][A-Za-z0-9_.+\\-]*::[A-Za-z_][A-Za-z0-9_.+\\-]*$")
  (#set! injection.language "cmake_argument"))
