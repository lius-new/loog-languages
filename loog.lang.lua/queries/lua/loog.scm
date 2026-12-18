; Loog supplements the upstream query. Later equal-range captures take priority.
; Class-like tables and the conventional module table retain their useful Lua
; naming-convention roles, while concrete member uses take precedence below.
((identifier) @type
 (#match? @type "^[A-Z][a-z][A-Za-z0-9]*$"))
((identifier) @module (#eq? @module "M"))

(table_constructor ["{" "}"] @punctuation)
["." ":" "and" "or" "not"] @operator
(vararg_expression) @variable.parameter
(hash_bang_line) @comment
((comment) @comment.documentation
 (#match? @comment.documentation "^(---|--[ \\t]*@)"))
(label_statement (identifier) @tag)
(goto_statement (identifier) @tag)
((attribute (identifier) @keyword)
 (#any-of? @keyword "const" "close"))

; Property fields retain their specific role even when capitalized. Member
; function declarations/assignments/calls are visually distinct from reads.
(field name: (identifier) @property)
(dot_index_expression field: (identifier) @property)
(function_declaration name: (dot_index_expression field: (identifier) @function.method))
(function_declaration name: (method_index_expression method: (identifier) @function.method))
(assignment_statement
  (variable_list . name: (dot_index_expression field: (identifier) @function.method))
  (expression_list . value: (function_definition)))
(function_call name: (dot_index_expression field: (identifier) @function.method))
(function_call name: (method_index_expression method: (identifier) @function.method))
(field name: (identifier) @function value: (function_definition))

; Lua's conventional implicit receiver is a parameter in field/method uses.
((dot_index_expression table: (identifier) @variable.parameter)
 (#eq? @variable.parameter "self"))
((method_index_expression table: (identifier) @variable.parameter)
 (#eq? @variable.parameter "self"))
((return_statement (expression_list (identifier) @variable.parameter))
 (#eq? @variable.parameter "self"))

; The standard library tables and their explicitly known exported members use
; module/builtin roles. This is a conventional spelling match, not a resolver
; for arbitrary aliases or local variables that shadow the standard library.
((dot_index_expression table: (identifier) @module field: (identifier) @function.builtin)
 (#eq? @module "table")
 (#any-of? @function.builtin "concat" "insert" "move" "pack" "remove" "sort" "unpack"))
((dot_index_expression table: (identifier) @module field: (identifier) @function.builtin)
 (#eq? @module "string")
 (#any-of? @function.builtin "byte" "char" "dump" "find" "format" "gmatch" "gsub" "len" "lower" "match" "pack" "packsize" "rep" "reverse" "sub" "unpack" "upper"))
((dot_index_expression table: (identifier) @module field: (identifier) @function.builtin)
 (#eq? @module "io")
 (#any-of? @function.builtin "close" "flush" "input" "lines" "open" "output" "popen" "read" "tmpfile" "type" "write"))
((dot_index_expression table: (identifier) @module field: (identifier) @variable.builtin)
 (#eq? @module "io")
 (#any-of? @variable.builtin "stdin" "stdout" "stderr"))
((dot_index_expression table: (identifier) @module field: (identifier) @function.builtin)
 (#eq? @module "coroutine")
 (#any-of? @function.builtin "close" "create" "isyieldable" "resume" "running" "status" "wrap" "yield"))
((dot_index_expression table: (identifier) @module field: (identifier) @function.builtin)
 (#eq? @module "os")
 (#any-of? @function.builtin "clock" "date" "difftime" "execute" "exit" "getenv" "remove" "rename" "setlocale" "time" "tmpname"))
((dot_index_expression table: (identifier) @module field: (identifier) @function.builtin)
 (#eq? @module "math")
 (#any-of? @function.builtin "abs" "acos" "asin" "atan" "ceil" "cos" "deg" "exp" "floor" "fmod" "log" "max" "min" "modf" "rad" "random" "randomseed" "sin" "sqrt" "tan" "tointeger" "type" "ult"))
((dot_index_expression table: (identifier) @module field: (identifier) @constant.builtin)
 (#eq? @module "math")
 (#any-of? @constant.builtin "huge" "pi" "maxinteger" "mininteger"))
((dot_index_expression table: (identifier) @module field: (identifier) @function.builtin)
 (#eq? @module "utf8")
 (#any-of? @function.builtin "char" "codepoint" "codes" "len" "offset"))

((field value: (identifier) @function.builtin)
 (#any-of? @function.builtin "assert" "collectgarbage" "dofile" "error" "getmetatable" "ipairs" "load" "loadfile" "next" "pairs" "pcall" "print" "rawequal" "rawget" "rawlen" "rawset" "require" "select" "setmetatable" "tonumber" "tostring" "type" "warn" "xpcall"))

; Parameter references are limited to direct expressions in the declaring
; function, using the grammar's expression/variable supertype where possible.
((function_declaration
   parameters: (parameters name: (identifier) @_parameter)
   body: (block (function_call arguments: (arguments (variable/identifier) @variable.parameter))))
 (#eq? @_parameter @variable.parameter))
((function_definition
   parameters: (parameters name: (identifier) @_parameter)
   body: (block (function_call arguments: (arguments (variable/identifier) @variable.parameter))))
 (#eq? @_parameter @variable.parameter))
((function_declaration
   parameters: (parameters name: (identifier) @_parameter)
   body: (block (return_statement (expression_list (variable/identifier) @variable.parameter))))
 (#eq? @_parameter @variable.parameter))
((function_definition
   parameters: (parameters name: (identifier) @_parameter)
   body: (block (return_statement (expression_list (variable/identifier) @variable.parameter))))
 (#eq? @_parameter @variable.parameter))
((function_declaration
   parameters: (parameters name: (identifier) @_parameter)
   body: (block (assignment_statement (variable_list name: (identifier) @variable.parameter))))
 (#eq? @_parameter @variable.parameter))
((function_definition
   parameters: (parameters name: (identifier) @_parameter)
   body: (block (assignment_statement (variable_list name: (identifier) @variable.parameter))))
 (#eq? @_parameter @variable.parameter))

; Direct expression paths; no traversal through nested function bodies.
((_ parameters: (parameters name: (identifier) @_parameter)
 body: (block
  [
   (assignment_statement (expression_list (variable/identifier) @variable.parameter))
   (assignment_statement (expression_list (binary_expression (variable/identifier) @variable.parameter)))
   (assignment_statement (variable_list name: (bracket_index_expression field: (variable/identifier) @variable.parameter)))
   (assignment_statement (variable_list name: (bracket_index_expression field: (function_call name: (method_index_expression table: (variable/identifier) @variable.parameter)))))
   (assignment_statement (expression_list (table_constructor (field value: (variable/identifier) @variable.parameter))))
   (variable_declaration (assignment_statement (expression_list (binary_expression (variable/identifier) @variable.parameter))))
   (variable_declaration (assignment_statement (expression_list (binary_expression (bracket_index_expression field: (variable/identifier) @variable.parameter)))))
   (variable_declaration (assignment_statement (expression_list (table_constructor (field value: (variable/identifier) @variable.parameter)))))
   (variable_declaration (assignment_statement (expression_list (table_constructor (field value: (binary_expression (dot_index_expression table: (variable/identifier) @variable.parameter)))))))
   (variable_declaration (assignment_statement (expression_list (function_call arguments: (arguments (variable/identifier) @variable.parameter)))))
   (variable_declaration (assignment_statement (expression_list (function_call arguments: (arguments (function_call arguments: (arguments (variable/identifier) @variable.parameter)))))))
   (variable_declaration (assignment_statement (expression_list (function_call name: (method_index_expression table: (dot_index_expression table: (variable/identifier) @variable.parameter))))))
   (function_call arguments: (arguments (dot_index_expression table: (variable/identifier) @variable.parameter)))
   (function_call arguments: (arguments (binary_expression (variable/identifier) @variable.parameter)))
   (function_call arguments: (arguments (binary_expression (function_call arguments: (arguments (variable/identifier) @variable.parameter)))))
   (function_call arguments: (arguments (binary_expression (binary_expression (function_call arguments: (arguments (variable/identifier) @variable.parameter))))))
   (function_call arguments: (arguments (binary_expression (binary_expression (unary_expression operand: (variable/identifier) @variable.parameter)))))
   (return_statement (expression_list (binary_expression (dot_index_expression table: (variable/identifier) @variable.parameter))))
   (return_statement (expression_list (binary_expression (variable/identifier) @variable.parameter)))
   (return_statement (expression_list (unary_expression operand: (variable/identifier) @variable.parameter)))
   (return_statement (expression_list (binary_expression (binary_expression (dot_index_expression table: (variable/identifier) @variable.parameter)))))
   (return_statement (expression_list (binary_expression (function_call name: (method_index_expression table: (variable/identifier) @variable.parameter)))))
   (return_statement (expression_list (function_call name: (method_index_expression table: (variable/identifier) @variable.parameter))))
   (return_statement (expression_list (function_call arguments: (arguments (variable/identifier) @variable.parameter))))
   (return_statement (expression_list (function_call arguments: (arguments (dot_index_expression table: (variable/identifier) @variable.parameter)))))
   (return_statement (expression_list (function_call arguments: (arguments (unary_expression operand: (variable/identifier) @variable.parameter)))))
   (return_statement (expression_list (function_call arguments: (arguments (table_constructor (field value: (binary_expression (dot_index_expression table: (variable/identifier) @variable.parameter))))))))
   (if_statement condition: (variable/identifier) @variable.parameter)
   (if_statement condition: (binary_expression (variable/identifier) @variable.parameter))
   (if_statement condition: (binary_expression (dot_index_expression table: (variable/identifier) @variable.parameter)))
   (if_statement consequence: (block . (return_statement (expression_list (binary_expression (dot_index_expression table: (variable/identifier) @variable.parameter)))) .))
   (if_statement consequence: (block . (return_statement (expression_list (function_call arguments: (arguments (variable/identifier) @variable.parameter)))) .))
   (if_statement consequence: (block . (function_call arguments: (arguments (table_constructor (field value: (variable/identifier) @variable.parameter)))) .))
   (for_statement clause: (for_generic_clause (expression_list (function_call arguments: (arguments (variable/identifier) @variable.parameter)))))
   (for_statement clause: (for_generic_clause (expression_list (function_call arguments: (arguments (binary_expression (bracket_index_expression field: (variable/identifier) @variable.parameter)))))))
  ]))
 (#eq? @_parameter @variable.parameter))
; Later same-name local declarations shadow an outer formal parameter.
((_ parameters: (parameters name: (identifier) @_parameter)
 body: (block
  (variable_declaration [(assignment_statement (variable_list name: (identifier) @_shadow)) (variable_list name: (identifier) @_shadow)])
  [
   (assignment_statement (expression_list (variable/identifier) @variable))
   (assignment_statement (expression_list (binary_expression (variable/identifier) @variable)))
   (assignment_statement (variable_list name: (bracket_index_expression field: (variable/identifier) @variable)))
   (assignment_statement (variable_list name: (bracket_index_expression field: (function_call name: (method_index_expression table: (variable/identifier) @variable)))))
   (assignment_statement (expression_list (table_constructor (field value: (variable/identifier) @variable))))
   (variable_declaration (assignment_statement (expression_list (binary_expression (variable/identifier) @variable))))
   (variable_declaration (assignment_statement (expression_list (binary_expression (bracket_index_expression field: (variable/identifier) @variable)))))
   (variable_declaration (assignment_statement (expression_list (table_constructor (field value: (variable/identifier) @variable)))))
   (variable_declaration (assignment_statement (expression_list (table_constructor (field value: (binary_expression (dot_index_expression table: (variable/identifier) @variable)))))))
   (variable_declaration (assignment_statement (expression_list (function_call arguments: (arguments (variable/identifier) @variable)))))
   (variable_declaration (assignment_statement (expression_list (function_call arguments: (arguments (function_call arguments: (arguments (variable/identifier) @variable)))))))
   (variable_declaration (assignment_statement (expression_list (function_call name: (method_index_expression table: (dot_index_expression table: (variable/identifier) @variable))))))
   (function_call arguments: (arguments (dot_index_expression table: (variable/identifier) @variable)))
   (function_call arguments: (arguments (binary_expression (variable/identifier) @variable)))
   (function_call arguments: (arguments (binary_expression (function_call arguments: (arguments (variable/identifier) @variable)))))
   (function_call arguments: (arguments (binary_expression (binary_expression (function_call arguments: (arguments (variable/identifier) @variable))))))
   (function_call arguments: (arguments (binary_expression (binary_expression (unary_expression operand: (variable/identifier) @variable)))))
   (return_statement (expression_list (binary_expression (dot_index_expression table: (variable/identifier) @variable))))
   (return_statement (expression_list (binary_expression (variable/identifier) @variable)))
   (return_statement (expression_list (unary_expression operand: (variable/identifier) @variable)))
   (return_statement (expression_list (binary_expression (binary_expression (dot_index_expression table: (variable/identifier) @variable)))))
   (return_statement (expression_list (binary_expression (function_call name: (method_index_expression table: (variable/identifier) @variable)))))
   (return_statement (expression_list (function_call name: (method_index_expression table: (variable/identifier) @variable))))
   (return_statement (expression_list (function_call arguments: (arguments (variable/identifier) @variable))))
   (return_statement (expression_list (function_call arguments: (arguments (dot_index_expression table: (variable/identifier) @variable)))))
   (return_statement (expression_list (function_call arguments: (arguments (unary_expression operand: (variable/identifier) @variable)))))
   (return_statement (expression_list (function_call arguments: (arguments (table_constructor (field value: (binary_expression (dot_index_expression table: (variable/identifier) @variable))))))))
   (if_statement condition: (variable/identifier) @variable)
   (if_statement condition: (binary_expression (variable/identifier) @variable))
   (if_statement condition: (binary_expression (dot_index_expression table: (variable/identifier) @variable)))
   (if_statement consequence: (block . (return_statement (expression_list (binary_expression (dot_index_expression table: (variable/identifier) @variable)))) .))
   (if_statement consequence: (block . (return_statement (expression_list (function_call arguments: (arguments (variable/identifier) @variable)))) .))
   (if_statement consequence: (block . (function_call arguments: (arguments (table_constructor (field value: (variable/identifier) @variable)))) .))
   (for_statement clause: (for_generic_clause (expression_list (function_call arguments: (arguments (variable/identifier) @variable)))))
   (for_statement clause: (for_generic_clause (expression_list (function_call arguments: (arguments (binary_expression (bracket_index_expression field: (variable/identifier) @variable)))))))
   (function_call arguments: (arguments (variable/identifier) @variable))
   (return_statement (expression_list (variable/identifier) @variable))
   (assignment_statement (variable_list name: (identifier) @variable))
  ]))
 (#eq? @_parameter @_shadow) (#eq? @_shadow @variable))

; Local function values in direct module exports and top-level calls.
((chunk
  (function_declaration name: (identifier) @_local)
  (return_statement (expression_list (table_constructor (field value: (identifier) @function)))))
 (#eq? @_local @function))
((chunk
  (function_declaration name: (identifier) @_local)
  (function_call arguments: (arguments (identifier) @function)))
 (#eq? @_local @function))
((chunk
  (function_declaration name: (identifier) @_local)
  (function_call name: (method_index_expression table: (function_call arguments: (arguments (identifier) @function)))))
 (#eq? @_local @function))

; A directly declared const exported under the same field name retains its role.
((chunk
  (variable_declaration (assignment_statement (variable_list name: (identifier) @_constant attribute: (attribute (identifier) @_attribute))))
  (assignment_statement (variable_list name: (dot_index_expression field: (identifier) @constant))))
 (#eq? @_attribute "const")
 (#eq? @_constant @constant))

