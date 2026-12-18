; Supplements the upstream tree-sitter-haskell highlights, which come first.
; Upstream's `(variable) @type` (removed by patches/haskell-highlights.patch)
; painted every variable and function as a type; this adds the Prelude's
; standard types, which the built-in highlighter treats as builtin types.

((name) @type.builtin
  (#any-of? @type.builtin
    "Int" "Integer" "Double" "Float" "Bool" "Char" "String" "Word" "Maybe" "Either" "IO"
    "Ordering" "Rational"))

; Module path separators are punctuation; the standalone composition operator
; remains an operator.
(module "." @punctuation)

; Pragmas are compiler attributes, distinct from language control keywords.
(pragma) @attribute

; Booleans are normal data constructors of Bool.
((constructor) @constructor (#any-of? @constructor "True" "False"))

; Standard Prelude functions in unqualified call/reference positions, including
; arguments to higher-order functions. Qualified module names remain distinct.
((apply function: (variable) @function.builtin)
 (#any-of? @function.builtin "abs" "all" "any" "break" "ceiling" "concat" "concatMap" "const" "curry" "cycle" "div" "drop" "dropWhile" "either" "elem" "even" "filter" "flip" "floor" "foldl" "foldr" "fromIntegral" "fst" "head" "id" "init" "last" "length" "lines" "map" "mapM" "mapM_" "max" "maximum" "maybe" "min" "minimum" "mod" "not" "null" "odd" "print" "pure" "putStr" "putStrLn" "read" "recip" "replicate" "return" "reverse" "round" "scanl" "scanr" "sequence" "sequence_" "show" "snd" "span" "splitAt" "tail" "take" "takeWhile" "toInteger" "truncate" "uncurry" "unlines" "unwords" "until" "unzip" "words" "zip" "zip3" "zipWith"))
((apply function: (variable) @_higher argument: (variable) @function.builtin)
 (#any-of? @_higher "all" "any" "break" "concatMap" "comparing" "dropWhile" "either" "filter" "foldl" "foldl'" "foldr" "foldM" "forM" "forM_" "map" "mapM" "mapM_" "maybe" "scanl" "scanr" "sortBy" "sortOn" "span" "takeWhile" "traverse" "traverse_" "until" "zipWith") (#any-of? @function.builtin "abs" "all" "any" "break" "ceiling" "concat" "concatMap" "const" "curry" "cycle" "div" "drop" "dropWhile" "either" "elem" "even" "filter" "flip" "floor" "foldl" "foldr" "fromIntegral" "fst" "head" "id" "init" "last" "length" "lines" "map" "mapM" "mapM_" "max" "maximum" "maybe" "min" "minimum" "mod" "not" "null" "odd" "print" "pure" "putStr" "putStrLn" "read" "recip" "replicate" "return" "reverse" "round" "scanl" "scanr" "sequence" "sequence_" "show" "snd" "span" "splitAt" "tail" "take" "takeWhile" "toInteger" "truncate" "uncurry" "unlines" "unwords" "until" "unzip" "words" "zip" "zip3" "zipWith"))
((apply function: (qualified id: (variable) @_higher) argument: (variable) @function.builtin)
 (#any-of? @_higher "all" "any" "break" "concatMap" "comparing" "dropWhile" "either" "filter" "foldl" "foldl'" "foldr" "foldM" "forM" "forM_" "map" "mapM" "mapM_" "maybe" "scanl" "scanr" "sortBy" "sortOn" "span" "takeWhile" "traverse" "traverse_" "until" "zipWith") (#any-of? @function.builtin "abs" "all" "any" "break" "ceiling" "concat" "concatMap" "const" "curry" "cycle" "div" "drop" "dropWhile" "either" "elem" "even" "filter" "flip" "floor" "foldl" "foldr" "fromIntegral" "fst" "head" "id" "init" "last" "length" "lines" "map" "mapM" "mapM_" "max" "maximum" "maybe" "min" "minimum" "mod" "not" "null" "odd" "print" "pure" "putStr" "putStrLn" "read" "recip" "replicate" "return" "reverse" "round" "scanl" "scanr" "sequence" "sequence_" "show" "snd" "span" "splitAt" "tail" "take" "takeWhile" "toInteger" "truncate" "uncurry" "unlines" "unwords" "until" "unzip" "words" "zip" "zip3" "zipWith"))
((view_pattern expression: (variable) @function.builtin)
 (#any-of? @function.builtin "abs" "all" "any" "break" "ceiling" "concat" "concatMap" "const" "curry" "cycle" "div" "drop" "dropWhile" "either" "elem" "even" "filter" "flip" "floor" "foldl" "foldr" "fromIntegral" "fst" "head" "id" "init" "last" "length" "lines" "map" "mapM" "mapM_" "max" "maximum" "maybe" "min" "minimum" "mod" "not" "null" "odd" "print" "pure" "putStr" "putStrLn" "read" "recip" "replicate" "return" "reverse" "round" "scanl" "scanr" "sequence" "sequence_" "show" "snd" "span" "splitAt" "tail" "take" "takeWhile" "toInteger" "truncate" "uncurry" "unlines" "unwords" "until" "unzip" "words" "zip" "zip3" "zipWith"))
((infix left_operand: (variable) @function.builtin operator: (operator) @_op)
 (#any-of? @function.builtin "abs" "all" "any" "break" "ceiling" "concat" "concatMap" "const" "curry" "cycle" "div" "drop" "dropWhile" "either" "elem" "even" "filter" "flip" "floor" "foldl" "foldr" "fromIntegral" "fst" "head" "id" "init" "last" "length" "lines" "map" "mapM" "mapM_" "max" "maximum" "maybe" "min" "minimum" "mod" "not" "null" "odd" "print" "pure" "putStr" "putStrLn" "read" "recip" "replicate" "return" "reverse" "round" "scanl" "scanr" "sequence" "sequence_" "show" "snd" "span" "splitAt" "tail" "take" "takeWhile" "toInteger" "truncate" "uncurry" "unlines" "unwords" "until" "unzip" "words" "zip" "zip3" "zipWith") (#any-of? @_op "." "$" "<$>" ">>=" "=<<" ">=>" "<=<"))
((infix operator: (operator) @_op right_operand: (variable) @function.builtin)
 (#any-of? @function.builtin "abs" "all" "any" "break" "ceiling" "concat" "concatMap" "const" "curry" "cycle" "div" "drop" "dropWhile" "either" "elem" "even" "filter" "flip" "floor" "foldl" "foldr" "fromIntegral" "fst" "head" "id" "init" "last" "length" "lines" "map" "mapM" "mapM_" "max" "maximum" "maybe" "min" "minimum" "mod" "not" "null" "odd" "print" "pure" "putStr" "putStrLn" "read" "recip" "replicate" "return" "reverse" "round" "scanl" "scanr" "sequence" "sequence_" "show" "snd" "span" "splitAt" "tail" "take" "takeWhile" "toInteger" "truncate" "uncurry" "unlines" "unwords" "until" "unzip" "words" "zip" "zip3" "zipWith") (#any-of? @_op "." "$" "<$>" ">>=" "=<<" ">=>" "<=<"))


; Otherwise is Prelude's Boolean alias, not a function invocation.
((variable) @constant.builtin (#eq? @constant.builtin "otherwise"))

; Imports and exports identify callable lowercase symbols at module boundaries.
(import_name variable: (variable) @function)
(export variable: (variable) @function)

; Function definitions and local value bindings retain their own roles.
(function name: (variable) @function)
(bind name: (variable) @variable)
(signature name: (variable) @function)
(signature names: (binding_list (variable) @function))
(haskell declarations: (declarations (bind name: (variable) @function)))
(haskell (ERROR (bind name: (variable) @function)))
(instance_declarations (bind name: (variable) @function))
(class_declarations (bind name: (variable) @function))

; A binding leaf inside a pattern may be nested several levels below tuples,
; constructor applications, as-patterns and records. Capture that variable
; instead of painting the complete pattern or losing it to a narrower capture.
(function patterns: (patterns [
    (pattern/variable) @variable.parameter
    (as bind: (variable) @variable.parameter)
    (_ [
      (pattern/variable) @variable.parameter
      (as bind: (variable) @variable.parameter)
      (_ [
        (pattern/variable) @variable.parameter
        (as bind: (variable) @variable.parameter)
        (_ [
          (pattern/variable) @variable.parameter
          (as bind: (variable) @variable.parameter)
          (_ [
            (pattern/variable) @variable.parameter
            (as bind: (variable) @variable.parameter)
            (_ [
              (pattern/variable) @variable.parameter
              (as bind: (variable) @variable.parameter)
              (_ [
                (pattern/variable) @variable.parameter
                (as bind: (variable) @variable.parameter)
              ])
            ])
          ])
        ])
      ])
    ])
  ]))
(lambda patterns: (patterns [
    (pattern/variable) @variable.parameter
    (as bind: (variable) @variable.parameter)
    (_ [
      (pattern/variable) @variable.parameter
      (as bind: (variable) @variable.parameter)
      (_ [
        (pattern/variable) @variable.parameter
        (as bind: (variable) @variable.parameter)
        (_ [
          (pattern/variable) @variable.parameter
          (as bind: (variable) @variable.parameter)
          (_ [
            (pattern/variable) @variable.parameter
            (as bind: (variable) @variable.parameter)
            (_ [
              (pattern/variable) @variable.parameter
              (as bind: (variable) @variable.parameter)
              (_ [
                (pattern/variable) @variable.parameter
                (as bind: (variable) @variable.parameter)
              ])
            ])
          ])
        ])
      ])
    ])
  ]))
(function (infix left_operand: [
    (pattern/variable) @variable.parameter
    (as bind: (variable) @variable.parameter)
    (_ [
      (pattern/variable) @variable.parameter
      (as bind: (variable) @variable.parameter)
      (_ [
        (pattern/variable) @variable.parameter
        (as bind: (variable) @variable.parameter)
        (_ [
          (pattern/variable) @variable.parameter
          (as bind: (variable) @variable.parameter)
          (_ [
            (pattern/variable) @variable.parameter
            (as bind: (variable) @variable.parameter)
            (_ [
              (pattern/variable) @variable.parameter
              (as bind: (variable) @variable.parameter)
              (_ [
                (pattern/variable) @variable.parameter
                (as bind: (variable) @variable.parameter)
              ])
            ])
          ])
        ])
      ])
    ])
  ]))
(function (infix right_operand: [
    (pattern/variable) @variable.parameter
    (as bind: (variable) @variable.parameter)
    (_ [
      (pattern/variable) @variable.parameter
      (as bind: (variable) @variable.parameter)
      (_ [
        (pattern/variable) @variable.parameter
        (as bind: (variable) @variable.parameter)
        (_ [
          (pattern/variable) @variable.parameter
          (as bind: (variable) @variable.parameter)
          (_ [
            (pattern/variable) @variable.parameter
            (as bind: (variable) @variable.parameter)
            (_ [
              (pattern/variable) @variable.parameter
              (as bind: (variable) @variable.parameter)
              (_ [
                (pattern/variable) @variable.parameter
                (as bind: (variable) @variable.parameter)
              ])
            ])
          ])
        ])
      ])
    ])
  ]))

; Type variables have distinct roles only within syntactic type contexts.
(type_params [
    (variable) @type
    (_ [
      (variable) @type
      (_ [
        (variable) @type
        (_ (variable) @type)
      ])
    ])
  ])
(type_patterns [
    (variable) @type
    (_ [
      (variable) @type
      (_ [
        (variable) @type
        (_ (variable) @type)
      ])
    ])
  ])
(signature type: [
    (variable) @type
    (_ [
      (variable) @type
      (_ [
        (variable) @type
        (_ [
          (variable) @type
          (_ [
            (variable) @type
            (_ (variable) @type)
          ])
        ])
      ])
    ])
  ])
(type_synonym type: [
    (variable) @type
    (_ [
      (variable) @type
      (_ [
        (variable) @type
        (_ [
          (variable) @type
          (_ [
            (variable) @type
            (_ (variable) @type)
          ])
        ])
      ])
    ])
  ])
(field type: [
    (variable) @type
    (_ [
      (variable) @type
      (_ [
        (variable) @type
        (_ [
          (variable) @type
          (_ [
            (variable) @type
            (_ (variable) @type)
          ])
        ])
      ])
    ])
  ])
(prefix field: [
    (variable) @type
    (_ [
      (variable) @type
      (_ [
        (variable) @type
        (_ [
          (variable) @type
          (_ (variable) @type)
        ])
      ])
    ])
  ])
(field (variable) @type)
(function parameter: (variable) @type)
(function result: (variable) @type)
(apply constructor: (variable) @type)
(apply constructor: (_) argument: (variable) @type)
(forall variables: (quantified_variables [
    (variable) @type
    (_ [
      (variable) @type
      (_ (variable) @type)
    ])
  ]))

; Fields in record patterns are labels, even when named field puns bind values.
(field_name (variable) @property)
