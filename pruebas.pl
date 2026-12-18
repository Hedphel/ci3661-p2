:- encoding(utf8).
:- consult(mundo_chiquito).
:- use_module(library(plunit)).

cargar_ejemplo :- cargar_mazo('mazos/mitakihara.pl').

% Mazo mínimo en memoria para probar casos específicos de núcleo y búsqueda
cargar_mazo_minimo :-
    retractall(mostro(_, _, _, _)),
    retractall(conjuro(_)),
    retractall(en_mazo(_, _)),
    retractall(en_mano(_)),
    assertz(mostro(uno,  5, luz,    2100)),
    assertz(mostro(dos,  7, luz,    2400)),
    assertz(mostro(tres, 7, viento, 2500)),
    assertz(mostro(aislado, 12, divino, 9950)),
    assertz(conjuro(hechizo)),
    assertz(en_mazo(uno, 2)),
    assertz(en_mazo(dos, 1)),
    assertz(en_mazo(tres, 1)),
    assertz(en_mazo(hechizo, 1)),
    assertz(en_mano(uno)),
    assertz(en_mano(dos)),
    assertz(en_mano(tres)).

:- begin_tests(nucleo_propio, [setup(cargar_mazo_minimo)]).

test(compatibles_exactamente_una) :-
    compatibles(uno, dos),
    compatibles(dos, tres),
    \+ compatibles(uno, tres),
    \+ compatibles(uno, uno).

test(terna_con_y_sin_copia, [nondet]) :-
    terna(uno, dos, uno),
    terna(dos, tres, dos),
    \+ terna(uno, hechizo, _),
    \+ terna(_, _, hechizo).

test(puentes_vacio_y_no_vacio) :-
    puentes(uno, tres, Ps1), Ps1 == [dos],
    puentes(uno, aislado, Ps2), Ps2 == [].

test(mundo_chiquito_seis_lineas) :-
    with_output_to(string(S), mundo_chiquito),
    split_string(S, "\n", "", Ls0),
    exclude(=(""), Ls0, Ls),
    Ls == [
        "dos tres dos",
        "dos uno dos",
        "tres dos tres",
        "tres dos uno",
        "uno dos tres",
        "uno dos uno"
    ].

:- end_tests(nucleo_propio).

:- begin_tests(busqueda_propia, [setup(cargar_mazo_minimo)]).

test(cadena_minima_y_sin_camino, [nondet]) :-
    cadena_minima(uno, tres, C),
    C == [uno, dos, tres],
    \+ cadena_minima(uno, aislado, _).

:- end_tests(busqueda_propia).

:- begin_tests(validacion_propia).

test(mazo_valido_ejemplo) :-
    cargar_ejemplo,
    mazo_valido,
    errores_mazo([]).

test(todos_los_tipos_de_error) :-
    cargar_mazo('mazos/invalido_validacion.pl'),
    \+ mazo_valido,
    errores_mazo(Es),
    msort(Es, Ord),
    Es == Ord,
    memberchk(copias_invalidas(kyubey, 4), Es),
    memberchk(copias_invalidas(homura, 0), Es),
    memberchk(repetida_en_mazo(mami), Es),
    memberchk(desconocida(sayaka), Es),
    memberchk(mano_no_mostro(contrato), Es),
    memberchk(duplicada(madoka), Es),
    memberchk(nivel_invalido(walpurgis, 13), Es),
    memberchk(poder_invalido(kyubey, 75), Es),
    memberchk(atributo_invalido(homura, tiempo), Es).

:- end_tests(validacion_propia).

:- begin_tests(archivos_propios, [setup(cargar_ejemplo)]).

test(ida_y_vuelta_completa) :-
    findall(mostro(N, Niv, Atr, Pod), mostro(N, Niv, Atr, Pod), M0), sort(M0, MS0),
    findall(conjuro(N), conjuro(N), C0), sort(C0, CS0),
    findall(en_mazo(N, K), en_mazo(N, K), D0), sort(D0, DS0),
    findall(en_mano(N), en_mano(N), H0), sort(H0, HS0),
    tmp_file(mazo_propio, F),
    guardar_mazo(F),
    cargar_mazo(F),
    findall(mostro(N, Niv, Atr, Pod), mostro(N, Niv, Atr, Pod), M1), sort(M1, MS1),
    findall(conjuro(N), conjuro(N), C1), sort(C1, CS1),
    findall(en_mazo(N, K), en_mazo(N, K), D1), sort(D1, DS1),
    findall(en_mano(N), en_mano(N), H1), sort(H1, HS1),
    MS0 == MS1, CS0 == CS1, DS0 == DS1, HS0 == HS1.

:- end_tests(archivos_propios).

:- begin_tests(consultas_propias, [setup(cargar_ejemplo)]).

test(cartas_comparadores_y_sin_sentido) :-
    cartas(nivel =< 3 y poder >= 0, L1),
    L1 == [kyubey, nagisa],
    cartas(atributo \= oscuridad y nivel >= 8, L2),
    L2 == [madoka, oktavia],
    cartas(atributo > luz, L3),
    L3 == [].

test(leer_precedencia_no_y_o) :-
    leer_consulta("cartas con no nivel 1 y atributo luz o poder mayor que 3000", Q),
    Q == cartas((no nivel = 1 y atributo = luz) o poder > 3000).

test(leer_asociatividad_y_doble_no) :-
    leer_consulta("cartas con no no nivel 8 y atributo luz y poder 2500", Q),
    Q == cartas((no no nivel = 8) y (atributo = luz y poder = 2500)).

test(leer_mayusculas_espacios_y_tildes) :-
    leer_consulta("  CUÁNTAS   cartas   con   ATRIBUTO   luz  o  atributo   agua ", Q1),
    Q1 == cuantas(atributo = luz o atributo = agua),
    leer_consulta("  PUENTES  de   madoka   a   homura ", Q2),
    Q2 == puentes(madoka, homura),
    leer_consulta("  CADENA   de  kyubey  a  walpurgis ", Q3),
    Q3 == cadena(kyubey, walpurgis).

test(leer_consulta_invalida, fail) :-
    leer_consulta("cartas con nivel mayor que cinco", _).

:- end_tests(consultas_propias).
