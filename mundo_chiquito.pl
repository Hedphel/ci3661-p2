% Alejandro De Vincenzo 19-10109
% Samuel Piña 23-10515

:- encoding(utf8).

:- dynamic mostro/4.
:- dynamic conjuro/1.
:- dynamic en_mazo/2.
:- dynamic en_mano/1.

% cargar_mazo(+Archivo): limpia los hechos actuales del mazo y carga los del archivo.
cargar_mazo(Archivo) :-
    retractall(mostro(_, _, _, _)),
    retractall(conjuro(_)),
    retractall(en_mazo(_, _)),
    retractall(en_mano(_)),
    open(Archivo, read, Stream),
    leer_archivo(Stream),
    close(Stream).

leer_archivo(Stream) :-
    read(Stream, Hecho),
    procesar_hecho(Hecho, Stream).

% Corte rojo: marca el fin del archivo y evita que se intente
% insertar como hecho o seguir leyendo tras llegar al final.
procesar_hecho(end_of_file, _) :- !.
procesar_hecho(Hecho, Stream) :-
    assertz(Hecho),
    leer_archivo(Stream).

% guardar_mazo(+Archivo): guarda los hechos actuales para poder recargarlos igual.
guardar_mazo(Archivo) :-
    open(Archivo, write, Stream),
    forall(mostro(N, Niv, Atr, Pod),
           format(Stream, 'mostro(~q, ~w, ~q, ~w).~n', [N, Niv, Atr, Pod])),
    forall(conjuro(N),
           format(Stream, 'conjuro(~q).~n', [N])),
    forall(en_mazo(N, K),
           format(Stream, 'en_mazo(~q, ~w).~n', [N, K])),
    forall(en_mano(N),
           format(Stream, 'en_mano(~q).~n', [N])),
    close(Stream).