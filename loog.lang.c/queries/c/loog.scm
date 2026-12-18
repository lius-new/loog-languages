; C-specific classification supplement, loaded after tree-sitter-c's query.
; General patterns precede more specific patterns of the same source range.

; Preserve the conventional spelling of constants while using syntax to
; recognize actual declarators and function-like macros in context.
((identifier) @constant
  (#match? @constant "^_*[A-Z][A-Z0-9_]*$"))
((preproc_arg) @constant
  (#match? @constant "^_*[A-Z][A-Z0-9_]*$"))
(enumerator name: (identifier) @constant)
(preproc_def name: (identifier) @constant)
(preproc_ifdef name: (identifier) @constant)
(preproc_elifdef name: (identifier) @constant)
(preproc_defined (identifier) @constant)

(declaration declarator: (identifier) @variable)
(init_declarator declarator: (identifier) @variable)
(pointer_declarator declarator: (identifier) @variable)
(array_declarator declarator: (identifier) @variable)

(function_declarator declarator: (identifier) @function)
(call_expression function: (identifier) @function)
((call_expression function: (identifier) @function.macro)
  (#match? @function.macro "^_*[A-Z][A-Z0-9_]*$"))
(preproc_function_def name: (identifier) @function.macro)
(preproc_params (identifier) @variable.parameter)

; Common standard C library functions and library function-like macros.
((call_expression function: (identifier) @function.builtin)
  (#any-of? @function.builtin
    "_Exit" "abort" "abs" "aligned_alloc" "at_quick_exit" "atexit" "atof" "atoi"
    "atol" "atoll" "bsearch" "calloc" "clearerr" "clock" "ctime" "difftime" "div"
    "exit" "fclose" "feof" "ferror" "fflush" "fgetc" "fgetpos" "fgets"
    "fopen" "fprintf" "fputc" "fputs" "fread" "free" "freopen" "fscanf"
    "fseek" "fsetpos" "ftell" "fwrite" "getc" "getchar" "getenv" "gmtime"
    "isalnum" "isalpha" "isblank" "iscntrl" "isdigit" "isgraph" "islower"
    "isprint" "ispunct" "isspace" "isupper" "isxdigit" "labs" "ldiv" "llabs" "lldiv"
    "localeconv" "localtime" "longjmp" "malloc" "mblen" "mbstowcs" "mbtowc"
    "memchr" "memcmp" "memcpy" "memmove" "memset" "mktime" "perror" "printf"
    "putc" "putchar" "puts" "qsort" "quick_exit" "raise" "rand" "realloc" "remove"
    "rename" "rewind" "scanf" "setbuf" "setlocale" "setvbuf" "signal" "snprintf" "sprintf"
    "srand" "sscanf" "strcat" "strchr" "strcmp" "strcoll" "strcpy" "strcspn"
    "strerror" "strftime" "strlen" "strncat" "strncmp" "strncpy" "strpbrk"
    "strrchr" "strspn" "strstr" "strtod" "strtof" "strtok" "strtol" "strtold"
    "strtoll" "strtoul" "strtoull" "strxfrm" "system" "time" "tmpfile" "tmpnam"
    "tolower" "toupper" "ungetc" "vfprintf" "vfscanf" "vprintf" "vscanf"
    "vsnprintf" "vsprintf" "vsscanf" "wcstombs" "wctomb"))
((call_expression function: (identifier) @function.builtin)
  (#match? @function.builtin "^(acos|acosh|asin|asinh|atan|atan2|atanh|cbrt|ceil|copysign|cos|cosh|erf|erfc|exp|exp2|expm1|fabs|fdim|floor|fma|fmax|fmin|fmod|frexp|hypot|ilogb|ldexp|lgamma|llrint|llround|log|log10|log1p|log2|logb|lrint|lround|modf|nan|nearbyint|nextafter|nexttoward|pow|remainder|remquo|rint|round|scalbln|scalbn|sin|sinh|sqrt|tan|tanh|tgamma|trunc)(f|l)?$"))
((call_expression function: (identifier) @function.builtin)
  (#match? @function.builtin "^__builtin_[A-Za-z0-9_]+$"))
((call_expression function: (identifier) @function.macro)
  (#any-of? @function.macro "assert" "offsetof" "va_arg" "va_copy" "va_end" "va_start"
    "atomic_init" "atomic_is_lock_free" "setjmp" "fpclassify" "isfinite" "isinf" "isnan"
    "isnormal" "signbit" "__VA_OPT__"))
(offsetof_expression "offsetof" @function.macro)

; Named constants and predefined variables with a meaning supplied by C or
; its standard environment, including inttypes format-specifier macros.
[(null) (true) (false)] @constant.builtin
([(identifier) (preproc_arg)] @constant.builtin
  (#any-of? @constant.builtin
    "EOF" "EXIT_FAILURE" "EXIT_SUCCESS" "BUFSIZ" "FOPEN_MAX" "FILENAME_MAX"
    "SEEK_SET" "SEEK_CUR" "SEEK_END" "TMP_MAX" "RAND_MAX" "CHAR_BIT" "CHAR_MIN"
    "CHAR_MAX" "SCHAR_MIN" "SCHAR_MAX" "UCHAR_MAX" "SHRT_MIN" "SHRT_MAX" "USHRT_MAX"
    "INT_MIN" "INT_MAX" "UINT_MAX" "LONG_MIN" "LONG_MAX" "ULONG_MAX" "LLONG_MIN"
    "LLONG_MAX" "ULLONG_MAX" "SIZE_MAX" "PTRDIFF_MIN" "PTRDIFF_MAX" "SIG_ATOMIC_MIN"
    "SIG_ATOMIC_MAX" "WCHAR_MIN" "WCHAR_MAX" "WINT_MIN" "WINT_MAX" "CLOCKS_PER_SEC"
    "__DATE__" "__FILE__" "__LINE__" "__TIME__" "__STDC__" "__STDC_VERSION__"
    "__STDC_HOSTED__" "__STDC_NO_ATOMICS__" "__STDC_NO_THREADS__" "__STDC_NO_VLA__"
    "_WIN32" "_WIN64" "_MSC_VER" "__MINGW32__" "__MINGW64__" "__GNUC__"
    "__GNUC_MINOR__" "__clang__" "__APPLE__" "__linux__"))
([(identifier) (preproc_arg)] @constant.builtin
  (#match? @constant.builtin "^U?INT(8|16|32|64|_LEAST(8|16|32|64)|_FAST(8|16|32|64)|MAX|PTR)_(MIN|MAX)$"))
([(identifier) (preproc_arg)] @constant.builtin
  (#match? @constant.builtin "^(PRI[diouxX]|SCN[dioux])((LEAST|FAST)?(8|16|32|64)|MAX|PTR)$"))
([(identifier) (preproc_arg)] @variable.builtin
  (#any-of? @variable.builtin "stdin" "stdout" "stderr" "errno" "__func__"))
((identifier) @variable.parameter
  (#eq? @variable.parameter "__VA_ARGS__"))

; Literals, escapes, and simple preprocessor values. Complex replacements
; are parsed independently using the macro-body injection query.
(char_literal) @string
(escape_sequence) @string.escape
((preproc_arg) @number
  (#match? @number "^(0[xX][0-9a-fA-F]+|0[bB][01]+|[0-9][0-9.]*([eE][+-]?[0-9]+)?)[uUlLfF]*$"))
((preproc_arg) @string
  (#match? @string "^\"[^\"]*\"$"))
((preproc_arg) @constant.builtin
  (#any-of? @constant.builtin "NULL" "true" "false"))
((preproc_function_def parameters: (preproc_params (identifier) @_parameter)
   value: (preproc_arg) @variable.parameter)
  (#eq? @_parameter @variable.parameter))
((preproc_function_def parameters: (preproc_params "...")
   value: (preproc_arg) @variable.parameter)
  (#eq? @variable.parameter "__VA_ARGS__"))

; Language operators, including member access and the conditional colon.
"sizeof" @operator
(alignof_expression ["alignof" "_alignof" "_Alignof" "__alignof" "__alignof__"] @operator)
(preproc_defined "defined" @operator)
(field_expression operator: ["." "->"] @operator)
(conditional_expression ["?" ":"] @operator)
((ERROR) @operator
  (#any-of? @operator "#" "##"))

; Keywords and specifiers that are absent from the upstream query.
["goto" "register" "auto" "restrict" "_Atomic" "_Generic" "_Noreturn" "noreturn"
 "alignas" "_Alignas" "asm" "__asm__" "thread_local" "__thread" "__inline"
 "__inline__" "__restrict__" "__extension__" "constexpr" "#elifdef" "#elifndef"] @keyword
(storage_class_specifier) @keyword
(type_qualifier) @keyword
(alignas_qualifier ["alignas" "_Alignas"] @keyword)
["[[" "]]"] @punctuation

; Standard scalar and library types. Reserved primitive names can also appear
; as identifier nodes during error recovery (for example, after a missing quote).
(primitive_type) @type.builtin
(sized_type_specifier ["unsigned" "signed" "long" "short"] @type.builtin)
([(identifier) (preproc_arg)] @type.builtin
  (#any-of? @type.builtin "void" "char" "int" "short" "long" "signed" "unsigned" "float" "double" "_Bool"))
([(type_identifier) (preproc_arg)] @type.builtin
  (#any-of? @type.builtin "size_t" "ssize_t" "ptrdiff_t" "intptr_t" "uintptr_t"
    "intmax_t" "uintmax_t" "int8_t" "int16_t" "int32_t" "int64_t" "uint8_t"
    "uint16_t" "uint32_t" "uint64_t" "wchar_t" "wint_t" "char16_t" "char32_t"
    "bool" "FILE" "va_list" "sig_atomic_t" "off_t" "time_t" "clock_t" "max_align_t"
    "mbstate_t" "jmp_buf" "fenv_t" "fexcept_t" "div_t" "ldiv_t" "lldiv_t"))
([(type_identifier) (preproc_arg)] @type.builtin
  (#match? @type.builtin "^u?int_(least|fast)(8|16|32|64)_t$"))

; A declaration modifier macro immediately before a type may be recovered
; by the parser as a type plus a single unexpected identifier.
((function_definition type: (type_identifier) @constant
   . (ERROR . (identifier) @type .)
   declarator: (function_declarator))
  (#match? @constant "^_*[A-Z][A-Z0-9_]*$")
  (#match? @type "^[A-Za-z_][A-Za-z0-9_]*$"))

; Attribute specifiers and their names, not ordinary call expressions.
(attribute_specifier ["__attribute__" "__attribute"] @attribute)
(attribute_specifier (argument_list (call_expression function: (identifier) @attribute)))
(attribute_specifier (argument_list (identifier) @attribute))
(attribute_specifier (argument_list (parenthesized_expression (identifier) @attribute)))
(attribute_specifier (argument_list (parenthesized_expression
  (call_expression function: (identifier) @attribute))))
(ms_declspec_modifier "__declspec" @attribute)
(ms_declspec_modifier (identifier) @attribute)
(attribute name: (identifier) @attribute)
(attribute prefix: (identifier) @module)

((comment) @comment.documentation
  (#match? @comment.documentation "^(///|//!|/\\*[*!][^/])"))

; Parameter declarations, including pointer and function-pointer declarators.
; Full references require symbol/scope resolution and retain the variable role.
(parameter_declaration declarator: (identifier) @variable.parameter)
(parameter_declaration declarator: (_ declarator: (identifier) @variable.parameter))
(parameter_declaration declarator: (_ declarator: (_ declarator: (identifier) @variable.parameter)))
(parameter_declaration declarator: (function_declarator declarator: (parenthesized_declarator (pointer_declarator declarator: (identifier) @variable.parameter))))
