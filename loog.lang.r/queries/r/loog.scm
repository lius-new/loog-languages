; Semantic supplement to the upstream R highlight query.

; Documentation and conventional constants.
((comment) @comment.documentation
 (#match? @comment.documentation "^#'"))
((identifier) @constant
 (#match? @constant "^[A-Z][A-Z0-9_]+$"))
((identifier) @constant.builtin
 (#any-of? @constant.builtin "T" "F" "pi"))
((identifier) @variable.builtin
 (#any-of? @variable.builtin "letters" "LETTERS" "month.name" "month.abb"
   "mtcars" "iris" "airquality" "women" "trees" "cars" "pressure" "faithful" "PlantGrowth" "ToothGrowth"))
[(dots) (dot_dot_i)] @variable.builtin

; Formal arguments differ from named call arguments and list/data-frame tags.
(parameters (parameter name: (dots) @variable.parameter))
(parameters (parameter name: (dot_dot_i) @variable.parameter))
(arguments (argument name: [(identifier) (string)] @property))

; Members and callable members.
(extract_operator rhs: (identifier) @property)
(extract_operator rhs: (string) @property)
(call function: (extract_operator rhs: (identifier) @function.method))

; Definitions, including S3 generic.class method names and lambda syntax.
(binary_operator
 lhs: (identifier) @function
 operator: ["<-" "<<-" "="]
 rhs: (function_definition))
(binary_operator
 lhs: (function_definition)
 operator: ["->" "->>"]
 rhs: (identifier) @function)
((binary_operator
 lhs: (identifier) @function.method
 operator: ["<-" "<<-" "="]
 rhs: (function_definition))
 (#match? @function.method "^(print|summary|format|plot|predict|as\\.data\\.frame|as\\.character|as\\.list|as\\.matrix|as\\.numeric|head|tail|length|names|dim|coef|residuals|fitted|mean|median)\\.[a-zA-Z_.][a-zA-Z0-9_.]*$"))
(function_definition name: "\\" @keyword.function)

; Names of packages loaded as symbols. Use the first unnamed argument or the
; explicit package= argument so other loader options keep their own roles.
((call
 function: (identifier) @_loader
 arguments: (arguments . (argument !name value: (identifier) @module)))
 (#any-of? @_loader "library" "require" "requireNamespace" "loadNamespace"))
((call
 function: (identifier) @_loader
 arguments: (arguments (argument name: (identifier) @_parameter value: (identifier) @module)))
 (#any-of? @_loader "library" "require" "requireNamespace" "loadNamespace")
 (#eq? @_parameter "package"))

; Public functions in R's base and standard packages, in explicit call
; positions. A lexical query cannot resolve shadowed package functions;
; commonly ambiguous third-party names such as filter and lag are omitted
; from the unqualified set. Explicit standard-package qualification is safe.
((call function: (identifier) @function.builtin)
 (#any-of? @function.builtin
  "c" "list" "pairlist" "vector" "numeric" "integer" "double" "character" "logical" "complex"
  "raw" "matrix" "array" "data.frame" "as.data.frame" "as.integer" "as.numeric" "as.double"
  "as.character" "as.logical" "as.Date" "as.POSIXct" "as.POSIXlt" "as.list" "as.matrix"
  "as.vector" "as.factor" "factor" "ordered" "levels" "unlist" "is.data.frame" "is.function"
  "is.na" "is.finite" "is.infinite" "is.nan" "is.null" "isTRUE" "isFALSE" "is.numeric"
  "is.integer" "is.double" "is.character" "is.logical" "is.vector" "is.list" "is.matrix"
  "is.array" "is.factor" "is.object" "is.environment" "is.symbol" "is.atomic" "is.recursive"
  "length" "lengths" "nrow" "ncol" "dim" "dimnames" "names" "rownames" "colnames" "setNames"
  "attributes" "attr" "class" "unclass" "inherits" "structure" "typeof" "mode" "storage.mode"
  "seq" "seq.int" "seq_len" "seq_along" "seq.Date" "rep" "rep_len" "rep.int" "head" "tail"
  "sort" "sort.int" "order" "rank" "unique" "duplicated" "anyDuplicated" "match" "match.arg"
  "setdiff" "intersect" "union" "setequal" "which" "which.min" "which.max" "all" "any" "sum"
  "prod" "min" "max" "mean" "median" "sd" "var" "range" "pmin" "pmax" "quantile" "IQR"
  "lapply" "sapply" "vapply" "tapply" "mapply" "apply" "Map" "Reduce" "Filter" "Find" "Position"
  "aggregate" "split" "unsplit" "do.call" "rbind" "cbind" "merge" "transform" "subset" "with"
  "within" "rowsum" "rowSums" "colSums" "rowMeans" "colMeans" "expand.grid" "outer" "xtabs"
  "table" "prop.table" "weighted.mean" "cor" "cov" "scale" "complete.cases" "na.omit"
  "paste" "paste0" "sprintf" "format" "formatC" "cat" "print" "message" "warning" "stop"
  "stopifnot" "invisible" "return" "force" "forceAndCall" "tryCatch" "try" "conditionMessage"
  "conditionCall" "withCallingHandlers" "signalCondition" "missing" "substitute" "quote"
  "deparse" "eval" "evalq" "parse" "expression" "formals" "body" "environment" "new.env"
  "get" "assign" "exists" "ls" "rm" "identity" "typeof" "library" "require" "source"
  "suppressPackageStartupMessages" "requireNamespace" "loadNamespace" "packageVersion"
  "system.file" "sys.nframe" "on.exit" "tempdir" "tempfile" "dir.create" "file.path"
  "file.exists" "file.info" "file.remove" "list.files" "normalizePath" "getwd" "setwd"
  "read.csv" "write.csv" "read.table" "write.table" "readLines" "writeLines" "unlink"
  "save" "load" "saveRDS" "readRDS" "connection" "file" "url" "close" "open" "readBin" "writeBin"
  "ifelse" "switch" "is.element" "grepl" "grep" "sub" "gsub" "regexpr" "gregexpr" "strsplit"
  "toupper" "tolower" "nchar" "substr" "substring" "nzchar" "trimws" "chartr" "startsWith"
  "endsWith" "encodeString" "utf8ToInt" "intToUtf8" "enc2utf8" "log" "log10" "log2" "exp"
  "sqrt" "abs" "round" "signif" "floor" "ceiling" "trunc" "sign" "sin" "cos" "tan" "asin"
  "acos" "atan" "atan2" "sample" "sample.int" "set.seed" "runif" "rnorm" "dnorm" "pnorm" "qnorm"
  "rbinom" "dbinom" "rpois" "dpois" "rexp" "rgamma" "cumsum" "cumprod" "cummax" "cummin"
  "diff" "p.adjust" "lm" "glm" "predict" "residuals" "fitted" "coef" "coefficients" "model.matrix"
  "model.frame" "anova" "summary" "confint" "lm.fit" "fitted.values" "formula" "terms"
  "optim" "optimise" "optimize" "uniroot" "integrate" "approx" "spline" "ecdf" "hist"
  "png" "jpeg" "pdf" "svg" "dev.off" "dev.cur" "dev.new" "par" "plot" "barplot" "lines"
  "points" "title" "legend" "axis" "text" "abline" "boxplot" "image" "contour" "matplot"
  "setClass" "setGeneric" "setMethod" "new" "representation" "standardGeneric" "UseMethod"
  "NextMethod" "getMethod" "methods" "slot" "slotNames" "is" "as" "show"))
((call function: (namespace_operator lhs: (identifier) @_package rhs: (identifier) @function.builtin))
 (#any-of? @_package "base" "stats" "utils" "graphics" "grDevices" "methods" "datasets" "tools"))
(return) @function.builtin

; Function-valued arguments: use positional slots only when unnamed, or the
; conventional explicitly named FUN parameter on known higher-order functions.
((call
 function: (identifier) @_higher
 arguments: (arguments . (argument !name value: (identifier) @function)))
 (#any-of? @_higher "do.call" "Map" "Reduce" "Filter" "Find" "Position" "mapply"))
((call
 function: (identifier) @_higher
 arguments: (arguments . (argument !name) . (comma) . (argument !name value: (identifier) @function)))
 (#any-of? @_higher "lapply" "sapply" "vapply"))
((call
 function: (identifier) @_higher
 arguments: (arguments . (argument !name) . (comma) . (argument !name) . (comma)
   . (argument !name value: (identifier) @function)))
 (#any-of? @_higher "apply" "tapply"))
((call
 function: (identifier) @_higher
 arguments: (arguments (argument name: (identifier) @_formal value: (identifier) @function)))
 (#any-of? @_higher "aggregate" "lapply" "sapply" "vapply" "tapply" "apply" "mapply" "by" "ave")
 (#eq? @_formal "FUN"))
((call
 function: (identifier) @_higher
 arguments: (arguments . (argument !name value: (identifier) @function.builtin)))
 (#any-of? @_higher "do.call" "Map" "Reduce" "Filter" "Find" "Position" "mapply")
 (#any-of? @function.builtin "c" "list" "rbind" "cbind" "sum" "mean" "min" "max" "median" "sd"
   "length" "nrow" "ncol" "identity" "paste" "paste0" "as.numeric" "as.character" "as.integer" "print"))
((call
 function: (identifier) @_higher
 arguments: (arguments . (argument !name) . (comma) . (argument !name value: (identifier) @function.builtin)))
 (#any-of? @_higher "lapply" "sapply" "vapply")
 (#any-of? @function.builtin "c" "list" "rbind" "cbind" "sum" "mean" "min" "max" "median" "sd"
   "length" "nrow" "ncol" "identity" "paste" "paste0" "as.numeric" "as.character" "as.integer" "print"))
((call
 function: (identifier) @_higher
 arguments: (arguments . (argument !name) . (comma) . (argument !name) . (comma)
   . (argument !name value: (identifier) @function.builtin)))
 (#any-of? @_higher "apply" "tapply")
 (#any-of? @function.builtin "c" "list" "rbind" "cbind" "sum" "mean" "min" "max" "median" "sd"
   "length" "nrow" "ncol" "identity" "paste" "paste0" "as.numeric" "as.character" "as.integer" "print"))
((call
 function: (identifier) @_higher
 arguments: (arguments (argument name: (identifier) @_formal value: (identifier) @function.builtin)))
 (#any-of? @_higher "aggregate" "lapply" "sapply" "vapply" "tapply" "apply" "mapply" "by" "ave")
 (#eq? @_formal "FUN")
 (#any-of? @function.builtin "c" "list" "rbind" "cbind" "sum" "mean" "min" "max" "median" "sd"
   "length" "nrow" "ncol" "identity" "paste" "paste0" "as.numeric" "as.character" "as.integer" "print"))
