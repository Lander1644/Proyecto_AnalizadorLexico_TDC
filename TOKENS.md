# Contrato de tokens del lenguaje MIO

Este archivo y la lista de `%token` en `mio.y` son el acuerdo entre el analizador léxico y el sintáctico.
Si alguien cambia un token, actualiza los dos y avisa al equipo.

## Tokens

| Token (en el código) | Clase en `programa.lex` | Expresión regular (Flex) | Valor (`yylval`) |
|---|---|---|---|
| `PROGRAMA` `FINPROG` `SI` `ENTONCES` `SINO` `FINSI` `MIENTRAS` `HACER` `FINM` `IMPRIME` `LEE` | Palabras reservadas | la palabra literal, p. ej. `"PROGRAMA"` | — |
| `ID` | Identificadores | `[A-Za-z][A-Za-z0-9]*` y después comprobar `yyleng <= 16` | `str` |
| `VAL` | Literales numéricas | `0x[0-9A-F]+` | `str` |
| `TXT` | Literales de texto | `\"[^\"\n]*\"` y también comillas tipográficas “ ” (ver decisiones) | `str` |
| `OP_REL` | — (no va en la tabla) | `">="` `"<="` `"<>"` `"=="` `">"` `"<"` | `str` |
| `COMENTARIO` | — (no va en la tabla) | `#.*` | `str` |
| `'='` | — | `"="` | — |
| `'+'` `'-'` `'*'` `'/'` | — | el carácter | — |
| `'('` `')'` | — | el carácter | — |

## Reglas de orden en Flex

1. Las palabras reservadas van **antes** que la regla de `ID`. Si no, `PROGRAMA` se reconocería como identificador.
2. `>=`, `<=`, `<>` y `==` van antes que `>`, `<` y `=`. Flex ya prefiere la coincidencia más larga, pero así queda más claro.
3. La última regla es `.`: cualquier carácter que no encaje es un **error léxico** y se reporta con `yylineno`.

## Errores léxicos que hay que detectar

- Un identificador de más de 16 caracteres.
- Un número sin `0x` (`123`) o un hexadecimal con letras inválidas (`0xG1`, `0xff` si solo se aceptan mayúsculas).
- Un texto sin la comilla de cierre.
- Cualquier carácter que no pertenezca al lenguaje (`@`, `$`, `;`, etc.).
