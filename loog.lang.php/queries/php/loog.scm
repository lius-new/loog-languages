; Loog supplement to the upstream tree-sitter-php highlights.scm, loaded after it so
; equal ranges resolve to these patterns. It names the declared classes, enums,
; interfaces and traits, enum cases and class constants, named arguments, attributes,
; escapes, doc comments, builtin functions and self/parent/static, which the upstream
; query leaves plain or colours as something else.

; Declared and referenced class-like names.
(class_declaration name: (name) @type)
(interface_declaration name: (name) @type)
(trait_declaration name: (name) @type)
(enum_declaration name: (name) @type)
(base_clause (name) @type)
(base_clause (qualified_name (name) @type))
(class_interface_clause (name) @type)
(class_interface_clause (qualified_name (name) @type))
(use_declaration (name) @type)
(use_declaration (qualified_name (name) @type))

; `Status::Open`: the scope is a type, the member a constant.
(class_constant_access_expression . (name) @type)
(class_constant_access_expression (name) @constant .)
(enum_case name: (name) @constant)

; `self` and `parent` are types, `static::` a keyword.
((relative_scope) @type.builtin
 (#any-of? @type.builtin "self" "parent"))
((relative_scope) @keyword
 (#eq? @keyword "static"))

; Attributes: `#[Entity(table: 'x')]`.
(attribute (name) @attribute)
(attribute (qualified_name (name) @attribute))

; Named arguments.
(argument name: (name) @property)

; `declare(strict_types=1)`.
(declare_directive ["strict_types" "ticks" "encoding"] @property)

(escape_sequence) @string.escape

; `/** ... */` is documentation.
((comment) @comment.documentation
 (#match? @comment.documentation "^/\\*\\*"))

; Builtin functions.
((function_call_expression function: (name) @function.builtin)
 (#match? @function.builtin "^(array_[a-z0-9_]+|str_[a-z_]+|is_[a-z_]+|json_(en|de)code|preg_[a-z_]+|mb_[a-z_]+|iterator_[a-z_]+|ob_[a-z_]+|sprintf|printf|var_dump|var_export|print_r|count|strlen|strtolower|strtoupper|ucfirst|lcfirst|ucwords|trim|ltrim|rtrim|implode|explode|in_array|date|time|mktime|strtotime|define|defined|intval|floatval|strval|boolval|abs|ceil|floor|round|max|min|sqrt|pow|rand|mt_rand|random_int|file_get_contents|file_put_contents|fopen|fclose|sort|usort|ksort|rsort|compact|extract|func_get_args|call_user_func|call_user_func_array|spl_autoload_register|substr|strpos|strrpos|number_format|class_exists|method_exists|property_exists|get_class|get_object_vars|trigger_error|error_log|htmlspecialchars|nl2br|md5|sha1|hash|password_hash|password_verify|uniqid|usleep|sleep)$"))

; Parameters: functions, methods, closures, arrow functions, promoted properties.
; The "$" stays outside the span. Uses in the body are not marked: that needs scope
; analysis.
(simple_parameter name: (variable_name (name) @variable.parameter))
(variadic_parameter name: (variable_name (name) @variable.parameter))
(property_promotion_parameter name: (variable_name (name) @variable.parameter))
