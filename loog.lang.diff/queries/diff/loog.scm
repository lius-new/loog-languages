; Loog supplement to the upstream diff highlights.scm (it comes first, this file wins ties).
; Deleted lines inside a hunk are keywords (red) instead of comments, so they read as
; the counterpart of the green added lines; deletions outside a hunk (commit message
; bullets) stay comments. File names are blue instead of the green of added lines, the
; hunk header gets numbers for its line ranges, and git's "No newline" marker is a comment.

(changes (deletion) @keyword)
(changes (deletion "-" @keyword))
(changes (addition ["+" "++" "+++" "++++"] @string))

; A unified fragment can start directly with a location header, without a diff command.
(source
  (location)
  . [
    (context)
    (deletion ["-" "--" "---" "----"] @keyword) @keyword
    (addition ["+" "++" "+++" "++++"] @string)
  ]+)

(command "diff" @keyword (argument) @attribute)
(file_change) @keyword
(binary_change) @keyword
(similarity) @keyword

(filename) @function.builtin

(location "@@" @punctuation)
(linerange) @number

((context) @comment
 (#match? @comment "^\\\\ No newline"))
