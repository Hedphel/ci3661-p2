## D1.
**Autor: Alejandro**
¿Cómo garantizan que mundo_chiquito no repita ternas y respete las copias? ¿Dónde aparecen los duplicados si no se hace nada?

**Contexto**: En src/nucleo.pl, terna/3 y mundo_chiquito/0 deben producir todas las jugadas válidas sin repetidos, en orden lexicográfico y respetando la regla de copias (un monstruo B con el mismo nombre que M solo es válido si B está en el mazo, lo cual queda cubierto al exigir en_mazo(B, _) y mostro(B, _, _, _)).

**Opciones**:
1. Confiar en el backtracking de terna/3 e imprimir con forall/2 sin deduplicación ni ordenamiento.
2. Recolectar con findall(M-P-B, terna(M, P, B), Ternas0), ordenar y deduplicar con sort/2 (y en puentes/3, hacer lo mismo sobre P), para luego imprimir con imprimir_ternas/1.

**Decisión**: Se eligió findall/3 seguido de sort/2 en mundo_chiquito/0 (y puentes/3), manteniendo terna/3 declarativa sobre en_mano/1, en_mazo/2, mostro/4 y compatibles/2.

**Consecuencias**: Si no se hace nada, los duplicados aparecen por dos vías: por múltiples cláusulas o múltiples hechos en_mazo/2 para un mismo nombre (si el mazo tiene entradas repetidas antes de validar) y por múltiples caminos o re-evaluaciones al enumerar soluciones con findall/3 sobre hechos dinámicos. Con sort/2 se garantiza orden lexicográfico y ausencia de duplicados en la salida de mundo_chiquito/0 y puentes/3. 

En contraposición, mundo_chiquito/0 materializa todas las ternas en memoria antes de imprimir (aceptable para tamaños de mazo de juego) y, si en_mazo/2 tiene copias inválidas o repetidas, eso no se filtra dentro de terna/3 sino que se reporta en errores_mazo/1.

## D2.
**Autor: Alejandro**
¿Cómo reúne errores_mazo todos los errores? ¿Qué papel juegan findall y la negación, y en qué casos la negación sería insegura?

**Contexto**: En src/validacion.pl, errores_mazo/1 debe devolver una lista ordenada y sin duplicados con los errores de catálogo, mazo y mano (y mazo_valido/0 se define como errores_mazo([])).

**Opciones**:
1. Cortocircuito con cortes (!) en el primer error encontrado (fallando rápido en mazo_valido/0, pero perdiendo el reporte completo).
2. Recolectar cada categoría de error con findall/3 (E1 a E8), unirlas con append/2 y normalizar con sort/2.

**Decisión**: Se optó por findall/3 por categoría + append/2 + sort/2 en errores_mazo/1, combinando findall/3 con negación por fallo (\+) para comprobar ausencias (rango inválido, atributo fuera de catálogo, carta no en catálogo o ausencia de mostro/4).

**Consecuencias**: findall/3 aísla cada regla de validación para que un tipo de error no oculte a los demás, y sort/2 elimina duplicados y ordena el resultado. La negación (\+) es segura aquí porque las variables relevantes quedan instanciadas por los generadores previos (en_mazo/2, en_mano/1, mostro/4, conjuro/1) antes de entrar a \+. Sería insegura si se evaluara carta_en_catalogo(N) o atributo_valido(V) con N o V sin instanciar (por la semántica de negación por fallo, un fallo por falta de ligadura se invertiría en éxito) o si se usara para excluir candidatos antes de generarlos. Como desventaja, repetida_en_mazo/1 y duplicada/1 re-escanean los hechos dinámicos con un findall/3 interno por cada carta, lo que tiene costo cuadrático en mazos grandes.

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