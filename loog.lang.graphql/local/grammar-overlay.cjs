const upstream = require('./grammar-upstream.js');

// The pinned grammar treats the body of an ordinary string as a single token
// that disallows backslashes. Retain its block-string rule and add structured
// ordinary string escapes without changing the numeric or SDL grammar.
module.exports = grammar(upstream, {
  name: 'graphql',
  rules: {
    string_value: $ => choice(
      seq('"""', /([^"]|\n|""?[^\"])*/, '"""'),
      seq('"', repeat(choice(token.immediate(/[^"\\\n\r]+/), $.escape_sequence)), token.immediate('"'))
    ),
    escape_sequence: () => token.immediate(/\\(?:["\\/bfnrt]|u(?:[\da-fA-F]{4}|\{[\da-fA-F]{1,6}\}))/),
  },
});
