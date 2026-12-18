cadena_minima(X, Y, Cadena) :-
    mostro(X, _, _, _),
    mostro(Y, _, _, _),
    (   X == Y ->
        Cadena = [X]
    ;   bfs([[X]], Y, [X], CaminoInv),
        reverse(CaminoInv, Cadena)
    ).

% bfs(+ColaCaminos, +Destino, +Visitados, -CaminoInvertido)
bfs([[Y|Resto]|_], Y, _, [Y|Resto]).
bfs([Camino|Cola], Destino, Visitados, Solucion) :-
    Camino = [Actual|_],
    findall(
        [Siguiente|Camino],
        (
            compatibles(Actual, Siguiente),
            mostro(Siguiente, _, _, _),
            \+ memberchk(Siguiente, Visitados)
        ),
        NuevosCaminos
    ),
    findall(S, member([S|_], NuevosCaminos), NuevosNodos),
    append(Visitados, NuevosNodos, Visitados2),
    append(Cola, NuevosCaminos, Cola2),
    Cola2 \= [],
    bfs(Cola2, Destino, Visitados2, Solucion).