## D3. 
**Autor: Samuel**
*La DCG de las consultas: ¿cómo obtienen la precedencia correcta de no, y, o? ¿Qué pasa con la recursión por la izquierda?*

**Contexto**: En consultas.pl, la gramática de leer_consulta/2 debe traducir las condiciones en español con no, y y o (sin paréntesis) a términos de Prolog respetando la precedencia de op(900, fy, no), op(950, xfy, y) y op(960, xfy, o).

**Opciones**: 
1. Hacer recursión por la izquierda o por la derecha
2. Estratificar la gramática en un no terminal por cada nivel de precedencia vs. parsear una lista plana de condiciones y operadores para reordenar el árbol después.

**Decisión**: Se decidió usar la recursión por la derecha, además de estratificar la gramática de menor a mayor precedencia (`cond_o//1` → `cond_y//1` → `cond_no//1` → `cond_simple//1`). 

**Consecuencias**: Esto permite que la gramática respete las reglas dadas y que no haya desbordamiento de pila. Si se escribiera la recursión por la izquierda (ejemplo: `cond_o(A o B) --> cond_o(A), [o], cond_y(B)`), entraría en recursión infinita, ocasionando un desbordamiento de pila, sin llegar a consumir tokens. Como desventaja, si en el futuro se agregaran más operadores o paréntesis, habría que añadir nuevos niveles o reglas a la gramática.

### D4. 
**Autor:** Samuel
*Los cortes que usaron: ¿cuáles son rojos? ¿Se podían evitar?*

**Contexto:** En el proyecto se usaron tres cortes (`!`), todos clasificados como **cortes rojos** porque quitar cualquiera de ellos cambia las soluciones devueltas por *backtracking*:
1. `contar_iguales/3` en `src/nucleo.pl`: evita que, cuando `X == Y`, en *backtracking* la segunda cláusula devuelva 0.
2. `procesar_hecho/2` en `src/archivos.pl`: evita que al llegar a `end_of_file` la segunda cláusula intente hacer `assertz(end_of_file)` y seguir leyendo el *stream*.
3. `tokenizar/2` en `src/consultas.pl`: evita que una cadena numérica como "5" se tokenice también como el átomo '5' en la segunda cláusula.

**Opciones consideradas:**
1. Mantener cláusulas mutuamente excluyentes mediante guardas explícitas (`X \== Y`, `Hecho \= end_of_file`, `\+ number_string(_, Str)`) o `->` (*if-then-else*), sin usar `!`.
2. Usar un corte rojo (`!`) en la primera cláusula para podar la segunda de forma concisa, documentando cada corte.

**Decisión:** Se optó por usar cortes rojos (`!`) en esos tres predicados auxiliares, manteniendo cada uno documentado con su comentario correspondiente.

**Consecuencias:**
Por un lado, el código queda más corto y evita reevaluar la condición negada en la segunda cláusula.
Por el otro, los predicados pierden pureza declarativa (el orden de las cláusulas es crítico y las segundas cláusulas no son válidas por sí solas). Sí se podían evitar fácilmente: en `contar_iguales/3` agregando `X \== Y`, en `procesar_hecho/2` agregando `Hecho \= end_of_file`, y en `tokenizar/2` usando `\+ number_string(_, Str)` o `(number_string(Num, Str) -> ... ; ...)`.