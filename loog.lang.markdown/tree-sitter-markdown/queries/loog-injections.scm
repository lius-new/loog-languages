; Loog supplement to this folder's injections.scm: front matter is YAML or TOML.
; The YAML and TOML grammars come from loog.lang.yaml and loog.lang.toml.

((minus_metadata) @injection.content
  (#set! injection.language "yaml"))

((plus_metadata) @injection.content
  (#set! injection.language "toml"))
