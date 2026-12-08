#!/bin/sh
# bison/test.sh — runs on the Solaris 7 VM after pkgadd of SSTbison.
# Exit 0 = pass; non-zero = fail.

set -e
SST_PREFIX="${SST_PREFIX:-/opt/sst}"
BISON=${SST_PREFIX}/bin/bison

[ -x "$BISON" ] || { echo "FAIL: $BISON not executable"; exit 1; }
file "$BISON" | grep -qi sparc \
    || { echo "FAIL: $BISON is not SPARC ELF: $(file $BISON)"; exit 1; }

$BISON --version | head -1

tmp=/tmp/sst-bison-test.$$
trap 'rm -rf "$tmp"' EXIT
mkdir -p "$tmp"
cd "$tmp"

# A trivial grammar: integer expressions with + and *.
cat > expr.y <<'BISON_IN'
%{
#include <stdio.h>
#include <stdlib.h>
int yylex(void);
void yyerror(const char *s);
int result;
%}
%token NUM
%left '+'
%left '*'
%%
input: expr { result = $1; }
     ;
expr: NUM
    | expr '+' expr { $$ = $1 + $3; }
    | expr '*' expr { $$ = $1 * $3; }
    ;
%%
#include <ctype.h>
int yylex(void) {
    int c;
    while ((c = getchar()) != EOF && (c == ' ' || c == '\t' || c == '\n'))
        ;
    if (c == EOF) return 0;
    if (isdigit(c)) {
        yylval = c - '0';
        while (isdigit(c = getchar())) yylval = yylval * 10 + (c - '0');
        if (c != EOF) ungetc(c, stdin);
        return NUM;
    }
    return c;
}
void yyerror(const char *s) { fprintf(stderr, "yyerror: %s\n", s); }
int main(void) { yyparse(); printf("%d\n", result); return 0; }
BISON_IN

$BISON -d expr.y \
    || { echo "FAIL: bison could not process expr.y"; exit 1; }
[ -f expr.tab.c ] || { echo "FAIL: expr.tab.c not generated"; exit 1; }
[ -f expr.tab.h ] || { echo "FAIL: expr.tab.h not generated"; exit 1; }

# Verify the generated C references the grammar's tokens.
grep -q "NUM" expr.tab.h \
    || { echo "FAIL: expr.tab.h missing NUM token"; exit 1; }

echo "PASS: bison smoke test"
