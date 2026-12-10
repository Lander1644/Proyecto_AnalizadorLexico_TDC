#include <cstdio>
#include <iostream>
#include "mio.tab.h"

using namespace std;

extern FILE* yyin;
extern int yylineno;
extern int yylex();
extern void yyrestart(FILE* archivo);
extern int erroresLexicos;
void escribirTablaLex(const char* archivoMio);

int main(int argc, char** argv) {
    if (argc < 2) {
        cerr << "Uso: " << argv[0] << " programa.mio\n";
        return 1;
    }

    yyin = fopen(argv[1], "r");

    if (!yyin) {
        cerr << "No se pudo abrir el archivo " << argv[1] << "\n";
        return 1;
    }

    cout << ">> Resultado del análisis léxico\n";
    while (yylex() != 0) {}
    escribirTablaLex(argv[1]);
    if (erroresLexicos > 0) {
        cout << "Se encontraron " << erroresLexicos << " errores léxicos\n";
        cout << "No se realiza el análisis sintáctico.\n";
        fclose(yyin);
        return 1;
    }
    cout << "El léxico del programa es correcto. Se generó la tabla de tokens.\n";

    cout << ">> Resultado del análisis sintáctico\n";
    rewind(yyin);
    yyrestart(yyin);
    yylineno = 1;

    int errores = analizarSintaxis();
    fclose(yyin);

    if (errores == 0) {
        cout << "Compilación exitosa\n";
        return 0;
    }
    cout << "Error en la compilación: " << errores << (errores == 1 ? " error sintáctico.\n" : " errores sintácticos.\n");
    return 1;
}