; The existing Nginx grammar owns the argument and quote boundaries. Only
; independent option assignments and interpolated strings need finer ranges.
((value) @injection.content
 (#match? @injection.content "^[A-Za-z_][A-Za-z0-9_-]*=")
 (#set! injection.language "nginx_argument"))
((value) @injection.content
 (#match? @injection.content "^=[0-9]+$")
 (#set! injection.language "nginx_argument"))
((value) @injection.content
 (#match? @injection.content "\\$[A-Za-z_{0-9]")
 (#not-match? @injection.content "^[A-Za-z_][A-Za-z0-9_-]*=")
 (#set! injection.language "nginx_argument"))
((string_literal) @injection.content
 (#set! injection.language "nginx_argument"))
((quoted_string_literal) @injection.content
 (#set! injection.language "nginx_argument"))
((condition) @injection.content
 (#match? @injection.content "^\\(\\s*\\$[A-Za-z_][A-Za-z0-9_]*\\s+!?~\\*?\\s+[^\\s'\"]+\\s*\\)$")
 (#set! injection.language "nginx_argument"))
