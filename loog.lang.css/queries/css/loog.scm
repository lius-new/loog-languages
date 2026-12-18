; Additional CSS roles. The pinned upstream query is loaded before this file.
; Selector roles and literal roles must be more specific than bare punctuation.

(unit) @number
(color_value) @constant
(color_value "#" @constant)
(universal_selector) @tag
(class_selector (class_name) @type)
(id_selector (id_name) @type)
(pseudo_element_selector (tag_name) @tag)
(pseudo_class_selector (class_name) @function (arguments))
(string_value (escape_sequence) @string.escape)

; CSS-wide values, fixed generic font families, and standardized property
; values. Match the latter in the appropriate declaration or feature query;
; author-defined animation, container, layer and grid names remain identifiers.
((declaration (plain_value) @constant.builtin)
 (#match? @constant.builtin "^(?i:inherit|initial|unset|revert|revert-layer)$"))

((declaration (property_name) @_property (plain_value) @constant.builtin)
 (#match? @_property "^(?i:font|font-family|--[a-z0-9_-]+)$")
 (#match? @constant.builtin "^(?i:serif|sans-serif|monospace|cursive|fantasy|system-ui|ui-serif|ui-sans-serif|ui-monospace|ui-rounded|emoji|math|fangsong)$"))

([(declaration (property_name) @_property (plain_value) @constant.builtin)
  (feature_query (feature_name) @_property (plain_value) @constant.builtin)]
 (#match? @_property "^(?i:display)$")
 (#match? @constant.builtin "^(?i:none|contents|block|inline|flow|flow-root|inline-block|flex|inline-flex|grid|inline-grid|ruby|list-item|table|inline-table|table-row-group|table-header-group|table-footer-group|table-row|table-cell|table-column-group|table-column|table-caption|ruby-base|ruby-text|ruby-base-container|ruby-text-container)$"))

((declaration (property_name) @_property (plain_value) @constant.builtin)
 (#match? @_property "^(?i:position)$")
 (#match? @constant.builtin "^(?i:static|relative|absolute|fixed|sticky)$"))
((declaration (property_name) @_property (plain_value) @constant.builtin)
 (#match? @_property "^(?i:overflow(?:-[xy])?|overflow-inline|overflow-block)$")
 (#match? @constant.builtin "^(?i:visible|hidden|clip|scroll|auto)$"))
((declaration (property_name) @_property (plain_value) @constant.builtin)
 (#match? @_property "^(?i:(?:min-|max-)?(?:width|height|inline-size|block-size)|flex-basis)$")
 (#match? @constant.builtin "^(?i:auto|none|min-content|max-content|fit-content|stretch|content)$"))
((declaration (property_name) @_property (plain_value) @constant.builtin)
 (#match? @_property "^(?i:box-sizing)$")
 (#match? @constant.builtin "^(?i:content-box|border-box)$"))
((declaration (property_name) @_property (plain_value) @constant.builtin)
 (#match? @_property "^(?i:color-scheme)$")
 (#match? @constant.builtin "^(?i:normal|light|dark|only)$"))
((declaration (property_name) @_property (plain_value) @constant.builtin)
 (#match? @_property "^(?i:(?:align|justify|place)-(?:items|self|content))$")
 (#match? @constant.builtin "^(?i:normal|auto|stretch|center|start|end|self-start|self-end|flex-start|flex-end|left|right|baseline|first|last|safe|unsafe|space-between|space-around|space-evenly)$"))
((declaration (property_name) @_property (plain_value) @constant.builtin)
 (#match? @_property "^(?i:flex-direction)$")
 (#match? @constant.builtin "^(?i:row|row-reverse|column|column-reverse)$"))
((declaration (property_name) @_property (plain_value) @constant.builtin)
 (#match? @_property "^(?i:container-type)$")
 (#match? @constant.builtin "^(?i:normal|size|inline-size|scroll-state)$"))
((declaration (property_name) @_property (plain_value) @constant.builtin)
 (#match? @_property "^(?i:(?:border(?:-[a-z-]+)?|outline|outline-style))$")
 (#match? @constant.builtin "^(?i:none|hidden|dotted|dashed|solid|double|groove|ridge|inset|outset|thin|medium|thick)$"))
((declaration (property_name) @_property (plain_value) @constant.builtin)
 (#match? @_property "^(?i:border-collapse)$")
 (#match? @constant.builtin "^(?i:collapse|separate)$"))
((declaration (property_name) @_property (plain_value) @constant.builtin)
 (#match? @_property "^(?i:font|font-weight)$")
 (#match? @constant.builtin "^(?i:normal|bold|bolder|lighter)$"))
((declaration (property_name) @_property (plain_value) @constant.builtin)
 (#match? @_property "^(?i:font|font-style|font-variant(?:-caps)?)$")
 (#match? @constant.builtin "^(?i:normal|italic|oblique|small-caps|all-small-caps|petite-caps|all-petite-caps|unicase|titling-caps)$"))
((declaration (property_name) @_property (plain_value) @constant.builtin)
 (#match? @_property "^(?i:font-variant(?:-numeric)?)$")
 (#match? @constant.builtin "^(?i:normal|ordinal|slashed-zero|lining-nums|oldstyle-nums|proportional-nums|tabular-nums|diagonal-fractions|stacked-fractions)$"))
((declaration (property_name) @_property (plain_value) @constant.builtin)
 (#match? @_property "^(?i:font-display)$")
 (#match? @constant.builtin "^(?i:auto|block|swap|fallback|optional)$"))
((declaration (property_name) @_property (plain_value) @constant.builtin)
 (#match? @_property "^(?i:font|line-height)$")
 (#match? @constant.builtin "^(?i:normal)$"))
((declaration (property_name) @_property (plain_value) @constant.builtin)
 (#match? @_property "^(?i:text-align|text-align-last)$")
 (#match? @constant.builtin "^(?i:start|end|left|right|center|justify|match-parent|auto)$"))
((declaration (property_name) @_property (plain_value) @constant.builtin)
 (#match? @_property "^(?i:text-decoration(?:-line)?)$")
 (#match? @constant.builtin "^(?i:none|underline|overline|line-through|blink)$"))
((declaration (property_name) @_property (plain_value) @constant.builtin)
 (#match? @_property "^(?i:list-style(?:-type|position)?)$")
 (#match? @constant.builtin "^(?i:none|disc|circle|square|decimal|inside|outside)$"))
((declaration (property_name) @_property (plain_value) @constant.builtin)
 (#match? @_property "^(?i:overflow-wrap|word-wrap|word-break)$")
 (#match? @constant.builtin "^(?i:normal|anywhere|break-word|break-all|keep-all)$"))
((declaration (property_name) @_property (plain_value) @constant.builtin)
 (#match? @_property "^(?i:table-layout)$")
 (#match? @constant.builtin "^(?i:auto|fixed)$"))
((declaration (property_name) @_property (plain_value) @constant.builtin)
 (#match? @_property "^(?i:print-color-adjust|color-adjust)$")
 (#match? @constant.builtin "^(?i:economy|exact)$"))
((declaration (property_name) @_property (plain_value) @constant.builtin)
 (#match? @_property "^(?i:(?:page-break|break)-(?:before|after|inside))$")
 (#match? @constant.builtin "^(?i:auto|avoid|avoid-page|page|left|right|recto|verso|column|avoid-column|region|avoid-region|always|all)$"))
((declaration (property_name) @_property (plain_value) @constant.builtin)
 (#match? @_property "^(?i:size)$")
 (#match? @constant.builtin "^(?i:auto|landscape|portrait|A[0-6]|B[4-5]|JIS-B[4-5]|letter|legal|ledger)$"))
((declaration (property_name) @_property (plain_value) @constant.builtin)
 (#match? @_property "^(?i:background(?:-[a-z-]+)?)$")
 (#match? @constant.builtin "^(?i:none|repeat|repeat-x|repeat-y|no-repeat|space|round|cover|contain|auto|scroll|fixed|local|left|right|top|bottom|center|border-box|padding-box|content-box)$"))
((declaration (property_name) @_property
   (binary_expression (plain_value) @constant.builtin))
 (#match? @_property "^(?i:background(?:-[a-z-]+)?)$")
 (#match? @constant.builtin "^(?i:left|right|top|bottom|center|cover|contain|auto)$"))
([(declaration (property_name) @_property (plain_value) @constant.builtin)
  (feature_query (feature_name) @_property (plain_value) @constant.builtin)]
 (#match? @_property "^(?i:grid-template-columns|grid-template-rows)$")
 (#match? @constant.builtin "^(?i:none|subgrid|masonry)$"))
((feature_query (feature_name) @_property (plain_value) @constant.builtin)
 (#match? @_property "^(?i:display)$")
 (#match? @constant.builtin "^(?i:subgrid|masonry)$"))

; Named colors in color-bearing declarations and color-function arguments.
((declaration (property_name) @_property (plain_value) @constant.builtin)
 (#match? @_property "^(?i:color|[a-z-]+-color|background|border(?:-[a-z-]+)?|outline|box-shadow|text-shadow|fill|stroke)$")
 (#match? @constant.builtin "^(?i:transparent|currentcolor|canvas|canvastext|linktext|visitedtext|activetext|buttonface|buttontext|buttonborder|field|fieldtext|highlight|highlighttext|mark|marktext|graytext|accentcolor|accentcolortext|aliceblue|antiquewhite|aqua|aquamarine|azure|beige|bisque|black|blanchedalmond|blue|blueviolet|brown|burlywood|cadetblue|chartreuse|chocolate|coral|cornflowerblue|cornsilk|crimson|cyan|darkblue|darkcyan|darkgoldenrod|darkgray|darkgrey|darkgreen|darkkhaki|darkmagenta|darkolivegreen|darkorange|darkorchid|darkred|darksalmon|darkseagreen|darkslateblue|darkslategray|darkslategrey|darkturquoise|darkviolet|deeppink|deepskyblue|dimgray|dimgrey|dodgerblue|firebrick|floralwhite|forestgreen|fuchsia|gainsboro|ghostwhite|gold|goldenrod|gray|grey|green|greenyellow|honeydew|hotpink|indianred|indigo|ivory|khaki|lavender|lavenderblush|lawngreen|lemonchiffon|lightblue|lightcoral|lightcyan|lightgoldenrodyellow|lightgray|lightgrey|lightgreen|lightpink|lightsalmon|lightseagreen|lightskyblue|lightslategray|lightslategrey|lightsteelblue|lightyellow|lime|limegreen|linen|magenta|maroon|mediumaquamarine|mediumblue|mediumorchid|mediumpurple|mediumseagreen|mediumslateblue|mediumspringgreen|mediumturquoise|mediumvioletred|midnightblue|mintcream|mistyrose|moccasin|navajowhite|navy|oldlace|olive|olivedrab|orange|orangered|orchid|palegoldenrod|palegreen|paleturquoise|palevioletred|papayawhip|peachpuff|peru|pink|plum|powderblue|purple|rebeccapurple|red|rosybrown|royalblue|saddlebrown|salmon|sandybrown|seagreen|seashell|sienna|silver|skyblue|slateblue|slategray|slategrey|snow|springgreen|steelblue|tan|teal|thistle|tomato|turquoise|violet|wheat|white|whitesmoke|yellow|yellowgreen)$"))

((call_expression (function_name) @_function (arguments . (plain_value) @_in (plain_value) @constant.builtin))
 (#match? @_function "^(?i:color-mix)$")
 (#eq? @_in "in")
 (#match? @constant.builtin "^(?i:srgb|srgb-linear|display-p3|a98-rgb|prophoto-rgb|rec2020|lab|oklab|lch|oklch|xyz|xyz-d50|xyz-d65|hsl|hwb)$"))
((call_expression (function_name) @_function (arguments (plain_value) @constant.builtin))
 (#match? @_function "^(?i:color-mix|light-dark)$")
 (#match? @constant.builtin "^(?i:transparent|currentcolor|black|white|red|green|blue|canvas|canvastext)$"))
((call_expression (function_name) @_function (arguments . (plain_value) @constant.builtin))
 (#match? @_function "^(?i:repeat)$")
 (#match? @constant.builtin "^(?i:auto-fit|auto-fill)$"))

((declaration (property_name) @_property (plain_value) @constant.builtin)
 (#match? @_property "^(?i:transition(?:-timing-function)?|animation(?:-timing-function)?)$")
 (#match? @constant.builtin "^(?i:linear|ease|ease-in|ease-out|ease-in-out|step-start|step-end)$"))
((declaration (property_name) @_property (plain_value) @constant.builtin)
 (#match? @_property "^(?i:animation(?:-direction|-iteration-count|-fill-mode|-play-state)?)$")
 (#match? @constant.builtin "^(?i:normal|reverse|alternate|alternate-reverse|infinite|none|forwards|backwards|both|running|paused)$"))
((declaration (property_name) @_property (plain_value) @property)
 (#match? @_property "^(?i:transition(?:-property)?|will-change)$")
 (#match? @property "^(?i:transform|opacity|color|background|background-color|box-shadow|text-shadow|filter|border|border-color|border-radius|width|height|margin|padding|top|left|right|bottom|inset|clip-path|translate|rotate|scale)$"))

; Conditional media features and their fixed values.
((keyword_query) @constant.builtin
 (#match? @constant.builtin "^(?i:all|screen|print|speech)$"))
((feature_query (feature_name) @_feature (plain_value) @constant.builtin)
 (#match? @_feature "^(?i:prefers-color-scheme|prefers-contrast|prefers-reduced-motion|orientation|hover|any-hover|pointer|any-pointer|forced-colors|inverted-colors|prefers-reduced-transparency|prefers-reduced-data)$")
 (#match? @constant.builtin "^(?i:light|dark|more|less|custom|no-preference|reduce|portrait|landscape|none|hover|coarse|fine|active|inverted)$"))
[(from) (to)] @constant.builtin

((call_expression (function_name) @_function (arguments . (plain_value) @variable.builtin))
 (#match? @_function "^(?i:counter|counters)$")
 (#any-of? @variable.builtin "page" "pages"))
((call_expression (function_name) @_function (arguments . (plain_value) @attribute))
 (#match? @_function "^(?i:attr)$"))

; Slash separators in CSS value notation, independent of calc arithmetic.
((call_expression (function_name) @_function (arguments (binary_expression "/" @punctuation)))
 (#match? @_function "^(?i:rgb|rgba|hsl|hsla|hwb|lab|lch|oklab|oklch|color)$"))
((declaration (property_name) @_property (binary_expression "/" @punctuation))
 (#match? @_property "^(?i:aspect-ratio|background|border-radius|font|grid|grid-area|grid-column|grid-row|grid-template)$"))

; Unquoted literal URLs, including data-URI separators, are strings rather
; than CSS operators. Child delimiters inside the URL have equal roles.
((call_expression (function_name) @_function (arguments . (plain_value)) @string)
 (#match? @_function "^(?i:url)$"))
((call_expression (function_name) @_function (arguments [";" ","] @string))
 (#match? @_function "^(?i:url)$"))
((declaration (property_name) @_property (plain_value) @number)
 (#match? @_property "^(?i:unicode-range)$")
 (#match? @number "^(?i:U\\+[0-9a-f?]{1,6}(?:-[0-9a-f]{1,6})?)$"))

; The pinned parser recovers several newer CSS forms as ERROR nodes. Only
; recognize a token here when the surrounding structure and spelling identify
; it as a specific CSS construct. Numeric components without a separate syntax
; node retain their original classification.
((parenthesized_query
   (keyword_query) @property
   (ERROR) @_comparison)
 (#match? @_comparison "^[<>]=?\\s*"))
((parenthesized_query (keyword_query) @_feature (ERROR (ERROR) @operator))
 (#match? @operator "^[<>]=?$"))

((import_statement (binary_query (keyword_query) @function (ERROR) @_tail))
 (#match? @function "^(?i:layer)$")
 (#match? @_tail "^\\("))
((import_statement (binary_query (keyword_query) @_layer (ERROR (ERROR) @constant.builtin)))
 (#match? @_layer "^(?i:layer)$")
 (#match? @constant.builtin "^(?i:all|screen|print|speech)$"))

((attribute_selector (ERROR (ERROR) @keyword))
 (#match? @keyword "^(?i:i|s)$"))
((at_rule (at_keyword) @_rule (ERROR (ERROR) @attribute))
 (#match? @_rule "^(?i:@page)$")
 (#match? @attribute "^(?i:first|left|right|blank)$"))
((keyframe_block (integer_value) (ERROR) @number)
 (#match? @number "^\\.[0-9]+%$"))
