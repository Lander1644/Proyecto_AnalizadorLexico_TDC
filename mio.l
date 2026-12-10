%option noyywrap yylineno nounput noinput
%{
#include <iostream>
#include <fstream>
#include <string>
#include <vector>
#include <algorithm>
#include <cstdio>
#include <cstring>
#include "mio.tab.h"

using namespace std;

vector<string> reservadas, ids, textos, nums;
int erroresLexicos = 0;

void agregar(vector<string>& lista, const string& s) {
    if (find(lista.begin(), lista.end(), s) == lista.end())
        lista.push_back(s);                      // sin repetidos, en orden de aparición
}

char* copia() { // Función para copiar el lexema actual y pasárselo a Bison
    return strdup(yytext);
}

int reservada(int token) {  // Función para registrar la palabra reservada en la tabla y devolver su token
    agregar(reservadas, yytext);
    return token;
}

void errorLexico(const string& msg) {
    cerr << "Error léxico en línea " << yylineno << ": " << msg
         << " '" << yytext << "'" << endl;
    erroresLexicos++;
}

#define YY_USER_ACTION yylloc.first_line = yylloc.last_line = yylineno;
%}

    /*Comillas aceptadas: rectas (") y tipoggráficas en UTF-8 (“ ”)*/
COMILLA \"|\xE2\x80\x9C|\xE2\x80\x9D
    /*Cualquier caracter que no sea comilla ni salto de línea*/
NOCOMILLA [^\"\xE2\n]|\xE2[^\x80\n]|\xE2\x80[^\x9C\x9D\n]

%%

    /*Palabras reservadas*/
"PROGRAMA"  { return reservada(PROGRAMA); }
"FINPROG"   { return reservada(FINPROG); }
"SI"    { return reservada(SI); }
"ENTONCES"  { return reservada(ENTONCES); }
"SINO"  { return reservada(SINO); }
"FINSI" { return reservada(FINSI); }
"MIENTRAS"  { return reservada(MIENTRAS); }
"HACER" { return reservada(HACER); }
"FINM"  { return reservada(FINM); }
"IMPRIME"   { return reservada(IMPRIME); }
"LEE"   { return reservada(LEE); }

    /*Reglas para los iddentificadores*/
[A-Za-z][A-Za-z0-9]{0,15}    { agregar(ids, yytext); yylval.str = copia(); return ID; }
[A-Za-z][A-Za-z0-9]{16,}     { errorLexico("identificador de más de 16 caracteres"); }

    /*Reglas para las literales numéricas*/
0x[0-9A-F]+                  { agregar(nums, yytext); yylval.str = copia(); return VAL; }
0x[0-9A-Za-z]*               { errorLexico("literal hexadecimal inválido"); }
[0-9][0-9A-Za-z]*            { errorLexico("número inválido (debe iniciar con 0x)"); }

    /*Reglas para las literales de texto*/
{COMILLA}{NOCOMILLA}*{COMILLA}  { agregar(textos, yytext); yylval.str = copia(); return TXT; }
{COMILLA}{NOCOMILLA}*   { errorLexico("texto sin cerrar"); }

    /*Reglas para los operadores comparativos y numéricos*/
"=="|">="|"<="|"<>"|">"|"<" { yylval.str = copia(); return OP_REL; }
[=+\-*/()]  { return yytext[0]; }

    /*Reglas para comentarios y espacios*/
^[ \t]*#.*  { yylval.str = copia(); return COMENTARIO; }
[ \t\r]+    {}
\n  {}
[\xC0-\xFF][\x80-\xBF]* { errorLexico("caracter no reconocido"); }
.   { errorLexico("caracter no reconocido"); }
%%

void imprimir(ofstream& f, const string& titulo, const vector<string>& lista) {
    f << titulo << ":" << endl;
    for (const string& s : lista) f << s << endl;
    f << endl;
}


void escribirTablaLex(const char* archivoMio) {  // Función que utilizará el programa principal para escribir la tabla
    string salida = archivoMio;
    size_t punto = salida.rfind('.');
    if (punto != string::npos)
        salida = salida.substr(0, punto);
    salida += ".lex";
    ofstream f(salida);
    imprimir(f, "Palabras reservadas", reservadas);
    imprimir(f,"Identificadores", ids);
    imprimir(f, "Literales de texto", textos);
    imprimir(f, "Literales numéricas", nums);
}
