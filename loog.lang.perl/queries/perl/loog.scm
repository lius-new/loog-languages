; Loog supplement to the upstream tree-sitter-perl highlights.scm, loaded after it so
; equal ranges resolve to these patterns. The upstream query uses capture names
; (`constant.numeric`, `constant.character.escape`, `string.regexp`) that Loog reads as
; plain constants or strings, so numbers, escapes and regexps lose their class; it
; also leaves pod, `sort`, `say`/`print`/`die`-style calls and constants uncoloured.

(number) @number
[(escape_sequence) (escaped_delimiter)] @string.escape

; Regexps; escapes inside them are regexp syntax, not string escapes.
[(quoted_regexp) (match_regexp) (substitution_regexp)] @string.regex
(regexp_content (escape_sequence) @string.regex)

; Pod is documentation.
(pod) @comment.documentation

; Modules named by `use` / `require`.
(use_statement module: (package) @module)
(require_expression (bareword) @module)

; Builtins that the upstream query does not reach: list operators called without
; parentheses are `ambiguous_function_call_expression`, `sort` has its own node.
((function) @function.builtin
 (#any-of? @function.builtin "print" "printf" "say" "die" "warn" "bless" "split" "join" "push"
   "pop" "shift" "unshift" "splice" "map" "grep" "sort" "reverse" "keys" "values" "each"
   "delete" "exists" "defined" "scalar" "ref" "open" "close" "binmode" "eof" "sprintf" "substr"
   "index" "rindex" "length" "lc" "uc" "lcfirst" "ucfirst" "abs" "int" "sqrt" "chomp" "chop"
   "chr" "ord" "hex" "oct" "rand" "srand" "sleep" "time" "localtime" "gmtime" "exit" "wantarray"
   "unlink" "mkdir" "opendir" "readdir" "closedir" "pos" "quotemeta" "pack" "unpack" "select"
   "system" "exec" "caller" "chdir" "rename" "sprintf" "local" "eval"))
(sort_expression "sort" @function.builtin)

; The terminator of a heredoc is a constant, as its tag is.
(heredoc_end) @constant

; Bareword constants: STDIN, DEBUG, `PI =>`.
((filehandle) @constant
 (#match? @constant "^[A-Z][A-Z0-9_]*$"))
((bareword) @constant
 (#match? @constant "^[A-Z][A-Z0-9_]*$"))
((autoquoted_bareword) @constant
 (#match? @constant "^[A-Z][A-Z0-9_]*$"))

; Signature parameters (`sub f ($x, $y = 1, @rest)`), named and anonymous; the sigil stays
; punctuation. Old-style `my (...) = @_` unpacking is not a parameter declaration.
(signature (mandatory_parameter (_ (varname) @variable.parameter)))
(signature (optional_parameter . (_ (varname) @variable.parameter)))
(signature (slurpy_parameter (_ (varname) @variable.parameter)))
