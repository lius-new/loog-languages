; Supplements the upstream tree-sitter-powershell query (queries/powershell/highlights.scm),
; which comes before this file, so for equal ranges these patterns win.
;   - parameters (-Path), attributes ([Parameter(...)]), named attribute arguments
;   - hashtable keys, enum members, class/enum/method names, `hidden`/`static`, `in`
;   - $true/$false/$null and the automatic variables ($_, $?, $this, ...)
;   - built-in type names, instance method calls, the -f operator

(command_parameter) @attribute
(switch_parameter) @attribute

(attribute_name) @attribute
(attribute_argument . (simple_name) @property "=")
(key_expression (simple_name) @property)

(enum_statement "enum" . (simple_name) @type)
(class_statement "class" . (simple_name) @type)
(enum_member . (simple_name) @constant)
(class_method_definition . (simple_name) @constructor)
(class_method_definition (type_literal) (simple_name) @function.method)
(invokation_expression (member_name) @function.method)

(class_attribute) @keyword
"in" @keyword

(format_operator) @operator

((type_identifier) @type.builtin
  (#match? @type.builtin "^(?i:string|int|long|bool|boolean|double|decimal|float|single|byte|char|datetime|timespan|object|void|array|hashtable|switch|guid|regex|xml|uri|version|securestring|scriptblock|pscustomobject|psobject|int16|int32|int64|uint16|uint32|uint64|ipaddress)$"))

(variable) @variable.parameter

((variable) @constant.builtin
  (#match? @constant.builtin "^\\$(?i:true|false|null)$"))
((variable) @variable.builtin
  (#match? @variable.builtin "^\\$(?i:_|\\?|\\^|\\$|this|args|input|psitem|pscmdlet|psscriptroot|pscommandpath|psboundparameters|lastexitcode)$"))
