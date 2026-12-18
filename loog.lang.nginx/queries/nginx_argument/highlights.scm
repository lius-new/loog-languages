[(single_quoted) (double_quoted) (expanded) (option)] @string
(option_name) @attribute
(option "=" @operator)
(status_code "=" @operator)
(condition_expression ["(" ")"] @punctuation)
(condition_operator) @operator
(regex_argument) @string.regex
(option_content ":" @punctuation)
(number) @number
(escape_sequence) @string.escape
(variable_reference) @variable
((variable_reference) @variable.builtin
 (#match? @variable.builtin "^\\$(?:[0-9]+|host|uri|args|arg_.*|binary_remote_addr|body_bytes_sent|bytes_sent|connection|connection_requests|connection_time|content_length|content_type|document_root|document_uri|hostname|https|is_args|limit_rate|msec|nginx_version|pid|pipe|query_string|remote_addr|remote_port|remote_user|request|request_body|request_body_file|request_completion|request_filename|request_id|request_length|request_method|request_time|request_uri|scheme|server_addr|server_name|server_port|server_protocol|status|time_iso8601|time_local|http_[A-Za-z0-9_]+|sent_http_[A-Za-z0-9_]+|upstream_[A-Za-z0-9_]+|proxy_add_x_forwarded_for|proxy_host|proxy_port|cookie_[A-Za-z0-9_]+)$"))
((option (option_name) @_option (option_content (option_word) @variable))
 (#any-of? @_option "zone" "keys_zone"))
