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

eval_cond(Cond, N, At, P) :-
    Cond =.. [Op, Car, Val],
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
    once(phrase(consulta(Consulta), Tokens)).

normalizar_tildes(Str, Out) :-
    atom_string(Atom0, Str),
    foldl(reemplazar_tilde,
          ['á'-'a', 'é'-'e', 'í'-'i', 'ó'-'o', 'ú'-'u', 'ü'-'u'],
          Atom0, Atom),
    atom_string(Atom, Out).

reemplazar_tilde(Vieja-Nueva, AtomIn, AtomOut) :-
    atomic_list_concat(Trozos, Vieja, AtomIn),
    atomic_list_concat(Trozos, Nueva, AtomOut).

tokenizar(Str, Num) :-
    number_string(Num, Str), !. % corte rojo: evita que un número se tokenice también como átomo en backtracking
tokenizar(Str, Atom) :-
    atom_string(Atom, Str).

% Gramática de consultas
consulta(ternas(X))     --> [ternas, con, X], { atom(X) }.
consulta(puentes(X, Y)) --> [puentes, de, X, a, Y], { atom(X), atom(Y) }.
consulta(cadena(X, Y))  --> [cadena, de, X, a, Y], { atom(X), atom(Y) }.
consulta(cartas(Cond))  --> [cartas, con], cond_o(Cond).
consulta(cuantas(Cond)) --> [cuantas, cartas, con], cond_o(Cond).

cond_o(Cond) -->
    cond_y(A),
    (   [o] -> cond_o(B), { Cond = (A o B) }
    ;   { Cond = A }
    ).

cond_y(Cond) -->
    cond_no(A),
    (   [y] -> cond_y(B), { Cond = (A y B) }
    ;   { Cond = A }
    ).

cond_no(Cond) -->
    (   [no] -> cond_no(A), { Cond = (no A) }
    ;   cond_simple(Cond)
    ).

cond_simple(nivel > V)    --> [nivel, mayor, que, V], { number(V) }.
cond_simple(nivel < V)    --> [nivel, menor, que, V], { number(V) }.
cond_simple(nivel = V)    --> [nivel, V], { number(V) }.
cond_simple(poder > V)    --> [poder, mayor, que, V], { number(V) }.
cond_simple(poder < V)    --> [poder, menor, que, V], { number(V) }.
cond_simple(poder = V)    --> [poder, V], { number(V) }.
cond_simple(atributo = V) --> [atributo, V], { atom(V) }.
