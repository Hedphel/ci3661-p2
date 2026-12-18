:- op(900, fy,  no).
:- op(950, xfy, y).
:- op(960, xfy, o).

cartas(Cond, L) :-
    findall(
        Nombre,(
            mostro(Nombre, Nivel, Atributo, Poder),
            eval_cond(Cond, Nivel, Atributo, Poder)
        ), Nombres
    ), sort(Nombres, L).

eval_cond(A y B, N, At, P) :-
    eval_cond(A, N, At, P),
    eval_cond(B, N, At, P).
eval_cond(A o B, N, At, P) :-
    (   eval_cond(A, N, At, P)
    ;   eval_cond(B, N, At, P)
    ).
eval_cond(no A, N, At, P) :-
    \+ eval_cond(A, N, At, P).

eval_cond(Car Op Val, N, At, P) :-
    valor_car(Car, N, At, P, ValorReal),
    eval_op(Op, ValorReal, Val).

valor_car(nivel,    N, _,  _, N).
valor_car(atributo, _, At, _, At).
valor_car(poder,    _, _,  P, P).

eval_op(=,  X, Y) :- X = Y.
eval_op(\=, X, Y) :- X \= Y.
eval_op(<,  X, Y) :- number(X), number(Y), X < Y.
eval_op(>,  X, Y) :- number(X), number(Y), X > Y.
eval_op(>=, X, Y) :- number(X), number(Y), X >= Y.
eval_op(=<, X, Y) :- number(X), number(Y), X =< Y.

% leer_consulta/2
leer_consulta(Texto, Consulta) :-
    string_lower(Texto, Minus),
    normalizar_tildes(Minus, Limpio),
    split_string(Limpio, " \t\n\r", " \t\n\r", Partes),
    exclude(=( ""), Partes, NoVacias),
    maplist(tokenizar, NoVacias, Tokens),
    phrase(consulta(Consulta), Tokens).

normalizar_tildes(Str, Out) :-
    atom_string(Atom, Str),
    atomic_list_concat(TrozoA, 'á', Atom),
    atomic_list_concat(TrozoA, 'a', A1),
    % TODO: repetir para las demás tildes
    atom_string(A1, Out).

tokenizar(Str, Num) :-
    number_string(Num, Str), !. % corte verde: excluye ramas no numéricas
tokenizar(Str, Atom) :-
    atom_string(Atom, Str).
