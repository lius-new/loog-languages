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

; Class-relative type references are distinct from declaration modifiers.
(relative_scope) @type.builtin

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
([
   (function_call_expression function: (name) @function.builtin)
   (namespace_use_clause type: "function" (name) @function.builtin)
   (namespace_use_clause type: "function" (qualified_name (name) @function.builtin))
 ]
 (#match? @function.builtin "^(array_[a-z0-9_]+|str_[a-z_]+|is_[a-z_]+|json_(en|de)code|preg_[a-z_]+|mb_[a-z_]+|iterator_[a-z_]+|ob_[a-z_]+|sprintf|printf|var_dump|var_export|print_r|count|strlen|strtolower|strtoupper|ucfirst|lcfirst|ucwords|trim|ltrim|rtrim|implode|explode|in_array|date|time|mktime|strtotime|define|defined|intval|floatval|strval|boolval|abs|ceil|floor|round|max|min|sqrt|pow|rand|mt_rand|random_int|file_get_contents|file_put_contents|fopen|fclose|sort|usort|ksort|rsort|compact|extract|func_get_args|call_user_func|call_user_func_array|spl_autoload_register|substr|strpos|strrpos|number_format|class_exists|method_exists|property_exists|get_class|get_object_vars|trigger_error|error_log|htmlspecialchars|nl2br|md5|sha1|hash|password_hash|password_verify|uniqid|usleep|sleep)$"))

; Parameters: functions, methods, closures and arrow functions. Promoted
; properties also declare a class member and use the property class.
; The "$" stays outside the span. Uses in the body are not marked: that needs scope
; analysis.
(simple_parameter name: (variable_name (name) @variable.parameter))
(variadic_parameter name: (variable_name (name) @variable.parameter))
(property_promotion_parameter name: (variable_name (name) @property))

; Object creation references its class type. A constructor is the explicitly
; declared or called __construct method.
(object_creation_expression (name) @type)
(object_creation_expression (qualified_name (name) @type))
(object_creation_expression (relative_name (name) @type))
((method_declaration name: (name) @constructor)
 (#eq? @constructor "__construct"))
(scoped_call_expression name: (name) @function.method)
((scoped_call_expression name: (name) @constructor)
 (#eq? @constructor "__construct"))

; Namespace-qualified class constants and static/nullsafe members.
(class_constant_access_expression . (qualified_name (name) @type))
(class_constant_access_expression . (relative_name (name) @type))
(scoped_property_access_expression scope: (name) @type)
(scoped_property_access_expression scope: (qualified_name (name) @type))
(scoped_property_access_expression name: (variable_name (name) @property))
(nullsafe_member_access_expression name: (name) @property)
(nullsafe_member_access_expression name: (variable_name (name) @property))
(nullsafe_member_call_expression name: (name) @function.method)

; Public PHP constants used in ordinary expression positions or imports.
; Class constants and property/variable declarations retain their own roles.
([
  (argument (name) @constant.builtin)
  (binary_expression (name) @constant.builtin)
  (echo_statement (name) @constant.builtin)
  (sequence_expression (name) @constant.builtin)
  (return_statement (name) @constant.builtin)
  (assignment_expression right: (name) @constant.builtin)
  (namespace_use_clause type: "const" (name) @constant.builtin)
  (array_element_initializer (name) @constant.builtin)
 ]
 (#any-of? @constant.builtin
  "PHP_EOL" "PHP_VERSION" "PHP_VERSION_ID" "PHP_OS" "PHP_OS_FAMILY" "PHP_INT_MAX"
  "PHP_INT_MIN" "PHP_INT_SIZE" "PHP_FLOAT_MAX" "PHP_FLOAT_MIN" "PHP_SAPI" "PHP_BINARY"
  "PHP_MAJOR_VERSION" "PHP_MINOR_VERSION" "PHP_RELEASE_VERSION" "DIRECTORY_SEPARATOR"
  "PATH_SEPARATOR" "JSON_PRETTY_PRINT" "JSON_THROW_ON_ERROR" "JSON_UNESCAPED_UNICODE"
  "JSON_UNESCAPED_SLASHES" "JSON_INVALID_UTF8_SUBSTITUTE" "JSON_INVALID_UTF8_IGNORE"
  "JSON_NUMERIC_CHECK" "JSON_FORCE_OBJECT" "JSON_PRESERVE_ZERO_FRACTION"
  "JSON_HEX_TAG" "JSON_HEX_AMP" "JSON_HEX_APOS" "JSON_HEX_QUOT"
  "DATE_ATOM" "DATE_ISO8601" "DATE_RFC3339" "DATE_RFC3339_EXTENDED" "DATE_RFC2822"
  "PREG_SPLIT_NO_EMPTY" "PREG_SPLIT_DELIM_CAPTURE" "PREG_SPLIT_OFFSET_CAPTURE"
  "PREG_OFFSET_CAPTURE" "PREG_PATTERN_ORDER" "PREG_SET_ORDER"
  "SORT_ASC" "SORT_DESC" "SORT_REGULAR" "SORT_STRING" "SORT_NUMERIC" "SORT_NATURAL"
  "E_ALL" "E_ERROR" "E_WARNING" "E_NOTICE" "E_DEPRECATED" "E_USER_ERROR" "E_USER_WARNING"))

; PHP sigils and namespace separators differ from expression operators.
["$" "\\" "#["] @punctuation
["::" "." "..."] @operator
(conditional_expression ":" @operator)

; Both forms of multiline string retain their delimiter and label roles.
(heredoc "<<<" @string)
(heredoc_start) @string
(heredoc_end) @string
(nowdoc) @string
(nowdoc "<<<" @string)
