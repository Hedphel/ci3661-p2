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
