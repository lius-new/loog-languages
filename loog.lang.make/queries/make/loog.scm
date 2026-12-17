; Supplements the upstream tree-sitter-make query (queries/make/highlights.scm), which
; comes before this file, so for equal ranges these patterns win.
;   - every rule target is a function (upstream marks only the standard ones, as constants);
;     special targets such as .PHONY are builtin
;   - variables are `variable`, except the implicit-rule variables upstream already marks
;   - make functions ($(wildcard ...), $(shell ...)) are `function.builtin`, not keywords
;   - $@ $< $^ ... are `variable.builtin`, not punctuation
;   - the arguments of ifeq/ifneq are plain strings

(targets (word) @function)
((targets (word) @function.builtin)
  (#match? @function.builtin "^\\.(PHONY|SUFFIXES|DEFAULT|PRECIOUS|INTERMEDIATE|SECONDARY|SECONDEXPANSION|DELETE_ON_ERROR|IGNORE|LOW_RESOLUTION_TIME|SILENT|EXPORT_ALL_VARIABLES|NOTPARALLEL|ONESHELL|POSIX)$"))

((variable_assignment name: (word) @variable.parameter)
  (#not-match? @variable.parameter "^(AR|AS|CC|CXX|CPP|FC|M2C|PC|CO|GET|LEX|YACC|LINT|MAKEINFO|TEX|TEXI2DVI|WEAVE|CWEAVE|TANGLE|CTANGLE|RM|ARFLAGS|ASFLAGS|CFLAGS|CXXFLAGS|COFLAGS|CPPFLAGS|FFLAGS|GFLAGS|LDFLAGS|LDLIBS|LFLAGS|YFLAGS|PFLAGS|RFLAGS|LINTFLAGS|PRE_INSTALL|POST_INSTALL|NORMAL_INSTALL|PRE_UNINSTALL|POST_UNINSTALL|NORMAL_UNINSTALL|MAKEFILE_LIST|MAKE_RESTARTS|MAKE_TERMOUT|MAKE_TERMERR|\\.DEFAULT_GOAL|\\.RECIPEPREFIX|\\.EXTRA_PREREQS)$"))
((variable_reference (word) @variable.parameter)
  (#not-match? @variable.parameter "^(AR|AS|CC|CXX|CPP|FC|M2C|PC|CO|GET|LEX|YACC|LINT|MAKEINFO|TEX|TEXI2DVI|WEAVE|CWEAVE|TANGLE|CTANGLE|RM|ARFLAGS|ASFLAGS|CFLAGS|CXXFLAGS|COFLAGS|CPPFLAGS|FFLAGS|GFLAGS|LDFLAGS|LDLIBS|LFLAGS|YFLAGS|PFLAGS|RFLAGS|LINTFLAGS|PRE_INSTALL|POST_INSTALL|NORMAL_INSTALL|PRE_UNINSTALL|POST_UNINSTALL|NORMAL_UNINSTALL|MAKEFILE_LIST|MAKE_RESTARTS|MAKE_TERMOUT|MAKE_TERMERR|\\.DEFAULT_GOAL|\\.RECIPEPREFIX|\\.EXTRA_PREREQS|\\.VARIABLES|\\.FEATURES|\\.INCLUDE_DIRS|\\.LOADED)$"))
(define_directive name: (word) @variable.parameter)
(export_directive variables: (list (word) @variable.parameter))
(ifdef_directive variable: (word) @variable.parameter)
(ifndef_directive variable: (word) @variable.parameter)

(function_call function: _ @function.builtin)
(shell_function "shell" @function.builtin)

(automatic_variable ["$" "@" "%" "<" "?" "^" "+" "/" "*" "D" "F"] @variable.builtin)

(ifeq_directive arg0: (word) @string)
(ifeq_directive arg1: (word) @string)
(ifneq_directive arg0: (word) @string)
(ifneq_directive arg1: (word) @string)
