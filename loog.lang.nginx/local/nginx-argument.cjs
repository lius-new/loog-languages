// SPDX-License-Identifier: MIT
// Lexical subgrammar for opaque arguments identified by the Nginx host parser.
// It has no document file types and does not own directive or block structure.
module.exports = grammar({
  name: 'nginx_argument',
  extras: _ => [],
  rules: {
    argument: $ => choice($.option, $.status_code, $.condition_expression, $.single_quoted, $.double_quoted, $.expanded),
    option: $ => prec(2, seq($.option_name, '=', optional($.option_content))),
    status_code: $ => prec(2, seq('=', $.number)),
    condition_expression: $ => seq('(', optional(/[ \t\r\n]+/), $.variable_reference, /[ \t\r\n]+/,
      $.condition_operator, /[ \t\r\n]+/, $.regex_argument, optional(/[ \t\r\n]+/), ')'),
    condition_operator: _ => choice('~', '~*', '!~', '!~*'),
    regex_argument: $ => repeat1(choice($._regex_group, token.immediate(/[^()\\\s]+/), token.immediate(/\\[^\r\n]/))),
    _regex_group: $ => seq('(', repeat(choice($._regex_group, token.immediate(/[^()\\\s]+/), token.immediate(/\\[^\r\n]/))), ')'),
    option_name: _ => /[A-Za-z_][A-Za-z0-9_-]*/,
    option_content: $ => repeat1(choice($.variable_reference, $.number, $.option_word,
      $.escape_sequence, ':', $.option_other)),
    option_word: _ => /[A-Za-z_][A-Za-z0-9_-]*/,
    option_other: _ => token(prec(-1, /[^$:]+/)),
    number: _ => /(?:\d+(?:\.\d+)?|\.\d+)(?:[kKmMgGtTsmhdwMy]|r\/[sm])?/,
    single_quoted: $ => seq("'", repeat(choice($.single_text, $.variable_reference, $.escape_sequence, $.literal_special)), "'"),
    double_quoted: $ => seq('"', repeat(choice($.double_text, $.variable_reference, $.escape_sequence, $.literal_special)), '"'),
    single_text: _ => token.immediate(/[^'$\\]+/),
    double_text: _ => token.immediate(/[^"$\\]+/),
    variable_reference: _ => token(prec(1, /\$(?:\{[A-Za-z_][A-Za-z0-9_]*\}|[A-Za-z_][A-Za-z0-9_]*|[0-9]+)/)),
    escape_sequence: _ => token(prec(1, /\\[nrt"'\\]/)),
    literal_special: _ => token(prec(-1, /[$\\]/)),
    expanded: $ => repeat1(choice($.variable_reference, $.escape_sequence, $.expanded_text, '=', $.literal_special)),
    expanded_text: _ => /[^$=\\"'()\s]+/,
  },
});
