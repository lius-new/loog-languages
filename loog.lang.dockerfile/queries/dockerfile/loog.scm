; Supplements the upstream tree-sitter-dockerfile query (queries/dockerfile/highlights.scm),
; which comes before this file, so for equal ranges these patterns win.
; The grammar exposes instruction flags only as one opaque token (`--chown=1:1`), and the
; body of RUN/CMD as one opaque shell_fragment, so those cannot be split further here.
;   - instruction flags (--from=, --platform=, --interval=) and --mount are attributes
;   - ARG/ENV names and $VAR references are variables (upstream leaves the names plain and
;     marks references as constants when they are upper case)
;   - LABEL keys are properties; version numbers, ports and ARG numbers are numbers

(param) @attribute
(mount_param ["--" "mount"] @attribute)

(arg_instruction name: (unquoted_string) @variable)
(env_pair name: (unquoted_string) @variable)
(expansion (variable) @variable)

(label_pair key: (unquoted_string) @property)

((arg_instruction default: (unquoted_string) @number)
  (#match? @number "^[0-9]+(\\.[0-9]+)*$"))
((env_pair value: (unquoted_string) @number)
  (#match? @number "^[0-9]+(\\.[0-9]+)*$"))
(expose_port) @number

; ARG declares a build parameter; $NAME / ${NAME} uses cannot be told from ENV ones here.
(arg_instruction name: (unquoted_string) @variable.parameter)
