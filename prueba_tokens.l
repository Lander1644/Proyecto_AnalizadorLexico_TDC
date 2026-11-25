/* ============================================================
 * prueba_tokens.l  -  Prueba de instalación (etapa 1)
 *
 * NO es el analizador léxico final. Solo comprueba que:
 *   1. Flex, Bison y g++ funcionan,
 *   2. el léxico ve los tokens definidos en mio.y (mio.tab.h).
 * Reconoce unas pocas reglas e imprime el nombre de cada token.
 * ============================================================ */

%option noyywrap yylineno nounput noinput

%{
#include <cstdio>
#include <cstring>
#include "mio.tab.h"

/* En el proyecto final yylval lo define mio.tab.c (Bison).
 * Esta prueba no enlaza el parser, así que lo definimos aquí. */
YYSTYPE yylval;
%}

%%

"PROGRAMA"              { return PROGRAMA; }
"FINPROG"               { return FINPROG; }
"IMPRIME"               { return IMPRIME; }
[A-Za-z][A-Za-z0-9]*    { yylval.str = strdup(yytext); return ID; }
\"[^\"\n]*\"            { yylval.str = strdup(yytext); return TXT; }
[ \t\r\n]+              { /* ignorar espacios */ }
.                       { std::printf("Línea %d: token no reconocido '%s'\n", yylineno, yytext); }

%%

int main(int argc, char **argv) {
    if (argc > 1) {
        yyin = std::fopen(argv[1], "r");
        if (!yyin) { std::perror(argv[1]); return 1; }
    }
    int t;
    while ((t = yylex()) != 0) {
        switch (t) {
            case PROGRAMA: std::printf("Línea %d: PROGRAMA\n", yylineno); break;
            case FINPROG:  std::printf("Línea %d: FINPROG\n",  yylineno); break;
            case IMPRIME:  std::printf("Línea %d: IMPRIME\n",  yylineno); break;
            case ID:       std::printf("Línea %d: ID  -> %s\n", yylineno, yylval.str); break;
            case TXT:      std::printf("Línea %d: TXT -> %s\n", yylineno, yylval.str); break;
        }
    }
    std::printf("Instalación correcta: Flex + Bison + g++ funcionan.\n");
    return 0;
}
