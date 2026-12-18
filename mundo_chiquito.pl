% Alejandro De Vincenzo 19-10109
% Samuel Piña 23-10515

:- encoding(utf8).

:- dynamic mostro/4.
:- dynamic conjuro/1.
:- dynamic en_mazo/2.
:- dynamic en_mano/1.

% compatibles(?A, ?B): los MOSTROS A y B son distintos y comparten
% una característica (nivel, atributo o poder).
compatibles(A, B) :-
    mostro(A, NivA, AtrA, PodA),
    mostro(B, NivB, AtrB, PodB),
    A \== B,
    contar_iguales(NivA, NivB, C1),
    contar_iguales(AtrA, AtrB, C2),
    contar_iguales(PodA, PodB, C3),
    Total is C1 + C2 + C3,
    Total =:= 1.

% contar_iguales(+X, +Y, -N): N es 1 si X y Y son iguales, 0 si no.
% Corte rojo: evita que si son iguales se evalúe la segunda cláusula
% y devuelva 0 en backtracking.
contar_iguales(X, Y, 1) :- X == Y, !.
contar_iguales(_, _, 0).

% terna(?M, ?P, ?B): M es un MOSTRO de la mano, P un MOSTRO del mazo
% compatible con M, y B un SUPER MOSTRO del mazo compatible con P.
terna(M, P, B) :-
    en_mano(M),
    mostro(M, _, _, _),
    en_mazo(P, _),
    mostro(P, _, _, _),
    compatibles(M, P),
    en_mazo(B, _),
    mostro(B, _, _, _),
    compatibles(P, B).

% puentes(+M, +B, -Ps): Ps es la lista ordenada y sin repetidos de los
% MEGA MOSTROS del mazo que sirven de puente entre M y B. Es [] si no hay.
puentes(M, B, Ps) :-
    findall(P, terna(M, P, B), Ps0),
    sort(Ps0, Ps).

% mundo_chiquito/0: imprime todas las ternas válidas sin repetidos y en
% orden lexicográfico, viene una por línea y están separadas por espacio.
mundo_chiquito :-
    findall(M-P-B, terna(M, P, B), Ternas0),
    sort(Ternas0, Ternas),
    imprimir_ternas(Ternas).

% imprimir_ternas(+Lista): recorre la lista de ternas y las muestra en la consola.
imprimir_ternas([]).
imprimir_ternas([M-P-B | Culo]) :-
    format("~w ~w ~w~n", [M, P, B]),
    imprimir_ternas(Culo).

% TO DO: el resto del proyecto, jaja obvio.