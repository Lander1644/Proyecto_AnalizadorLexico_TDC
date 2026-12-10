/* ============================================================
 * mio.y  -  Analizador sintáctico del lenguaje MIO
 *
 * ETAPA 1: aquí solo se fija el CONTRATO DE TOKENS.
 * La lista de %token de abajo es lo que comparten el léxico
 * (mio.l) y el sintáctico. Si alguien la cambia, avisa al equipo.
 *
 * La gramática real la escribe la persona del sintáctico (etapa 3).
 * ============================================================ */

%code requires {
    /*Esta parte sirve para copiar la siguiente función a mio.tab.h, para que la pueda usar main.cpp sin declararla*/
    int analizarSintaxis(); /*Función para ejecutar yyparse y devolver el número de errores*/
}

%{
#include <cstdio>
#include <string>

extern int yylineno;
int  yylex();
void yyerror(const char *msg);

static int erroresSintacticos = 0;
static bool hayPendiente = false; /*hay un error detectado pero sin imprimir*/
static int lineaPendiente = 0; /*linea del token donde se detectó el error*/
static std::string tipoPendiente;   /*tipo de sentencia deducido*/
static std::string detallePendiente;    /*"se encontró X, pero se esperaba Y*/
static int ultimaLineaReportada = 0;
static bool pendienteDeBloque = false; /*si falta cerrar un bloque como el si, el mientras o el programa*/

static void reportarSentencia(const char *tipo, int lineaInicio);
static void vaciarPendiente();
%}

%code {
    static std::string nombreToken(yysymbol_kind_t k);
}

%locations /*Guarda la linea de cada token (@1,@2...). El léxico se llena en yylloc.*/
%define parse.error custom  /*Para que nosotros podamos editar los mensajes de error*/
%define parse.lac full /*LAC sirve para revisar el token siguiente antes de reducir las reglas*/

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
%token <str> ID "identificador" /* identificador: letra + hasta 15 alfanuméricos   */
%token <str> VAL "valor hexadecimal" /* literal numérica hexadecimal: 0x[0-9A-F]+        */
%token <str> TXT "texto" /* literal de texto entre comillas                  */
%token <str> OP_REL "operador relacional" /* >  <  ==  >=  <=  <>                             */
%token <str> COMENTARIO "comentario" /* # hasta fin de línea                             */

/* ---------- Símbolos de un carácter ----------
 * No se declaran: el léxico devuelve el propio carácter.
 *   '='  asignación
 *   '+' '-' '*' '/'  operadores aritméticos
 *   '(' ')'          paréntesis
 */

%%

prog
    : comentarios PROGRAMA ID sents FINPROG comentarios
    ;

comentarios
    :%empty
    | comentarios COMENTARIO
    ;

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

    /*Aquí se deja una regla por tipo de sentencia*/
    | ID error {reportarSentencia("de asignación", @1.first_line);}
    | SI error FINSI {reportarSentencia("SI",  @1.first_line);}
    | MIENTRAS error FINM {reportarSentencia("MIENTRAS", @1.first_line);}
    | IMPRIME error {reportarSentencia("IMPRIME", @1.first_line);}
    | LEE error {reportarSentencia("LEE", @1.first_line);}
    | error /*Descarta tokens sueltos de un error para seguir analizando las siguientes sentencias*/
    ;

compara:
    ID OP_REL expr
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
    ;

fac:
    '(' expr ')'
    | ID
    | VAL
    ;

%%

/*Nombre de los tokens para los mensajes*/
static std::string nombreToken(yysymbol_kind_t k) {
    if (k == YYSYMBOL_YYEOF) return "fin del archivo";
    std::string n = yysymbol_name(k);
    if (n.size() >= 2 && n.front() == '"' && n.back() == '"')   /* "identificador" -> identificador */
        n = n.substr(1, n.size() - 2);
    if (n.front() != '\'') n = "'" + n + "'";                     /* los de un carácter ya traen '=' */
    return n;
}

