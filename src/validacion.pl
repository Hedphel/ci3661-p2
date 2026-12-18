% mazo_valido/0: tiene éxito si no hay errores en el catálogo,
% el mazo ni la mano actuales.
mazo_valido :-
    errores_mazo([]).

% errores_mazo(-Es): "Es" es la lista ordenada, sin repetidos,
% de todos los errores detectados en los hechos dinámicos.
errores_mazo(Es) :-
    findall(copias_invalidas(N, K),
            ( en_mazo(N, K),
              \+ (integer(K), K >= 1, K =< 3) ),
            E1),
    findall(repetida_en_mazo(N),
            ( en_mazo(N, _),
              findall(K, en_mazo(N, K), Ks),
              length(Ks, Len),
              Len >= 2 ),
            E2),
    findall(desconocida(N),
            ( ( en_mazo(N, _), \+ carta_en_catalogo(N) )
            ; ( en_mano(N), \+ carta_en_catalogo(N) ) ),
            E3),
    findall(mano_no_mostro(N),
            ( en_mano(N),
              conjuro(N),
              \+ mostro(N, _, _, _) ),
            E4),
    findall(duplicada(N),
            ( mostro(N, _, _, _),
              findall(m, mostro(N, _, _, _), Ms),
              length(Ms, LenM),
              LenM >= 2
            ; conjuro(N),
              findall(c, conjuro(N), Cs),
              length(Cs, LenC),
              LenC >= 2 ),
            E5),
    findall(nivel_invalido(N, V),
            ( mostro(N, V, _, _),
              \+ (integer(V), V >= 1, V =< 12) ),
            E6),
    findall(poder_invalido(N, V),
            ( mostro(N, _, _, V),
              \+ (integer(V), V >= 0, 0 =:= V mod 50) ),
            E7),
    findall(atributo_invalido(N, V),
            ( mostro(N, _, V, _),
              \+ atributo_valido(V) ),
            E8),
    append([E1, E2, E3, E4, E5, E6, E7, E8], Todos),
    sort(Todos, Es).

% carta_en_catalogo(?N): N aparece como ULTRA MOSTRO o como conjuro.
carta_en_catalogo(N) :- mostro(N, _, _, _).
carta_en_catalogo(N) :- conjuro(N).

% atributo_valido(+V): los 7 atributos válidos del catálogo.
% 7 palabras: E S E N C I A
atributo_valido(luz).
atributo_valido(oscuridad).
atributo_valido(fuego).
atributo_valido(agua).
atributo_valido(tierra).
atributo_valido(viento).
atributo_valido(divino).