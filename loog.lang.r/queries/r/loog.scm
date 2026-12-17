; Loog supplement to the upstream tree-sitter-r highlights.scm, loaded after it so
; equal ranges resolve to these patterns. It adds roxygen documentation comments,
; `x$field` members, the TRUE/FALSE shorthands T and F, and the package named by
; library()/require().

; `#'` comments are roxygen documentation.
((comment) @comment.documentation
 (#match? @comment.documentation "^#'"))

; `x$name` and `x@slot`: the right-hand side is a member.
(extract_operator rhs: (identifier) @property)

; T and F stand for TRUE and FALSE.
((identifier) @constant.builtin
 (#any-of? @constant.builtin "T" "F"))

; `library(dplyr)`: the argument is a package.
((call
   function: (identifier) @_loader
   arguments: (arguments (argument value: (identifier) @module)))
 (#any-of? @_loader "library" "require" "requireNamespace" "loadNamespace"))
