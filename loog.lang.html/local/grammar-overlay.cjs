const upstream = require('./grammar-upstream.js');

// Expose entity ranges inside quoted attributes while preserving the existing
// outer attribute_value node used by highlighting and MIME/event injections.
// A bare ampersand (e.g. in a query string) remains ordinary attribute text.
module.exports = grammar(upstream, {
  name: 'html',
  rules: {
    quoted_attribute_value: $ => choice(
      seq("'", optional(alias($._single_attribute_content, $.attribute_value)), token.immediate("'")),
      seq('"', optional(alias($._double_attribute_content, $.attribute_value)), token.immediate('"'))
    ),
    _single_attribute_content: $ => repeat1(choice(
      token.immediate(/[^'&]+/), $._attribute_entity, token.immediate('&')
    )),
    _double_attribute_content: $ => repeat1(choice(
      token.immediate(/[^"&]+/), $._attribute_entity, token.immediate('&')
    )),
    _attribute_entity: $ => alias(token.immediate(/&(?:#(?:[xX][\da-fA-F]+|\d+)|[A-Za-z][A-Za-z0-9]*);/), $.entity),
  },
});
