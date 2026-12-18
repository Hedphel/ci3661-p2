% Mazo propio para el proyecto

mostro(chainsawman, 10, fuego,      3000).
mostro(muerte,      12, oscuridad,  5000).
mostro(conquista,   12, fuego,      4400).
mostro(oscuridad,   11, oscuridad,  5200).
mostro(gravedad,    7,  tierra,     3000).
mostro(tomate,      3,  tierra,     1200).
mostro(cucaracha,   1,  tierra,     1200).
mostro(angel,       7,  luz,        2500).
mostro(pistola,     10, fuego,      4000).

conjuro(mundo_chiquito).

% Mazo
en_mazo(chainsawman, 3).
en_mazo(muerte,      1).
en_mazo(conquista,   2).
en_mazo(oscuridad,   2).
en_mazo(gravedad,    3).
en_mazo(tomate,      3).
en_mazo(cucaracha,   3).
en_mazo(angel,       2).
en_mazo(pistola,     2).
en_mazo(mundo_chiquito, 3).

% Mano
en_mano(chainsawman).
en_mano(gravedad).
en_mano(muerte).
