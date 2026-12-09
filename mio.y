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

extern int yylineno;
int  yylex();
void yyerror(const char *msg){
    std::fprintf(stderr, "Error (\033[1;31mlínea %d\033[0m): %s\n", yylineno, msg);
}
/* \033[1;31m cambia el texto a rojo; \033[0m lo vuelve a la normalidad (si da algun error bora todo y lo dejas solo con el ; como estaba antes)*/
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

prog:
    PROGRAMA ID sents FINPROG   { std::printf("Compilacion exitosa\n"); }
    | error {std::printf("Error 1: estructura de programa en linea %d\n", yylineno); }
    ;
/* */

sents:
    sents sent
    | sent
    ;

sent:
    ID '=' expr
    | SI compara ENTONCES sents SINO sents FINSI
    | SI compara ENTONCES sents FINSI
    | MIENTRAS compara HACER sents FINM
    | IMPRIME expr
    | IMPRIME TXT
    | LEE ID
    | COMENTARIO
    | SI error FINSI                                {std::printf("Error 2: si en linea %d\n", yylineno); }
    | SI error ENTONCES sents SINO sents FINSI      {std::printf("Error 3: si-sino parte de comparacion en linea %d\n", yylineno); }
    | SI compara ENTONCES error SINO sents FINSI    {std::printf("Error 4: si-sino parte de sentencia si en linea %d\n", yylineno); }
    | SI compara ENTONCES sents SINO error FINSI    {std::printf("Error 5: si-sino parte de sentencia sino en linea %d\n", yylineno); }
    | SI error ENTONCES sents FINSI                 {std::printf("Error 6: si parte de comparacion en linea %d\n", yylineno); }
    | SI compara ENTONCES error FINSI               {std::printf("Error 7: si parte de sentencia en linea %d\n", yylineno); }
    | MIENTRAS error FINM                           {std::printf("Error 8: mientras en linea %d\n", yylineno); }
    | MIENTRAS error HACER sents FINM               {std::printf("Error 9: mientras parte de comparacion en linea %d\n", yylineno); }
    | MIENTRAS compara HACER error FINM             {std::printf("Error 10: mientras parte de sentencia en linea %d\n", yylineno); }
    | IMPRIME error                                 {std::printf("Error 11: imprime elemento invalido en linea %d\n", yylineno); }
    | LEE error                                     {std::printf("Error 12: id invalida para la lectura en linea %d\n", yylineno); }
    | ID error                                      {std::printf("Error 13: asignacion invalida para id en linea %d\n", yylineno); }
    ;

compara:
    ID OP_REL expr
    | ID error                                      {std::printf("Error 14: elemento de la comparacion invalido en linea %d\n", yylineno); }
    ;

expr:
    expr '+' term
    | expr '-' term
    | term
    ;
/* si tratas de poner un mensaje de error del tipo expr error marca un fallo*/

term:
    term '*' fac
    | term '/' fac
    | fac
    | term error                                    {std::printf("Error 15: termino invalido en linea %d\n", yylineno); }
    ;

fac:
    '(' expr ')'
    | ID
    | VAL
    ;

%%

extern FILE *yyin;

/*
void yyerror(const char *msg) {
    std::fprintf(stderr, "Error (línea %d): %s\n", yylineno, msg);
}
*/