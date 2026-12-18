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
