/* ============================================================
 * mio.y  -  Analizador sintáctico del lenguaje MIO
 *
 * ETAPA 1: aquí solo se fija el CONTRATO DE TOKENS.
 * La lista de %token de abajo es lo que comparten el léxico
 * (mio.l) y el sintáctico. Si alguien la cambia, avisa al equipo.
 *
 * La gramática real la escribe la persona del sintáctico (etapa 3).
 * ============================================================ */

%{
#include <cstdio>
#include <cstdlib>

int  yylex();
void yyerror(const char *msg);
extern int yylineno;
%}

/* Valor semántico: los tokens con texto guardan una copia del lexema */
%union {
    char *str;
}

/* ---------- Palabras reservadas ---------- */
%token PROGRAMA FINPROG
%token SI ENTONCES SINO FINSI
%token MIENTRAS HACER FINM
%token IMPRIME LEE

/* ---------- Tokens con valor (lexema) ---------- */
%token <str> ID          /* identificador: letra + hasta 15 alfanuméricos   */
%token <str> VAL         /* literal numérica hexadecimal: 0x[0-9A-F]+        */
%token <str> TXT         /* literal de texto entre comillas                  */
%token <str> OP_REL      /* >  <  ==  >=  <=  <>                             */
%token <str> COMENTARIO  /* # hasta fin de línea                             */

/* ---------- Símbolos de un carácter ----------
 * No se declaran: el léxico devuelve el propio carácter.
 *   '='  asignación
 *   '+' '-' '*' '/'  operadores aritméticos
 *   '(' ')'          paréntesis
 */

%%

/* PROVISIONAL: regla vacía solo para que Bison compile.
 * Se reemplaza por la gramática MIO en la etapa 3. */
prog
    : %empty
    ;

%%

void yyerror(const char *msg) {
    std::fprintf(stderr, "Error (línea %d): %s\n", yylineno, msg);
}
