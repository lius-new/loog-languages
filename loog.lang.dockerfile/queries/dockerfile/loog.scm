; Dockerfile instruction operands. Variables retain the complete expansion,
; including the sigil, so declarations and references share one color.
(path) @string
(image_spec) @string
(image_tag ":" @string)
(image_digest "@" @string)
(image_alias) @variable
(unquoted_string) @string
(arg_instruction name: (unquoted_string) @variable)
(env_pair name: (unquoted_string) @variable)
(label_pair key: (_) @property)
(user_instruction ":" @string)
((user_instruction user: (unquoted_string) @number)
  (#match? @number "^[0-9]+$"))
((user_instruction group: (unquoted_string) @number)
  (#match? @number "^[0-9]+$"))
((arg_instruction default: (unquoted_string) @number)
  (#match? @number "^[0-9]+$"))
((env_pair value: (unquoted_string) @number)
  (#match? @number "^[0-9]+$"))
(line_continuation) @string.escape
(escape_sequence) @string.escape
(shell_single_quoted_string) @string
(shell_double_quoted_string) @string
(shell_operator) @operator
(expansion) @variable
(expansion ["$" "{" "}"] @variable)
(expansion (variable) @variable)
((expansion "$" @variable.builtin (variable) @variable.builtin @_name)
  (#match? @_name "^(BUILDPLATFORM|TARGETPLATFORM|BUILDOS|TARGETOS|BUILDARCH|TARGETARCH|BUILDVARIANT|TARGETVARIANT)$"))
((expansion "$" @variable.builtin "{" @variable.builtin (variable) @variable.builtin @_name "}" @variable.builtin)
  (#match? @_name "^(BUILDPLATFORM|TARGETPLATFORM|BUILDOS|TARGETOS|BUILDARCH|TARGETARCH|BUILDVARIANT|TARGETVARIANT)$"))

; Generic build options and mount keys are structurally distinct from commands.
(param "--" @attribute name: (param_name) @attribute value: (param_value) @string)
(mount_param "--" @attribute "mount" @attribute)
(mount_param_param key: (mount_key) @property value: (mount_value) @string)
((param name: (param_name) @_name value: (param_value) @variable)
  (#eq? @_name "from")
  (#match? @variable "^[A-Za-z][A-Za-z0-9_.-]*$"))
((param name: (param_name) @_name value: (param_value) @number)
  (#eq? @_name "from")
  (#match? @number "^[0-9]+$"))
((param name: (param_name) @_name value: (param_value) @variable.builtin)
  (#eq? @_name "platform")
  (#match? @variable.builtin "^[$][{]?(BUILDPLATFORM|TARGETPLATFORM|BUILDOS|TARGETOS|BUILDARCH|TARGETARCH|BUILDVARIANT|TARGETVARIANT)[}]?$"))
((param name: (param_name) @_name value: (param_value) @number)
  (#match? @_name "^(retries|interval|timeout|start-period|start-interval)$")
  (#match? @number "^[0-9]+[smh]?$"))
(port_number) @number
(expose_port "/" @punctuation (port_protocol) @constant.builtin)
((signal_value) @constant.builtin
  (#match? @constant.builtin "^SIG[A-Z0-9]+$"))
((signal_value) @number
  (#match? @number "^[0-9]+$"))
(heredoc_end) @tag
(heredoc_marker) @tag
