/* The upstream prefix scanner stays intact. Add lookahead-only lexical checks
 * for trailer keys and bullet markers, so ordinary prose remains ordinary. */
#define tree_sitter_gitcommit_external_scanner_scan upstream_scan
#include "scanner-upstream.c"
#undef tree_sitter_gitcommit_external_scanner_scan
#include <string.h>

enum ExtraTokenType { TRAILER_KEY = TRAILER_VALUE + 1, BREAKING_KEY, BULLET, TRAILER_CONTINUATION };

static bool key_character(int32_t character) {
  return (character >= 'a' && character <= 'z') ||
         (character >= 'A' && character <= 'Z') || character == '-';
}

bool tree_sitter_gitcommit_external_scanner_scan(void *payload, TSLexer *lexer,
                                                 const bool *valid_symbols) {
  if (valid_symbols[CONVENTIONAL_PREFIX])
    return upstream_scan(payload, lexer, valid_symbols);

  if (valid_symbols[TRAILER_CONTINUATION] &&
      (lexer->lookahead == '\n' || lexer->lookahead == '\r')) {
    if (lexer->lookahead == '\r') lexer->advance(lexer, false);
    if (lexer->lookahead != '\n') return false;
    lexer->advance(lexer, false);
    if (lexer->lookahead != ' ' && lexer->lookahead != '\t') return false;
    while (lexer->lookahead == ' ' || lexer->lookahead == '\t')
      lexer->advance(lexer, false);
    if (!lexer->lookahead || lexer->lookahead == '\n' || lexer->lookahead == '\r')
      return false;
    lexer->mark_end(lexer);
    lexer->result_symbol = TRAILER_CONTINUATION;
    return true;
  }

  if ((!valid_symbols[TRAILER_KEY] && !valid_symbols[BREAKING_KEY] &&
       !valid_symbols[BULLET]) || lexer->get_column(lexer) != 0)
    return false;

  char key[16] = {0};
  unsigned key_length = 0;
  bool breaking = false;

  if (valid_symbols[BULLET] &&
      (lexer->lookahead == '-' || lexer->lookahead == '*')) {
    int32_t marker = lexer->lookahead;
    lexer->advance(lexer, false);
    lexer->mark_end(lexer);
    if (lexer->lookahead == ' ') {
      lexer->result_symbol = BULLET;
      return true;
    }
    if (marker != '-') return false;
    key[key_length++] = '-';
  }

  if (!valid_symbols[TRAILER_KEY] && !valid_symbols[BREAKING_KEY]) return false;

  while (key_character(lexer->lookahead)) {
    if (key_length < sizeof(key) - 1) key[key_length] = (char)lexer->lookahead;
    key_length++;
    lexer->advance(lexer, false);
  }
  if (!key_length) return false;
  lexer->mark_end(lexer);

  if (key_length == 15 && !strcmp(key, "BREAKING-CHANGE")) breaking = true;
  if (key_length == 8 && !strcmp(key, "BREAKING") && lexer->lookahead == ' ') {
    lexer->advance(lexer, false);
    if (lexer->lookahead == 'C') {
      for (const char *rest = "CHANGE"; *rest; rest++) {
        if (lexer->lookahead != *rest) return false;
        lexer->advance(lexer, false);
      }
      lexer->mark_end(lexer);
      breaking = true;
    }
  }

  while (lexer->lookahead == ' ') lexer->advance(lexer, false);
  if (lexer->lookahead != ':' && lexer->lookahead != 0xff1a) return false;
  lexer->advance(lexer, false);
  if (lexer->lookahead != ' ') return false;

  if (breaking && valid_symbols[BREAKING_KEY]) {
    lexer->result_symbol = BREAKING_KEY;
    return true;
  }
  if (valid_symbols[TRAILER_KEY]) {
    lexer->result_symbol = TRAILER_KEY;
    return true;
  }
  return false;
}
