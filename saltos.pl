/*
Saltos
En una competencia de saltos, cada competidor puede hacer hasta 5 saltos; 
a cada salto se le asigna un puntaje de 0 a 10. Se define el predicado puntajes 
que relaciona cada competidor con los puntajes de sus saltos, p.ej.

puntajes(hernan,[3,5,8,6,9]).
puntajes(julio,[9,7,3,9,10,2]).
puntajes(ruben,[3,5,3,8,3]).
puntajes(roque,[7,10,10]).

Se pide armar un programa Prolog que a partir de esta información permita consultar:

Ayuda: investigar predicado nth1/3 y nth0/3 en el prolog.

*/
puntajes(hernan,[3,5,8,6,9]).
puntajes(julio,[9,7,3,9,10,2]).
puntajes(ruben,[3,5,3,8,3]).
puntajes(roque,[7,10,10]).

/*1)
Qué puntaje obtuvo un competidor en un salto, p.ej. 
qué puntaje obtuvo Hernán en el salto 4 (respuesta: 6).
*/

puntajeObtenido(Competidor, NroSalto, Puntaje):-
    puntajes(Competidor, ListaPuntajes),
    nth1(NroSalto, ListaPuntajes, Puntaje).

/*2)
Si un competidor está descalificado o no. Un competidor está descalificado si hizo más de 5 saltos. 
En el ejemplo, Julio está descalificado.
*/

descalificado(Competidor):-
    puntajes(Competidor, ListaPuntajes),
    length(ListaPuntajes, CantSaltos),
    CantSaltos > 5.

/*3)
Si un competidor clasifica a la final. Un competidor clasifica a la final si 
la suma de sus puntajes es mayor o igual a 28, o si tiene dos saltos de 8 o más puntos.
*/

clasificaFinal(Competidor):-
    not(descalificado(Competidor)),
    puntajes(Competidor, ListaPuntajes),
    sum_list(ListaPuntajes, PuntajeTotal),
    PuntajeTotal >= 28.

clasificaFinal(Competidor):-
    not(descalificado(Competidor)),
    puntajes(Competidor, ListaPuntajes),
    findall(ListaPuntajes, (member(Puntaje,ListaPuntajes), Puntaje >= 8), Lista),
    length(Lista, Cantidad),
    Cantidad >= 2.

/*V2
clasificaFinal(Competidor):-
    not(descalificado(Competidor)),
    puntajes(Competidor, ListaPuntajes),
    findall(ListaPuntajes, (member(Puntaje,ListaPuntajes), cumpleCondicion(Puntaje)), Lista),
    length(Lista, Cantidad),
    Cantidad >= 2.

cumpleCondicion(Numero):-
    Numero >= 8.
*/