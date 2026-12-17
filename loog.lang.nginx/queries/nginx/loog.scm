; Supplements the upstream tree-sitter-nginx query (queries/nginx/highlights.scm), which
; comes before this file, so for equal ranges these patterns win.
; Upstream colours a directive name as a constant when it is a `directive` and as an
; attribute when the grammar parses it as an `attribute` (most directives inside http {}),
; so the same kind of word is coloured differently depending on a parse detail.
;   - directive names are functions, and block names (http, server, upstream, ...) keywords
;   - `default` and the empty `''` key of a map block
;   - header names of add_header / proxy_set_header are types
;   - a regular-expression location (~ and ~*) route is a regex

(keyword) @function

((keyword) @keyword
  (#any-of? @keyword "events" "http" "server" "upstream" "stream" "mail" "types" "limit_except" "geo" "split_clients" "match" "charset_map" "map" "if"))
(directive (keyword) @keyword (block))
(attribute (keyword) @keyword (block))

((keyword) @constant.builtin (#eq? @constant.builtin "default"))
((keyword) @string (#eq? @string "''"))

((value) @function (#any-of? @function "least_conn" "ip_hash" "least_time"))

(_ (keyword) @_directive . (value) @type
  (#match? @_directive "^(add_header|add_trailer|proxy_set_header|proxy_hide_header|proxy_pass_header|fastcgi_hide_header|fastcgi_pass_header|uwsgi_hide_header|scgi_hide_header|grpc_hide_header|proxy_ignore_headers)$"))

((location_modifier) @_modifier . (location_route) @string.regex
  (#match? @_modifier "^~\\*?$"))

; $name variables are plain alue nodes (or ar in map blocks); the fallback treats them as parameters
((value) @variable.parameter (#match? @variable.parameter "^\\$"))
((var) @variable.parameter (#match? @variable.parameter "^\\$"))
