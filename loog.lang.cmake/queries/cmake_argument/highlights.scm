(generator_expression
  "$<" @punctuation.bracket
  ">" @punctuation.bracket)

(generator_expression ":" @punctuation.delimiter)
(generator_expression "," @punctuation.delimiter)

(operation) @function.builtin
(condition_literal) @number

; Compiler, language and configuration operands are names only when they
; occupy one entire comma-separated segment; arbitrary result text is plain.
((generator_expression
   operation: (operation) @_operation
   (payload_segment . (payload_text) @constant.builtin .))
 (#any-of? @_operation "CONFIG" "C_COMPILER_ID" "CXX_COMPILER_ID" "CUDA_COMPILER_ID"
   "HIP_COMPILER_ID" "OBJC_COMPILER_ID" "OBJCXX_COMPILER_ID" "Fortran_COMPILER_ID"
   "ISPC_COMPILER_ID" "COMPILE_LANGUAGE" "COMPILE_LANG_AND_ID" "LINK_LANGUAGE" "LINK_LANG_AND_ID")
 (#match? @constant.builtin "^[A-Za-z_][A-Za-z0-9_.+\\-]*$"))

; A module capture applies to the whole static target argument, not a
; qualified name appearing inside an unrelated URL or another expression.
(source_file . (target_reference namespace: (namespace) @module) .)
