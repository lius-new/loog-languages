; Loog supplement to the upstream tree-sitter-python highlights.scm, loaded after it
; so equal ranges resolve to these patterns. It fixes roles the upstream query gets
; wrong or leaves out: method calls, class names vs constants, builtin types,
; self/cls, decorators, word operators, f-string parts, keyword arguments, modules.

; Capitalised names are classes; ALL_CAPS stay constants; a call of one is a constructor.
((identifier) @type
 (#match? @type "^[A-Z]"))
((identifier) @constant
 (#match? @constant "^[A-Z][A-Z0-9_]*$"))
((call function: (identifier) @constructor)
 (#match? @constructor "^[A-Z]"))
; Annotations are types even for one-letter names (`T`).
(type (identifier) @type)

; Builtin types, also when called (`int(x)`).
((identifier) @type.builtin
 (#any-of? @type.builtin "bool" "bytearray" "bytes" "complex" "dict" "float" "frozenset"
   "int" "list" "memoryview" "object" "range" "set" "slice" "str" "tuple" "type"
   "Exception" "BaseException" "OSError" "ValueError" "KeyError" "TypeError" "RuntimeError" "TimeoutError"))

; `obj.attr` is a property, `obj.CONST` a constant, `obj.method()` a method; the
; upstream query lets the property pattern win over the call.
(attribute attribute: (identifier) @property)
((attribute attribute: (identifier) @constant)
 (#match? @constant "^[A-Z][A-Z0-9_]*$"))
(call function: (attribute attribute: (identifier) @function.method))

; Keyword arguments and class-level fields.
(keyword_argument name: (identifier) @variable.parameter)
(class_definition
  body: (block
    (expression_statement
      (assignment left: (identifier) @property))))

; Boolean and comparison words are operators; the loop's separator is syntax.
["and" "in" "is" "not" "or" "is not" "not in"] @operator
(for_statement "in" @keyword)
(for_in_clause "in" @keyword)

; Decorators: only `@name` is the attribute, the argument list is not.
(decorator (call arguments: (argument_list) @variable))
(decorator "@" @attribute)
(decorator (identifier) @attribute)
(decorator (attribute) @attribute)
(decorator (attribute object: (identifier) @attribute attribute: (identifier) @attribute))
(decorator (call function: (identifier) @attribute))
(decorator (call function: (attribute) @attribute))
(decorator (call function: (attribute object: (identifier) @attribute attribute: (identifier) @attribute)))

; Modules named in imports.
(import_statement name: (dotted_name (identifier) @module))
(import_statement name: (aliased_import name: (dotted_name (identifier) @module)))
(import_from_statement module_name: (dotted_name (identifier) @module))
(future_import_statement "__future__" @module)

; f-strings: the replacement field is code, not string; format spec and conversion
; are escapes.
(interpolation) @variable
(interpolation "{" @punctuation "}" @punctuation)
(format_specifier) @string.escape
(type_conversion) @string.escape

; Function and lambda parameters at their declaration (uses in the body would need scope analysis).
(parameters (identifier) @variable.parameter)
(parameters (typed_parameter (identifier) @variable.parameter))
(parameters (default_parameter name: (identifier) @variable.parameter))
(parameters (typed_default_parameter name: (identifier) @variable.parameter))
(parameters (list_splat_pattern (identifier) @variable.parameter))
(parameters (dictionary_splat_pattern (identifier) @variable.parameter))
(parameters (typed_parameter (list_splat_pattern (identifier) @variable.parameter)))
(parameters (typed_parameter (dictionary_splat_pattern (identifier) @variable.parameter)))
(lambda_parameters (identifier) @variable.parameter)
(lambda_parameters (default_parameter name: (identifier) @variable.parameter))
(lambda_parameters (list_splat_pattern (identifier) @variable.parameter))
(lambda_parameters (dictionary_splat_pattern (identifier) @variable.parameter))

; self and cls, last so they win over the call and constructor patterns.
((identifier) @variable.builtin
 (#any-of? @variable.builtin "self" "cls"))

; A function declared directly in a class is a method, including decorated
; and async definitions. Nested closures use the ordinary function role.
(class_definition body: (block (function_definition name: (identifier) @function.method)))
(class_definition body: (block (decorated_definition definition:
  (function_definition name: (identifier) @function.method))))
((class_definition body: (block (expression_statement
   (assignment left: (identifier) @constant))))
 (#match? @constant "^[A-Z][A-Z0-9_]+$"))

; First literal string statements in a module or definition are documentation.
; f-strings and byte strings cannot be Python docstrings.
((module . (comment)* . (expression_statement (string (string_start) @_doc) @comment.documentation))
 (#not-match? @_doc "^[fFbB]|^[rR][fFbB]"))
((class_definition body: (block . (comment)* .
  (expression_statement (string (string_start) @_doc) @comment.documentation)))
 (#not-match? @_doc "^[fFbB]|^[rR][fFbB]"))
((function_definition body: (block . (comment)* .
  (expression_statement (string (string_start) @_doc) @comment.documentation)))
 (#not-match? @_doc "^[fFbB]|^[rR][fFbB]"))

; Conventional standard-library module qualifiers and their direct functions.
; Do not recolour unqualified local names as module references.
((attribute object: (identifier) @module)
 (#any-of? @module "asyncio" "json" "re" "dataclasses" "functools" "pathlib" "typing"
   "hashlib" "os" "tempfile" "contextlib" "threading" "logging" "collections" "enum" "itertools" "time"))
((call function: (attribute object: (identifier) @_module attribute: (identifier) @function))
 (#any-of? @_module "asyncio" "json" "re" "dataclasses" "functools" "pathlib" "typing"
   "hashlib" "os" "tempfile" "contextlib" "threading" "logging" "collections" "enum" "itertools" "time"))

; Public standard-library named imports with unambiguous declaration kinds.
((import_from_statement module_name: (dotted_name) @_module name: (dotted_name (identifier) @function))
 (#any-of? @_module "dataclasses" "functools" "contextlib" "itertools")
 (#any-of? @function "asdict" "astuple" "dataclass" "field" "fields" "replace" "lru_cache" "cache"
   "wraps" "partial" "reduce" "contextmanager" "asynccontextmanager" "groupby" "chain" "product"))
((import_from_statement module_name: (dotted_name) @_module name: (dotted_name (identifier) @type))
 (#any-of? @_module "datetime" "collections")
 (#any-of? @type "date" "datetime" "time" "timedelta" "timezone" "defaultdict" "deque" "namedtuple"))
((attribute object: (identifier) @type)
 (#any-of? @type "datetime" "timezone" "timedelta"))
((call function: (identifier) @type)
 (#any-of? @type "datetime" "timezone" "timedelta" "defaultdict" "deque"))
((attribute object: (identifier) @_module attribute: (identifier) @type)
 (#any-of? @_module "asyncio" "tempfile" "threading" "pathlib" "typing" "collections" "datetime")
 (#any-of? @type "Task" "TaskGroup" "Lock" "RLock" "Semaphore" "Event" "Queue" "Future" "TemporaryDirectory"
   "NamedTemporaryFile" "Path" "PurePath" "Thread" "Protocol" "TypeVar" "Counter" "OrderedDict" "defaultdict"))

; An assignment of a TypeVar creates a type symbol. Generic base class arguments
; and annotation arguments also refer to types rather than constant values.
((assignment left: (identifier) @type right: (call function: (identifier) @_typevar))
 (#any-of? @_typevar "TypeVar" "ParamSpec" "TypeVarTuple"))
((subscript value: (identifier) @_generic subscript: (identifier) @type)
 (#any-of? @_generic "Generic" "Protocol"))
((type (list (identifier) @type)) (#match? @type "^[A-Z]"))
((type (binary_operator left: (identifier) @type "|")) (#match? @type "^[A-Z]"))
((type (binary_operator "|" right: (identifier) @type)) (#match? @type "^[A-Z]"))
; The common closure factory returns its immediately preceding definition.
((block (function_definition name: (identifier) @_defined)
  . (return_statement (identifier) @function))
 (#eq? @_defined @function))
((identifier) @variable.builtin (#eq? @variable.builtin "__name__"))
((attribute attribute: (identifier) @property) (#eq? @property "__name__"))
(ellipsis) @constant.builtin
(case_pattern "_" @keyword)

; A regex passed to the standard re compiler and matching functions is regex
; content, while its Python quote delimiters remain ordinary string tokens.
((call function: (attribute object: (identifier) @_re attribute: (identifier) @_regex_function)
  arguments: (argument_list . (string (string_content) @string.regex)))
 (#eq? @_re "re")
 (#any-of? @_regex_function "compile" "match" "fullmatch" "search" "findall" "finditer" "split" "sub" "subn"))
