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

; Constants: class and module names are types, ALL_CAPS are constants, and a call of
; a constant (`Integer(x)`) is a constructor.
(constant) @type
(module name: (constant) @module)
(class name: (constant) @type)
((constant) @constant
 (#match? @constant "^[A-Z\\d_]+$"))
(call method: (constant) @constructor)

; Symbols are constants, `key:` hash keys are properties (as in the fallback).
(simple_symbol) @constant
(pair key: (hash_key_symbol) @property)

; Regexps, with their escapes, are regexps.
(regex) @string.regex
(regex (escape_sequence) @string.regex)

; `%w[...]` and `%i[...]` delimiters belong to the string.
(string_array ["%w(" ")"] @string)
(symbol_array ["%i(" ")"] @string)

; Code inside `#{...}` is not string.
(interpolation) @variable
(interpolation "#{" @punctuation "}" @punctuation)
