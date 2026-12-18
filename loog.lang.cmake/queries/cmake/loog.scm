; CMake command names are case-insensitive. Argument names, variables and
; property names are interpreted in their own syntactic command positions.

; Built-in commands. The upstream query already covers control structures.
((normal_command (identifier) @function.builtin)
  (#match? @function.builtin "^(?i:add_compile_definitions|add_compile_options|add_custom_command|add_custom_target|add_definitions|add_dependencies|add_executable|add_library|add_link_options|add_subdirectory|add_test|aux_source_directory|build_command|cmake_minimum_required|cmake_host_system_information|cmake_language|cmake_parse_arguments|cmake_path|cmake_policy|configure_file|create_test_sourcelist|define_property|enable_language|enable_testing|execute_process|export|file|find_file|find_library|find_package|find_path|find_program|fltk_wrap_ui|get_cmake_property|get_directory_property|get_filename_component|get_property|get_source_file_property|get_target_property|get_test_property|include|include_directories|include_external_msproject|include_guard|include_regular_expression|install|link_directories|link_libraries|list|load_cache|mark_as_advanced|math|message|option|project|remove_definitions|separate_arguments|set|set_directory_properties|set_property|set_source_files_properties|set_target_properties|set_tests_properties|site_name|source_group|string|target_compile_definitions|target_compile_features|target_compile_options|target_include_directories|target_link_directories|target_link_libraries|target_link_options|target_precompile_headers|target_sources|try_compile|try_run|unset|variable_watch|cmake_file_api)$"))
((normal_command (identifier) @function.builtin)
  (#match? @function.builtin "^(?i:ctest_build|ctest_configure|ctest_coverage|ctest_empty_binary_directory|ctest_memcheck|ctest_read_custom_files|ctest_run_script|ctest_sleep|ctest_start|ctest_submit|ctest_test|ctest_update|ctest_upload|cmake_dependent_option|configure_package_config_file|write_basic_package_version_file|find_package_handle_standard_args|find_package_check_version|select_library_configurations|fetchcontent_declare|fetchcontent_makeavailable|fetchcontent_getproperties|fetchcontent_populate|externalproject_add|externalproject_add_step|externalproject_add_stepdependencies|externalproject_add_steptargets|check_c_source_compiles|check_cxx_source_compiles|check_c_source_runs|check_cxx_source_runs|check_include_file|check_include_file_cxx|check_symbol_exists|check_cxx_symbol_exists|check_function_exists|check_library_exists|check_type_size|check_struct_has_member|check_c_compiler_flag|check_cxx_compiler_flag|check_linker_flag|check_ipo_supported|generate_export_header|pkg_check_modules|pkg_search_module|pkg_get_variable|gtest_add_tests|gtest_discover_tests|swig_add_library|swig_link_libraries|python_add_library|python3_add_library)$"))
((normal_command (identifier) @keyword)
  (#match? @keyword "^(?i:return|break|continue)$"))

; Explicit expansions and escape sequences. A plain semicolon in a quoted
; argument is string content, even though the parser names it escape_sequence.
(variable) @variable
((escape_sequence) @string.escape
  (#match? @string.escape "^\\\\"))
(quoted_argument (quoted_element (escape_sequence ";" @string)))
((variable) @variable.builtin
  (#match? @variable.builtin "^(CMAKE_[A-Za-z0-9_]+|PROJECT_(NAME|VERSION|VERSION_MAJOR|VERSION_MINOR|VERSION_PATCH|VERSION_TWEAK|DESCRIPTION|HOMEPAGE_URL|SOURCE_DIR|BINARY_DIR|IS_TOP_LEVEL)|ARGC|ARGN|ARGV[0-9]*|WIN32|UNIX|APPLE|MSVC|MINGW|CYGWIN|ANDROID|IOS)$"))

((normal_command (identifier) @_command
   (argument_list (argument (unquoted_argument) @_required)
     (argument (unquoted_argument) @variable)))
  (#match? @_command "^(?i:find_package_handle_standard_args)$")
  (#eq? @_required "REQUIRED_VARS")
  (#match? @variable "^[A-Za-z_][A-Za-z0-9_]*$"))

; Condition operands at defined variable positions, not arbitrary unquoted
; strings on the right of comparisons or target/command existence tests.
([(if_command (argument_list . (argument (unquoted_argument) @variable)))
  (elseif_command (argument_list . (argument (unquoted_argument) @variable)))
  (while_command (argument_list . (argument (unquoted_argument) @variable)))]
  (#match? @variable "^[A-Za-z_][A-Za-z0-9_]*(\\$\\{.*\\})?$"))
([(if_command (argument_list (argument (unquoted_argument) @_logical) . (argument (unquoted_argument) @variable)))
  (elseif_command (argument_list (argument (unquoted_argument) @_logical) . (argument (unquoted_argument) @variable)))
  (while_command (argument_list (argument (unquoted_argument) @_logical) . (argument (unquoted_argument) @variable)))]
  (#any-of? @_logical "AND" "OR" "NOT" "DEFINED" "IN_LIST")
  (#match? @variable "^[A-Za-z_][A-Za-z0-9_]*(\\$\\{.*\\})?$"))
([(if_command (argument_list . (argument (unquoted_argument) @variable.builtin)))
  (elseif_command (argument_list . (argument (unquoted_argument) @variable.builtin)))
  (while_command (argument_list . (argument (unquoted_argument) @variable.builtin)))]
  (#match? @variable.builtin "^(CMAKE_[A-Za-z0-9_]+|PROJECT_(NAME|VERSION|VERSION_MAJOR|VERSION_MINOR|VERSION_PATCH|VERSION_TWEAK|DESCRIPTION|HOMEPAGE_URL|SOURCE_DIR|BINARY_DIR|IS_TOP_LEVEL)|ARGC|ARGN|ARGV[0-9]*|WIN32|UNIX|APPLE|MSVC|MINGW|CYGWIN|ANDROID|IOS)$"))
([(if_command (argument_list (argument (unquoted_argument) @_logical) . (argument (unquoted_argument) @variable.builtin)))
  (elseif_command (argument_list (argument (unquoted_argument) @_logical) . (argument (unquoted_argument) @variable.builtin)))
  (while_command (argument_list (argument (unquoted_argument) @_logical) . (argument (unquoted_argument) @variable.builtin)))]
  (#any-of? @_logical "AND" "OR" "NOT" "DEFINED" "IN_LIST")
  (#match? @variable.builtin "^(CMAKE_[A-Za-z0-9_]+|PROJECT_(NAME|VERSION|VERSION_MAJOR|VERSION_MINOR|VERSION_PATCH|VERSION_TWEAK|DESCRIPTION|HOMEPAGE_URL|SOURCE_DIR|BINARY_DIR|IS_TOP_LEVEL)|ARGC|ARGN|ARGV[0-9]*|WIN32|UNIX|APPLE|MSVC|MINGW|CYGWIN|ANDROID|IOS)$"))
([(if_command (argument_list (argument (unquoted_argument) @operator)))
  (elseif_command (argument_list (argument (unquoted_argument) @operator)))
  (while_command (argument_list (argument (unquoted_argument) @operator)))]
  (#any-of? @operator "NOT" "AND" "OR" "COMMAND" "POLICY" "TARGET" "TEST" "DEFINED" "IN_LIST" "EXISTS" "IS_READABLE" "IS_WRITABLE" "IS_EXECUTABLE" "IS_NEWER_THAN" "IS_DIRECTORY" "IS_SYMLINK" "IS_ABSOLUTE" "MATCHES" "LESS" "GREATER" "EQUAL" "LESS_EQUAL" "GREATER_EQUAL" "STRLESS" "STRGREATER" "STREQUAL" "STRLESS_EQUAL" "STRGREATER_EQUAL" "VERSION_LESS" "VERSION_GREATER" "VERSION_EQUAL" "VERSION_LESS_EQUAL" "VERSION_GREATER_EQUAL"))

((foreach_command (argument_list . (argument) (argument (unquoted_argument) @attribute)))
  (#any-of? @attribute "IN" "ITEMS" "LISTS" "RANGE" "ZIP_LISTS"))

; Command-specific argument keywords. They are attributes of the command,
; distinct from the value supplied for that argument.
((normal_command (identifier) @_command (argument_list (argument (unquoted_argument) @attribute)))
  (#match? @_command "^(?i:cmake_minimum_required|cmake_policy)$")
  (#any-of? @attribute "VERSION" "FATAL_ERROR" "SET" "GET" "PUSH" "POP"))
((normal_command (identifier) @_command (argument_list . (argument) (argument (unquoted_argument) @attribute)))
  (#match? @_command "^(?i:project)$")
  (#any-of? @attribute "VERSION" "DESCRIPTION" "HOMEPAGE_URL" "LANGUAGES"))
((normal_command (identifier) @_command (argument_list . (argument) (argument (unquoted_argument) @attribute)))
  (#match? @_command "^(?i:set|unset)$")
  (#any-of? @attribute "CACHE" "PARENT_SCOPE" "FORCE"))
((normal_command (identifier) @_command (argument_list . (argument (unquoted_argument) @attribute)))
  (#match? @_command "^(?i:list)$")
  (#any-of? @attribute "LENGTH" "GET" "JOIN" "SUBLIST" "FIND" "APPEND" "FILTER" "INSERT" "POP_BACK" "POP_FRONT" "PREPEND" "REMOVE_ITEM" "REMOVE_AT" "REMOVE_DUPLICATES" "TRANSFORM" "REVERSE" "SORT"))
((normal_command (identifier) @_command (argument_list . (argument) (argument (unquoted_argument) @attribute)))
  (#match? @_command "^(?i:find_file|find_library|find_path|find_program|find_package)$")
  (#any-of? @attribute "NAMES" "NAMES_PER_DIR" "HINTS" "PATHS" "PATH_SUFFIXES" "DOC" "NO_CACHE" "REQUIRED" "OPTIONAL" "QUIET" "EXACT" "MODULE" "CONFIG" "NO_MODULE" "GLOBAL" "COMPONENTS" "OPTIONAL_COMPONENTS" "CONFIGS" "NO_DEFAULT_PATH" "NO_PACKAGE_ROOT_PATH" "NO_CMAKE_PATH" "NO_CMAKE_ENVIRONMENT_PATH" "NO_SYSTEM_ENVIRONMENT_PATH" "NO_CMAKE_SYSTEM_PATH" "NO_CMAKE_INSTALL_PREFIX" "NO_CMAKE_PACKAGE_REGISTRY" "NO_CMAKE_SYSTEM_PACKAGE_REGISTRY" "CMAKE_FIND_ROOT_PATH_BOTH" "ONLY_CMAKE_FIND_ROOT_PATH" "NO_CMAKE_FIND_ROOT_PATH" "REGISTRY_VIEW" "VALIDATOR"))
((normal_command (identifier) @_command (argument_list . (argument) (argument (unquoted_argument) @attribute)))
  (#match? @_command "^(?i:include)$")
  (#any-of? @attribute "OPTIONAL" "RESULT_VARIABLE" "NO_POLICY_SCOPE"))
((normal_command (identifier) @_command (argument_list . (argument) (argument (unquoted_argument) @attribute)))
  (#match? @_command "^(?i:add_library|add_executable|add_custom_target)$")
  (#any-of? @attribute "ALIAS" "IMPORTED" "GLOBAL" "EXCLUDE_FROM_ALL" "WIN32" "MACOSX_BUNDLE" "ALL" "COMMAND" "DEPENDS" "BYPRODUCTS" "WORKING_DIRECTORY" "COMMENT" "VERBATIM" "USES_TERMINAL" "COMMAND_EXPAND_LISTS" "SOURCES"))
((normal_command (identifier) @_command (argument_list . (argument) (argument (unquoted_argument) @attribute)))
  (#match? @_command "^(?i:target_include_directories|target_link_libraries|target_link_directories|target_link_options|target_compile_definitions|target_compile_features|target_compile_options|target_sources|target_precompile_headers)$")
  (#any-of? @attribute "PRIVATE" "PUBLIC" "INTERFACE" "BEFORE" "AFTER" "SYSTEM" "FILE_SET" "TYPE" "BASE_DIRS" "FILES" "LINK_PRIVATE" "LINK_PUBLIC"))
((normal_command (identifier) @_command (argument_list (argument (unquoted_argument) @attribute)))
  (#match? @_command "^(?i:set_target_properties|set_tests_properties|set_source_files_properties|set_directory_properties|set_property|get_property|define_property)$")
  (#any-of? @attribute "PROPERTIES" "PROPERTY" "GLOBAL" "DIRECTORY" "TARGET" "SOURCE" "INSTALL" "TEST" "CACHE" "APPEND" "APPEND_STRING" "SET" "DEFINED" "BRIEF_DOCS" "FULL_DOCS" "INHERITED"))
((normal_command (identifier) @_command (argument_list (argument (unquoted_argument) @attribute)))
  (#match? @_command "^(?i:file)$")
  (#any-of? @attribute "READ" "STRINGS" "WRITE" "APPEND" "TOUCH" "TOUCH_NOCREATE" "GENERATE" "CONFIGURE" "GLOB" "GLOB_RECURSE" "RENAME" "COPY" "COPY_FILE" "INSTALL" "REMOVE" "REMOVE_RECURSE" "MAKE_DIRECTORY" "SIZE" "TIMESTAMP" "REAL_PATH" "RELATIVE_PATH" "TO_CMAKE_PATH" "TO_NATIVE_PATH" "DOWNLOAD" "UPLOAD" "LOCK" "ARCHIVE_CREATE" "ARCHIVE_EXTRACT" "OUTPUT" "INPUT" "CONTENT" "CONDITION" "TARGET" "REGEX" "OFFSET" "LIMIT" "LIMIT_COUNT" "LENGTH_MINIMUM" "LENGTH_MAXIMUM" "LIMIT_INPUT" "LIMIT_OUTPUT" "ENCODING" "NEWLINE_CONSUME" "NO_HEX_CONVERSION" "HEX" "CONFIGURE_DEPENDS" "LIST_DIRECTORIES" "FOLLOW_SYMLINKS" "RELATIVE" "DESTINATION" "FILE_PERMISSIONS" "DIRECTORY_PERMISSIONS"))
((normal_command (identifier) @_command (argument_list (argument (unquoted_argument) @attribute)))
  (#match? @_command "^(?i:install|export)$")
  (#any-of? @attribute "TARGETS" "FILES" "PROGRAMS" "DIRECTORY" "SCRIPT" "CODE" "EXPORT" "PACKAGE" "NAMESPACE" "FILE" "DESTINATION" "PERMISSIONS" "CONFIGURATIONS" "COMPONENT" "OPTIONAL" "EXCLUDE_FROM_ALL" "RENAME" "RUNTIME" "LIBRARY" "ARCHIVE" "OBJECTS" "FRAMEWORK" "BUNDLE" "PUBLIC_HEADER" "PRIVATE_HEADER" "RESOURCE" "INCLUDES" "FILE_SET" "CXX_MODULES_BMI" "TYPE"))
((normal_command (identifier) @_command (argument_list (argument (unquoted_argument) @attribute)))
  (#match? @_command "^(?i:add_test)$")
  (#any-of? @attribute "NAME" "COMMAND" "CONFIGURATIONS" "WORKING_DIRECTORY" "COMMAND_EXPAND_LISTS"))
((normal_command (identifier) @_command (argument_list . (argument (unquoted_argument) @attribute)))
  (#match? @_command "^(?i:message)$")
  (#any-of? @attribute "FATAL_ERROR" "SEND_ERROR" "WARNING" "AUTHOR_WARNING" "DEPRECATION" "NOTICE" "STATUS" "VERBOSE" "DEBUG" "TRACE" "CHECK_START" "CHECK_PASS" "CHECK_FAIL"))
((normal_command (identifier) @_command (argument_list . (argument) (argument (unquoted_argument) @attribute)))
  (#match? @_command "^(?i:write_basic_package_version_file|configure_package_config_file)$")
  (#any-of? @attribute "VERSION" "COMPATIBILITY" "ARCH_INDEPENDENT" "INSTALL_DESTINATION" "PATH_VARS" "NO_SET_AND_CHECK_MACRO" "NO_CHECK_REQUIRED_COMPONENTS_MACRO" "INSTALL_PREFIX"))
((normal_command (identifier) @_command (argument_list . (argument) (argument (unquoted_argument) @attribute)))
  (#match? @_command "^(?i:find_package_handle_standard_args)$")
  (#any-of? @attribute "REQUIRED_VARS" "VERSION_VAR" "HANDLE_VERSION_RANGE" "HANDLE_COMPONENTS" "CONFIG_MODE" "NAME_MISMATCHED" "REASON_FAILURE_MESSAGE" "FAIL_MESSAGE"))
((normal_command (identifier) @_command (argument_list . (argument) (argument (unquoted_argument) @attribute)))
  (#match? @_command "^(?i:fetchcontent_declare|externalproject_add)$")
  (#any-of? @attribute "GIT_REPOSITORY" "GIT_TAG" "GIT_SHALLOW" "GIT_PROGRESS" "GIT_SUBMODULES" "URL" "URL_HASH" "URL_MD5" "DOWNLOAD_EXTRACT_TIMESTAMP" "SOURCE_DIR" "BINARY_DIR" "SOURCE_SUBDIR" "DOWNLOAD_COMMAND" "UPDATE_COMMAND" "PATCH_COMMAND" "CONFIGURE_COMMAND" "BUILD_COMMAND" "INSTALL_COMMAND" "OVERRIDE_FIND_PACKAGE" "FIND_PACKAGE_ARGS" "SYSTEM" "EXCLUDE_FROM_ALL"))
((normal_command (identifier) @_command (argument_list . (argument (unquoted_argument) @attribute)))
  (#match? @_command "^(?i:mark_as_advanced)$")
  (#any-of? @attribute "CLEAR" "FORCE"))

; Packages/modules, numeric values, and fixed enumerated argument values.
((unquoted_argument) @constant.builtin
  (#match? @constant.builtin "^(?i:ON|OFF|YES|NO|TRUE|FALSE|IGNORE|NOTFOUND|[A-Za-z0-9_.+-]+-NOTFOUND)$"))
((unquoted_argument) @number
  (#match? @number "^[+-]?[0-9]+(\\.[0-9]+)*([eE][+-]?[0-9]+)?$"))
((normal_command (identifier) @_command (argument_list . (argument) (argument (unquoted_argument) @constant.builtin)))
  (#match? @_command "^(?i:project)$")
  (#any-of? @constant.builtin "C" "CXX" "CUDA" "HIP" "Fortran" "OBJC" "OBJCXX" "Swift" "ASM" "ASM_NASM" "ASM_MASM" "RC" "ISPC" "NONE"))
((normal_command (identifier) @_command (argument_list (argument (unquoted_argument) @constant.builtin)))
  (#match? @_command "^(?i:enable_language)$")
  (#any-of? @constant.builtin "C" "CXX" "CUDA" "HIP" "Fortran" "OBJC" "OBJCXX" "Swift" "ASM" "ASM_NASM" "ASM_MASM" "RC" "ISPC" "NONE"))
((normal_command (identifier) @_command (argument_list . (argument) . (argument (unquoted_argument) @constant.builtin)))
  (#match? @_command "^(?i:add_library)$")
  (#any-of? @constant.builtin "STATIC" "SHARED" "MODULE" "OBJECT" "INTERFACE" "UNKNOWN"))
((normal_command (identifier) @_command (argument_list (argument (unquoted_argument) @_cache) . (argument (unquoted_argument) @constant.builtin)))
  (#match? @_command "^(?i:set)$")
  (#eq? @_cache "CACHE")
  (#any-of? @constant.builtin "BOOL" "FILEPATH" "PATH" "STRING" "INTERNAL" "UNINITIALIZED"))
((normal_command (identifier) @_command (argument_list . (argument (unquoted_argument) @_build_type) . (argument (unquoted_argument) @constant.builtin)))
  (#match? @_command "^(?i:set)$")
  (#eq? @_build_type "CMAKE_BUILD_TYPE")
  (#any-of? @constant.builtin "Debug" "Release" "RelWithDebInfo" "MinSizeRel"))
((foreach_command (argument_list . (argument) (argument (unquoted_argument) @constant.builtin)))
  (#match? @constant.builtin "^(?i:debug|release|relwithdebinfo|minsizerel)$"))
((normal_command (identifier) @_command (argument_list . (argument) (argument (unquoted_argument) @constant.builtin)))
  (#match? @_command "^(?i:target_compile_features)$")
  (#match? @constant.builtin "^(c|cxx)_[a-z0-9_]+$"))
((normal_command (identifier) @_command (argument_list (argument (unquoted_argument) @_compatibility) . (argument (unquoted_argument) @constant.builtin)))
  (#match? @_command "^(?i:write_basic_package_version_file)$")
  (#eq? @_compatibility "COMPATIBILITY")
  (#any-of? @constant.builtin "AnyNewerVersion" "SameMajorVersion" "SameMinorVersion" "ExactVersion"))

; Literal regular expressions keep their argument delimiters as strings.
((normal_command (identifier) @_command
   (argument_list (argument (unquoted_argument) @_regex)
     . (argument [(bracket_argument (bracket_argument_content) @string.regex)
                  (quoted_argument (quoted_element) @string.regex)])))
  (#match? @_command "^(?i:file|list)$")
  (#eq? @_regex "REGEX"))
([(if_command (argument_list (argument (unquoted_argument) @_matches)
    . (argument [(bracket_argument (bracket_argument_content) @string.regex) (quoted_argument (quoted_element) @string.regex)])))
  (elseif_command (argument_list (argument (unquoted_argument) @_matches)
    . (argument [(bracket_argument (bracket_argument_content) @string.regex) (quoted_argument (quoted_element) @string.regex)])))
  (while_command (argument_list (argument (unquoted_argument) @_matches)
    . (argument [(bracket_argument (bracket_argument_content) @string.regex) (quoted_argument (quoted_element) @string.regex)])))]
  (#eq? @_matches "MATCHES"))

; Each set_*_properties replacement list consists of property/value pairs.
((normal_command (identifier) @_command
   (argument_list (argument (unquoted_argument) @_properties)
     . ((argument (unquoted_argument) @property) . (argument))+))
  (#match? @_command "^(?i:set_target_properties|set_tests_properties|set_source_files_properties|set_directory_properties)$")
  (#eq? @_properties "PROPERTIES"))
((normal_command (identifier) @_command
   (argument_list (argument (unquoted_argument) @_property) . (argument (unquoted_argument) @property)))
  (#match? @_command "^(?i:set_property|get_property|define_property)$")
  (#eq? @_property "PROPERTY"))

; Output or declaration variables in commands with a first-argument variable.
((normal_command (identifier) @_command
   (argument_list . (argument (unquoted_argument) @variable)))
  (#match? @_command "^(?i:set|unset|option|cmake_dependent_option|find_path|find_library|find_file|find_program|get_property|get_target_property|get_cmake_property|get_directory_property|get_source_file_property|get_test_property|get_filename_component|separate_arguments|variable_watch)$"))
((normal_command (identifier) @_command
   (argument_list . (argument (unquoted_argument) @variable.builtin)))
  (#match? @_command "^(?i:set|unset|option|cmake_dependent_option|find_path|find_library|find_file|find_program|get_property|get_target_property|get_cmake_property|get_directory_property|get_source_file_property|get_test_property|get_filename_component|separate_arguments|variable_watch)$")
  (#match? @variable.builtin "^(CMAKE_[A-Za-z0-9_]+|PROJECT_(NAME|VERSION|VERSION_MAJOR|VERSION_MINOR|VERSION_PATCH|VERSION_TWEAK|DESCRIPTION|HOMEPAGE_URL|SOURCE_DIR|BINARY_DIR|IS_TOP_LEVEL)|ARGC|ARGN|ARGV[0-9]*)$"))

((normal_command (identifier) @_command
   (argument_list . (argument) . (argument (unquoted_argument) @variable)))
  (#match? @_command "^(?i:list)$"))
((normal_command (identifier) @_command
   (argument_list . (argument) . (argument (unquoted_argument) @variable.builtin)))
  (#match? @_command "^(?i:list)$")
  (#match? @variable.builtin "^CMAKE_[A-Za-z0-9_]+$"))
((normal_command (identifier) @_command
   (argument_list . (argument (unquoted_argument) @_operation) . (argument)
     . (argument (unquoted_argument) @variable)))
  (#match? @_command "^(?i:file)$")
  (#any-of? @_operation "READ" "STRINGS" "SIZE" "REAL_PATH" "TO_CMAKE_PATH" "TO_NATIVE_PATH"))
((normal_command (identifier) @_command
   (argument_list . (argument (unquoted_argument) @_operation) . (argument (unquoted_argument) @variable)))
  (#match? @_command "^(?i:file)$")
  (#any-of? @_operation "GLOB" "GLOB_RECURSE" "RELATIVE_PATH"))
((normal_command (identifier) @_command
   (argument_list (argument (unquoted_argument) @variable)))
  (#match? @_command "^(?i:mark_as_advanced)$")
  (#match? @variable "^[A-Za-z_][A-Za-z0-9_]*$")
  (#not-any-of? @variable "CLEAR" "FORCE"))
((normal_command (identifier) @_command
   (argument_list (argument (unquoted_argument) @variable.builtin)))
  (#match? @_command "^(?i:mark_as_advanced)$")
  (#match? @variable.builtin "^CMAKE_[A-Za-z0-9_]+$"))

; include accepts either a module name or a file path. A literal .cmake path
; remains ordinary argument text; package/module names occupy a name slot.
((normal_command (identifier) @_command (argument_list . (argument (unquoted_argument) @module)))
  (#match? @_command "^(?i:include)$")
  (#match? @module "^[A-Za-z_][A-Za-z0-9_.+-]*$")
  (#not-match? @module "(?i:\\.cmake)$"))
((normal_command (identifier) @_command (argument_list . (argument (unquoted_argument) @module)))
  (#match? @_command "^(?i:find_package|select_library_configurations|find_package_handle_standard_args)$")
  (#match? @module "^[A-Za-z_][A-Za-z0-9_.+-]*$"))
(foreach_command (argument_list . (argument (unquoted_argument) @variable)))

; Declarations take priority over coincidental spelling such as boolean words.
(function_command (argument_list . (argument) @function))
(macro_command (argument_list . (argument) @function.macro))
(function_command (argument_list . (argument) (argument) @variable.parameter))
(macro_command (argument_list . (argument) (argument) @variable.parameter))
