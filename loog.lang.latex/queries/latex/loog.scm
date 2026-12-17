; Loog supplement to the upstream (Helix) latex highlights.scm, which comes first; this file wins ties.
; Structural commands (environments, definitions, sectioning, \item) are keywords, environment
; names and package or class names are modules, and control symbols such as \% \& \_ \{ are
; escapes instead of commands.

(begin command: _ @keyword)
(end command: _ @keyword)
(begin name: (curly_group_text (text) @module))
(end name: (curly_group_text (text) @module))

(new_command_definition command: _ @keyword)
(old_command_definition command: _ @keyword)
(let_command_definition command: _ @keyword)
(environment_definition command: _ @keyword)
(theorem_definition command: _ @keyword)
(paired_delimiter_definition command: _ @keyword)

(title_declaration command: _ @keyword)
(author_declaration command: _ @keyword)
(chapter command: _ @keyword)
(part command: _ @keyword)
(section command: _ @keyword)
(subsection command: _ @keyword)
(subsubsection command: _ @keyword)
(paragraph command: _ @keyword)
(subparagraph command: _ @keyword)

"\\item" @keyword

(class_include path: (curly_group_path path: (path) @module))
(package_include paths: (curly_group_path_list path: (path) @module))

((command_name) @string.escape
 (#match? @string.escape "^\\\\[%$&#_{},;:!>*|/@ ]$"))