/*Bison utiliza esta función al detectar un error de sintaxis*/
static int yyreport_syntax_error(const yypcontext_t *ctx) {
    vaciarPendiente();   /* si había otro error sin imprimir, sale primero */

    yysymbol_kind_t esperados[YYNTOKENS];
    int n = yypcontext_expected_tokens(ctx, esperados, YYNTOKENS);

    yysymbol_kind_t encontrado = yypcontext_token(ctx);

    /* Deducir el tipo de sentencia a partir de lo que se esperaba o se encontró */
    bool esperaCierre = false, esperaFin = false;
    std::string tipo = "estructura del programa";
    for (int i = n - 1; i >= 0; i--) {
        yysymbol_kind_t k = esperados[i];
        if (k == YYSYMBOL_YYEOF) esperaFin = true;
        if (k == YYSYMBOL_FINPROG) esperaCierre = true;
        if (k == YYSYMBOL_FINSI || k == YYSYMBOL_SINO || k == YYSYMBOL_ENTONCES) { tipo = "SI";       esperaCierre = true; }
        if (k == YYSYMBOL_FINM  || k == YYSYMBOL_HACER)                          { tipo = "MIENTRAS"; esperaCierre = true; }
    }
    if (encontrado == YYSYMBOL_FINSI || encontrado == YYSYMBOL_SINO || encontrado == YYSYMBOL_ENTONCES)
        tipo = "SI";
    else if (encontrado == YYSYMBOL_FINM || encontrado == YYSYMBOL_HACER)
        tipo = "MIENTRAS";

    /* Si llegó un cierre (o el fin del archivo) cuando aún faltaba cerrar un bloque,
     * el error es del bloque, no de la última sentencia que contiene. */
    bool encontroCierre = encontrado == YYSYMBOL_YYEOF || encontrado == YYSYMBOL_FINPROG ||
                          encontrado == YYSYMBOL_FINSI || encontrado == YYSYMBOL_SINO ||
                          encontrado == YYSYMBOL_FINM;
    pendienteDeBloque = esperaFin || (encontroCierre && esperaCierre);

    std::string detalle = "se encontró " + nombreToken(encontrado);
    if (n > 0) {
        detalle += "; se esperaba ";
        for (int i = 0; i < n; i++) {
            if (i > 0) detalle += (i == n - 1) ? " o " : ", ";
            detalle += nombreToken(esperados[i]);
        }
    }

    hayPendiente     = true;
    lineaPendiente   = yypcontext_location(ctx)->first_line;
    tipoPendiente    = tipo;
    detallePendiente = detalle;
    return 0;
}

/* Imprime el error pendiente usando el tipo de la sentencia que lo atrapó */
static void reportarSentencia(const char *tipo, int lineaInicio) {
    if (hayPendiente && (lineaInicio > lineaPendiente || pendienteDeBloque))
        vaciarPendiente();                  /* el error pendiente no era de esta sentencia */

    if (hayPendiente) {
        std::printf("Error: sentencia %s (línea %d): ", tipo, lineaInicio);
        if (lineaPendiente != lineaInicio)
            std::printf("en la línea %d ", lineaPendiente);
        std::printf("%s\n", detallePendiente.c_str());
        erroresSintacticos++;
        ultimaLineaReportada = lineaPendiente;
        hayPendiente = false;
    }
    else if (lineaInicio > ultimaLineaReportada) {
        /* Bison no avisa de un error si ocurre a menos de 3 tokens del anterior.
         * Si la sentencia empezó en una línea posterior, es un error nuevo: se reporta. */
        std::printf("Error: sentencia %s (línea %d): en la línea %d se encontró %s\n",
                    tipo, lineaInicio, yylloc.first_line,
                    nombreToken(YYTRANSLATE(yychar)).c_str());
        erroresSintacticos++;
        ultimaLineaReportada = yylloc.first_line;
    }
}

/* Imprime el error pendiente con el tipo deducido en yyreport_syntax_error */
static void vaciarPendiente() {
    if (!hayPendiente) return;
    std::printf("Error: %s%s (línea %d): %s\n",
                tipoPendiente == "estructura del programa" ? "" : "sentencia ",
                tipoPendiente.c_str(), lineaPendiente, detallePendiente.c_str());
    erroresSintacticos++;
    ultimaLineaReportada = lineaPendiente;
    hayPendiente = false;
}

/* Solo se usa para errores internos de Bison (p. ej. memoria agotada) */
void yyerror(const char *msg) {
    std::printf("Error: %s (línea %d)\n", msg, yylineno);
    erroresSintacticos++;
}

/* Punto de entrada que usa main.cpp */
int analizarSintaxis() {
    int resultado = yyparse();
    vaciarPendiente();
    if (resultado != 0 && erroresSintacticos == 0)
        erroresSintacticos = 1;   /* por seguridad: yyparse falló sin reportar */
    return erroresSintacticos;
}