// SPDX-License-Identifier: MIT
// Lexical grammar for composite markers already recognized by Markdown.
module.exports = grammar({
  name: 'markdown_marker',
  extras: _ => [/\s+/],
  rules: {
    fragment: $ => repeat(choice(
      $.ordered_marker,
      $.punctuation,
      $.checkbox,
      $.autolink,
      $.footnote,
      $.unknown,
    )),
    ordered_marker: $ => seq($.number, choice('.', ')')),
    number: _ => /[0-9]+/,
    punctuation: _ => choice('-', '+', '*', '>'),
    checkbox: $ => seq('[', optional($.checked), ']'),
    checked: _ => /[xX]/,
    autolink: $ => seq('<', $.destination, '>'),
    destination: _ => /[^<>\s]+/,
    footnote: $ => seq('[', '^', $.reference_key, ']'),
    reference_key: _ => /(?:\\.|[^\\\]\r\n])+/,
    unknown: _ => token(prec(-2, /[^\s]/)),
  },
});
