## D3. 
**Autor: Samuel**
*La DCG de las consultas: ¿cómo obtienen la precedencia correcta de no, y, o? ¿Qué pasa con la recursión por la izquierda?*

**Contexto**: En consultas.pl, la gramática de leer_consulta/2 debe traducir las condiciones en español con no, y y o (sin paréntesis) a términos de Prolog respetando la precedencia de op(900, fy, no), op(950, xfy, y) y op(960, xfy, o).

**Opciones**: 
1. Hacer recursión por la izquierda o por la derecha
2. Estratificar la gramática en un no terminal por cada nivel de precedencia vs. parsear una lista plana de condiciones y operadores para reordenar el árbol después.

**Decisión**: Se decidió usar la recursión por la derecha, además de estratificar la gramática de menor a mayor precedencia (cond_o//1 → cond_y//1 → cond_no//1 → cond_simple//1). 

**Consecuencias**: Esto permite que la gramática respete las reglas dadas y que no haya desbordamiento de pila. Si se escribiera la recursión por la izquierda (ejemplo: cond_o(A o B) --> cond_o(A), [o], cond_y(B)), entraría en recursión infinita, ocasionando un desbordamiento de pila, sin llegar a consumir tokens. Como desventaja, si en el futuro se agregaran más operadores o paréntesis, habría que añadir nuevos niveles o reglas a la gramática.