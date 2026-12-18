module.exports = grammar({
  name: 'cmake_argument',

  extras: _ => [],

  rules: {
    source_file: $ => repeat(choice(
      $.generator_expression,
      $.variable_reference,
      $.target_reference,
      $.outer_word,
      $.outer_text,
    )),

    generator_expression: $ => seq(
      '$<',
      field('operation', choice($.operation, $.condition_literal, $.generator_expression, $.variable_reference)),
      optional(seq(':', optional($.payload_segment), repeat(seq(',', optional($.payload_segment))))),
      '>',
    ),

    operation: _ => /[A-Za-z][A-Za-z0-9_]*/,
    condition_literal: _ => /[01]/,

    // A named segment represents one comma-separated generator operand. The
    // query can distinguish a plain name from a concatenated expression.
    payload_segment: $ => repeat1(choice($.generator_expression, $.variable_reference, $.payload_text)),
    payload_text: _ => token(choice(/[^$>,]+/, '$')),

    // A fragment should not recolor variables; the host grammar owns them.
    variable_reference: $ => seq(
      choice('${', '$ENV{', '$CACHE{'),
      repeat(choice($.variable_reference, $._variable_text)),
      '}',
    ),
    _variable_text: _ => token(choice(/[^$}]+/, '$')),

    // Namespace highlighting is constrained by the query to an entire static
    // argument consisting of just a qualified target reference.
    target_reference: $ => prec.right(seq(
      field('namespace', alias($._target_word, $.namespace)),
      '::',
      optional(field('name', alias($._target_word, $.target_name))),
    )),
    _target_word: _ => /[A-Za-z_][A-Za-z0-9_.+\-]*/,
    outer_word: $ => $._target_word,
    outer_text: _ => token(choice(/[^$A-Za-z_:]+/, '$', ':')),
  },
});
