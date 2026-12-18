# ci3661-p2
Proyecto #2 en Prolog para la materia CI3661 - Laboratorio de Lenguajes de Programación I, correspondiente a Mundo Chiquito, un juego de creación de mazos con *Mostros*.

## Integrantes
- Samuel Piña, 23-10515
- Alejandro de Vincenzo, 19-10109

## Estructura del proyecto

`mundo_chiquito.pl`: punto de entrada y hechos dinámicos.
`src/nucleo.pl`: compatibilidad, ternas, puentes/3 y mundo_chiquito/0.
`src/busqueda.pl`: cadena_minima/3 con búsqueda en anchura (BFS).
`src/validacion.pl`: errores_mazo/1 y mazo_valido/0.
`src/archivos.pl`: cargar_mazo/1 y guardar_mazo/1.
`src/consultas.pl`: operadores, cartas/2 y DCG de leer_consulta/2.
`mazos/`: mazos de ejemplo y el mazo propio.
`pruebas.pl`: suite de pruebas en plunit.

## Instalación y uso

Este proyecto usa SWI-Prolog. Se inicia en el intérprete con el comando:

```
swipl mundo_chiquito.pl
```

Las pruebas se ejecutan con:
```
swipl -g run_tests -t halt pruebas.pl
```