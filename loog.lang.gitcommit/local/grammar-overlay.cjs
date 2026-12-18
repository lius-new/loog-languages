// Extend the pinned grammar with the inline ranges needed by highlighting.
// Generated comment, rebase and status grammars remain defined upstream.
const upstream = require('./grammar-upstream.js');

const NEWLINE = /\r?\n/;
const SPACE = /[\f\v\t ]+/;
const TEXT_WORD = /[^\s#`<>()\[\]"']+/;
const QUALIFIED_ISSUE = /[\w.-]+\/[\w.-]+#\d+/;

module.exports = grammar(upstream, {
  name: 'gitcommit',
  externals: ($, original) => original.concat([
    $._trailer_key,
    $._breaking_key,
    $.bullet,
    $._trailer_continuation,
  ]),

  rules: {
    source: $ => seq(
      repeat($.comment),
      optional(seq($.subject, NEWLINE, repeat($.comment))),
      optional(seq(NEWLINE, optional($.message))),
      optional($._generated_comments),
      optional($._scissor)
    ),

    message: $ => prec.right(choice(
      seq(repeat1($._complete_body_line), optional($._body_content)),
      $._body_content
    )),
    _complete_body_line: $ => choice(seq($._body_content, NEWLINE), $.comment, NEWLINE),
    _body_content: $ => choice($.message_line, $.breaking_change, $.trailer),

    subject: $ => prec.right(seq(
      optional(seq(alias(choice('fixup!', 'amend!'), $.subject_prefix), SPACE)),
      choice(
        seq($.prefix, repeat1($._prose_part)),
        $.merge_subject,
        $._noncomment_text
      )
    )),

    merge_subject: $ => prec.right(seq(
      $.merge_prefix, SPACE,
      choice(
        seq($.merge_source, optional(seq(SPACE, 'into', SPACE, $.merge_target)), repeat($._prose_part)),
        $._noncomment_text
      )
    )),
    merge_prefix: () => choice('Merge branch', 'Merge remote-tracking branch', 'Merge tag'),
    merge_source: () => /'[^'\r\n]+'/,
    merge_target: () => /[^\s'"\r\n]+/,

    message_line: $ => prec.right(choice(
      seq($.bullet, repeat($._prose_part)),
      $._noncomment_text
    )),

    // The external key tokens inspect the following delimiter before returning
    // a match, so prose starting with a word is still parsed as prose.
    trailer: $ => prec.right(seq(
      alias($._trailer_key, $.token), optional(/[ ]+/), alias(/[:\uff1a]/, ':'), SPACE,
      optional($.value)
    )),
    breaking_change: $ => prec.right(seq(
      alias($._breaking_key, $.token), optional(/[ ]+/), alias(/[:\uff1a]/, ':'), SPACE,
      optional($.value)
    )),
    value: $ => prec.right(seq(
      repeat1($._prose_part),
      repeat(prec.right(seq($._trailer_continuation, repeat1($._prose_part))))
    )),

    // A '#' at the start of a line belongs to Git's comment syntax. Inside a
    // text line it is only special when it starts an issue reference.
    _noncomment_text: $ => prec.right(seq(
      choice(
        $.inline_code, $.email, $.url, alias(token(prec(2, QUALIFIED_ISSUE)), $.issue_reference),
        token(prec(-2, TEXT_WORD)), SPACE, token(prec(-3, /[^#\r\n]/))
      ),
      repeat($._prose_part)
    )),
    _prose_part: $ => choice(
      $.inline_code, $.email, $.url, $.issue_reference,
      token(prec(-2, TEXT_WORD)), SPACE, token(prec(-3, /[^\r\n]/))
    ),
    inline_code: () => token(prec(2, /`[^`\r\n]+`/)),
    email: () => token(prec(2, /<[\w.+-]+@[\w.-]+\.[A-Za-z]+>/)),
    url: () => token(prec(2, /https?:\/\/[^\s<>()]+/)),
    issue_reference: () => token(prec(2, choice(QUALIFIED_ISSUE, /#\d+/))),

    diff: $ => repeat1(choice(
      alias($._scissor_generated_comment, $.generated_comment),
      $.diff_header, $.index_header,
      seq(/[^#\r\n]/, optional(/[^\r\n]+/)), NEWLINE
    )),
    diff_header: () => seq('diff', SPACE, '--git', SPACE, /[^\r\n]+/),
    index_header: $ => seq('index', SPACE, /[a-fA-F\d]+\.\.[a-fA-F\d]+/, optional(seq(SPACE, $.file_mode))),
    file_mode: () => /\d{6}/,
  }
});
