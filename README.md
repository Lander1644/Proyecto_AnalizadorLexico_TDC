# Analizador léxico y sintáctico del lenguaje MIO

Proyecto final de Teoría de la Computación. Es un programa en C++ que revisa si un programa escrito en el lenguaje inventado **MIO** es correcto, primero en su léxico y después en su sintaxis. Está hecho con **Flex** (léxico) y **Bison** (sintáctico).

## Cómo funciona

El análisis tiene dos etapas, una después de la otra:

1. **Análisis léxico (`mio.l`)**: lee el archivo `.mio` y lo divide en tokens (palabras reservadas, identificadores, números hexadecimales, textos y operadores). Genera un archivo `.lex` con el mismo nombre que el programa, donde aparecen las palabras reservadas, los identificadores, las literales de texto y las literales numéricas que encontró, sin repetir.
   Si encuentra errores léxicos, los reporta con su número de línea y **no** pasa a la siguiente etapa.

2. **Análisis sintáctico (`mio.y`)**: revisa que los tokens sigan la gramática del lenguaje. Si hay errores, indica el tipo de sentencia, la línea, lo que encontró y lo que se esperaba, y sigue analizando para reportar todos los errores. Si no hay ninguno, muestra `Compilación exitosa`.

`main.cpp` abre el archivo y ejecuta las dos etapas en orden.

## El lenguaje MIO

```
PROGRAMA Ejemplo
# Esto es un comentario
LEE Limite
Contador = 0x0
MIENTRAS Contador < Limite HACER
    SI Contador == 0xA ENTONCES
        IMPRIME "Llegamos a diez"
    SINO
        IMPRIME Contador
    FINSI
    Contador = Contador + 0x1
FINM
FINPROG
```

- **Palabras reservadas:** `PROGRAMA FINPROG SI ENTONCES SINO FINSI MIENTRAS HACER FINM IMPRIME LEE`
- **Identificadores:** empiezan con una letra, solo llevan letras y números, y tienen como máximo 16 caracteres.
- **Números:** solo hexadecimales con `0x` y letras mayúsculas (`0x1A`).
- **Textos:** entre comillas, en una sola línea.
- **Operadores:** `= + - * / ( )` y los relacionales `== <> < > <= >=`.
- **Comentarios:** líneas que empiezan con `#`.

Los tokens y sus expresiones regulares están en [TOKENS.md](TOKENS.md).

## Manual de uso

**Requisitos:** `g++`, `flex`, `bison` y `make` (en Windows, por ejemplo, con MSYS2).

1. Compilar el analizador:
   ```
   make
   ```
2. Analizar un programa:
   ```
   ./mio programa.mio
   ```
   Ejemplo: `./mio pruebas/correcto3.mio`
3. Revisar el resultado en la terminal y la tabla de tokens en `programa.lex`.
4. Borrar los archivos generados:
   ```
   make clean
   ```

En la carpeta `pruebas/` hay programas correctos (`correcto*.mio`), con errores léxicos (`errores*.mio`) y con errores sintácticos (`sintaxis*.mio`).