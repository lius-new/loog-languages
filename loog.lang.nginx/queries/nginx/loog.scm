; Nginx's ordinary directives are function-like configuration commands.
; Block/control headers keep the structural keyword role.
(keyword) @function
((keyword) @keyword
 (#any-of? @keyword "events" "http" "server" "upstream" "stream" "mail" "types" "limit_except" "geo" "split_clients" "match" "charset_map" "map" "if"))
(directive (keyword) @keyword (block))
(attribute (keyword) @keyword (block))
["location" "map" "if"] @keyword

; Unquoted paths, MIME types, domains and ordinary arguments are literal
; configuration text. Exact numbers and flags are subsequently distinguished.
(value) @string
(location_route) @string
(file) @string
[(auto) (level) (constant) (connection_method)] @constant.builtin
((value) @number (#match? @number "^(?:[0-9]+(?:\\.[0-9]+)?|\\.[0-9]+)(?:[kKmMgGtTsmhdwMy]|r/[sm])?$"))
((value) @constant.builtin
 (#any-of? @constant.builtin "auto" "on" "off" "warn" "notice" "debug" "info" "error" "crit" "alert" "emerg" "backup" "down" "ssl" "http2" "always" "nodelay" "timeout" "invalid_header" "non_idempotent" "http_500" "http_502" "http_503" "http_504" "http_403" "http_404" "http_429" "updating"))

; Map entry keys are literal matches, with a distinct default selector. The
; map destination and user-defined variable names remain ordinary variables.
(map (block (attribute (keyword) @string)))
((keyword) @keyword (#eq? @keyword "default"))
((keyword) @string (#eq? @string "''"))
((value) @function (#any-of? @function "least_conn" "ip_hash" "least_time"))
((location_modifier) @_modifier . (location_route) @string.regex
 (#match? @_modifier "^~\\*?$"))
((value) @string.regex (#match? @string.regex "^\\^"))

; Header-name arguments and named cache/limit/format references.
(_ (keyword) @_directive . (value) @attribute
 (#match? @_directive "^(add_header|add_trailer|proxy_set_header|proxy_hide_header|proxy_pass_header|fastcgi_param|fastcgi_hide_header|fastcgi_pass_header|uwsgi_hide_header|scgi_hide_header|grpc_hide_header|proxy_ignore_headers)$"))
(_ (keyword) @_directive . (value) @variable
 (#any-of? @_directive "log_format" "proxy_cache" "upstream"))
((attribute (keyword) @_directive . (value) . (value) @variable)
 (#eq? @_directive "access_log"))

; Exact standard embedded variable spellings and documented families. Custom
; map/set variables remain distinct rather than looking like parameters.
([(value) (var) (variable)] @variable
 (#match? @variable "^\\$(?:\\{[A-Za-z_][A-Za-z0-9_]*\\}|[A-Za-z_][A-Za-z0-9_]*|[0-9]+)$"))
([(value) (var) (variable)] @variable.builtin
 (#match? @variable.builtin "^\\$(?:[0-9]+|host|uri|args|arg_.*|binary_remote_addr|body_bytes_sent|bytes_sent|connection|connection_requests|connection_time|content_length|content_type|document_root|document_uri|host|hostname|https|is_args|limit_rate|msec|nginx_version|pid|pipe|query_string|remote_addr|remote_port|remote_user|request|request_body|request_body_file|request_completion|request_filename|request_id|request_length|request_method|request_time|request_uri|scheme|server_addr|server_name|server_port|server_protocol|status|time_iso8601|time_local|http_[A-Za-z0-9_]+|sent_http_[A-Za-z0-9_]+|upstream_[A-Za-z0-9_]+|proxy_add_x_forwarded_for|proxy_host|proxy_port|cookie_[A-Za-z0-9_]+)$"))

; The second variable in a map declaration is a new user variable.
(map (var) . (var) @variable)

; Structured host ranges for IP endpoints and map regex patterns.
(address) @string
(regex_pattern) @string.regex
