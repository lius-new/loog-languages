; Loog supplement to the upstream tree-sitter-ruby highlights.scm, loaded after it so
; equal ranges resolve to these patterns. The upstream query marks every identifier
; a method (it relies on `#is-not? local`, which Loog cannot evaluate), so ordinary
; names and variables look like calls. Identifiers become variables here and the
; patterns that give them a real role are repeated below. It also adds builtin
; methods, class/module names, symbols, hash keys, regexps and interpolation.

(identifier) @variable

; Roles an identifier really has (repeated from upstream, which this overrides).
(call method: [(identifier) (constant)] @function.method)
(alias (identifier) @function.method)
(setter (identifier) @function.method)
(method name: [(identifier) (constant)] @function.method)
(singleton_method name: [(identifier) (constant)] @function.method)
(block_parameter (identifier) @variable.parameter)
(block_parameters (identifier) @variable.parameter)
(destructured_parameter (identifier) @variable.parameter)
(hash_splat_parameter (identifier) @variable.parameter)
(lambda_parameters (identifier) @variable.parameter)
(method_parameters (identifier) @variable.parameter)
(splat_parameter (identifier) @variable.parameter)
(keyword_parameter name: (identifier) @variable.parameter)
(optional_parameter name: (identifier) @variable.parameter)
((identifier) @constant.builtin
 (#match? @constant.builtin "^__(FILE|LINE|ENCODING)__$"))

; Kernel and Module methods called without a receiver, and visibility modifiers.
((call !receiver method: (identifier) @function.builtin)
 (#any-of? @function.builtin "require" "require_relative" "load" "include" "extend" "prepend"
   "attr_reader" "attr_writer" "attr_accessor" "puts" "print" "p" "pp" "raise" "fail" "loop"
   "lambda" "proc" "format" "sprintf" "printf" "warn" "catch" "throw" "binding" "gets" "rand"
   "sleep" "exit" "abort" "at_exit" "enum_for" "to_enum" "define_method" "module_function"
   "private_constant" "private" "protected" "public" "block_given?"))
((identifier) @function.builtin
 (#any-of? @function.builtin "private" "protected" "public" "block_given?" "binding"))

; Class/module references and conventional ALL_CAPS constants.
(constant) @type
(module name: (constant) @module)
(class name: (constant) @type)
((constant) @constant
 (#match? @constant "^[A-Z\\d_]+$"))
(call method: (constant) @function.method)

; Symbols are constants, `key:` hash keys are properties (as in the fallback).
(simple_symbol) @constant
(pair key: (hash_key_symbol) @property)

; Regexps, with their escapes, are regexps.
(regex) @string.regex
(regex (escape_sequence) @string.regex)

; Percent arrays retain all their literal elements and delimiters.
(string_array) @string
(string_array ["%w(" ")"] @string)
(symbol_array) @constant
(symbol_array ["%i(" ")"] @constant)
(symbol_array (bare_symbol) @constant)

; Code inside `#{...}` is not string.
(interpolation "#{" @punctuation "}" @punctuation)

; Colour lexical string contents and delimiters, not an entire interpolated
; expression range. This permits normal code roles and neutral whitespace
; within #{...}.
(string "\"" @string)
(string (string_content) @string)
(heredoc_content) @string
(heredoc_end) @string
(character) @string
(regex "/" @string.regex)

; Global bindings, including Ruby's built-in process/stream/regex variables.
(global_variable) @variable
((global_variable) @variable.builtin
 (#any-of? @variable.builtin "$PROGRAM_NAME" "$0" "$stdout" "$stderr" "$stdin" "$~"
   "$!" "$?" "$&" "$1" "$2" "$3" "$4" "$5" "$LOAD_PATH" "$LOADED_FEATURES"
   "$VERBOSE" "$DEBUG" "$stdin" "$stdout" "$stderr" "$;" "$/" "$," "$."))
(super) @keyword
((identifier) @function.builtin
 (#any-of? @function.builtin "__method__" "__callee__" "__dir__"))

; Namespace qualifiers and known standard-library modules/classes.
(scope_resolution scope: (constant) @module)
(scope_resolution scope: (scope_resolution name: (constant) @module))
((constant) @module
 (#any-of? @module "Kernel" "Enumerable" "Comparable" "JSON" "Math" "FileTest"
   "Process" "GC" "ObjectSpace" "Signal" "Warning" "URI"))
((constant) @type
 (#any-of? @type "CSV" "IO" "ERB"))
((constant) @variable.builtin
 (#eq? @variable.builtin "ENV"))
((call
 method: (identifier) @_mixin
 arguments: (argument_list (constant) @module))
 (#any-of? @_mixin "include" "extend" "prepend"))

; Constructor definitions and calls, conversion functions and operator methods.
((method name: (identifier) @constructor)
 (#eq? @constructor "initialize"))
((call method: (identifier) @constructor)
 (#eq? @constructor "new"))
((call !receiver method: (constant) @function.builtin)
 (#any-of? @function.builtin "Integer" "Float" "String" "Array" "Hash" "Complex" "Rational"))
(method name: (operator) @function.method)
(singleton_method name: (operator) @function.method)

; Pattern keys and bindings are not function parameters.
(keyword_pattern key: (hash_key_symbol) @property)
(hash_pattern (hash_splat_parameter name: (identifier) @variable))

; Operator roles and delimiters.
["::" "&." ".." "..."] @operator
(conditional ":" @operator)
(block_parameters "|" @punctuation)
