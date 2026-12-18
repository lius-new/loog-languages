// SPDX-License-Identifier: MIT
// Lexical grammar for the ranges already identified as math by the LaTeX
// grammar. The host parser owns formula and environment structure.
const controlWord = /\\[A-Za-z@]+/;
const controlSymbol = /\\[^A-Za-z@\r\n]/;

module.exports = grammar({
  name: 'latex_math',
  extras: _ => [/\s+/],
  rules: {
    formula: $ => repeat($._item),

    _item: $ => choice($.math_delimiter, $._math_item),

    _math_item: $ => choice(
      $.environment,
      $.reference,
      $.text_command,
      $.comment,
      $.command,
      $.literal_escape,
      $.parameter,
      $.number,
      $.variable,
      $.operator,
      $.punctuation,
      $.unknown,
    ),

    environment: $ => seq(
      alias(choice('\\begin', '\\end'), $.command),
      '{',
      $.environment_name,
      '}',
    ),
    environment_name: _ => /[A-Za-z@][A-Za-z@*0-9-]*/,

    reference: $ => seq(
      alias(choice('\\label', '\\ref', '\\eqref', '\\pageref',
        '\\autoref', '\\cite'), $.command),
      '{',
      $.reference_key,
      repeat(seq(',', $.reference_key)),
      '}',
    ),
    reference_key: _ => /[^\s{},]+/,

    text_command: $ => seq(
      alias(choice('\\text', '\\mbox', '\\textrm', '\\textnormal',
        '\\textbf', '\\textit', '\\texttt', '\\intertext',
        '\\shortintertext'), $.command),
      $.text_group,
    ),
    text_group: $ => seq(
      '{',
      repeat(choice($.text_word, $.text_group, $.command, $.reference,
        $.literal_escape, $.comment, $.parameter, $.text_command, $.text_inline_math)),
      '}',
    ),
    text_inline_math: $ => choice(
      seq("$", repeat($._math_item), "$"),
      seq("\\(", repeat($._math_item), "\\)"),
    ),
    text_word: _ => /[^{}\\%#$~\r\n]+/,

    comment: _ => /%[^\r\n]*/,
    command: _ => token(choice(controlWord, controlSymbol)),
    literal_escape: _ => token(prec(2, choice(/\\[%$&#_{}]/, '~'))),
    parameter: _ => /#[0-9]+/,
    number: _ => /(?:[0-9]+(?:\.[0-9]+)?|\.[0-9]+)/,
    variable: _ => /[A-Za-z\u00c0-\u024f\u0370-\u03ff]/,
    operator: _ => /[=+\-^_*\/:<>!|]/,
    math_delimiter: _ => token(prec(2, choice('$', '$$', '\\[', '\\]', '\\(', '\\)'))),
    punctuation: _ => /[{}()\[\],.;&]/,
    unknown: _ => token(prec(-2, /[^\s]/)),
  },
});
