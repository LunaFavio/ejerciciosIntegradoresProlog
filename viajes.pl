/*
Viajes
Una agencia de viajes lleva un registro con todos los vuelos que maneja de la siguiente manera:

vuelo(Codigo de vuelo, capacidad en toneladas, [lista de destinos]).

Esta lista de destinos está compuesta de la siguiente manera:

escala(ciudad, tiempo de espera)
tramo(tiempo en vuelo)

Siempre se comienza de una ciudad (escala) y se termina en otra 
(no puede terminar en el aire al vuelo), con tiempo de vuelo entre medio de las ciudades. 
Considerar que los viajes son de ida y de vuelta por la misma ruta.

*/

vuelo("ARG845", 30, [escala(rosario,0), tramo(2), escala(buenosAires,0)]).

vuelo("ARG84", 30, [escala(rosario,0), tramo(2), escala(buenosAires,5), tramo(2), escala(ushuaia,0)]).

vuelo("MH101", 95, [escala(kualaLumpur,0), tramo(9), escala(capeTown,2), tramo(15), escala(buenosAires,0)]).

vuelo("DLH470", 60, [escala(berlin,0), tramo(9), escala(washington,2), tramo(2), escala(nuevaYork,0)]).

vuelo("AAL1803", 250, [escala(nuevaYork,0), tramo(1), escala(washington,2),
tramo(3), escala(ottawa,3), tramo(15), escala(londres,4), tramo(1),
escala(paris,0)]).

vuelo("BLE849", 175, [escala(paris,0), tramo(2), escala(berlin,1), tramo(3),
escala(kiev,2), tramo(2), escala(moscu,4), tramo(5), escala(seul,2), tramo(3), escala(tokyo,0)]).

vuelo("NPO556", 150, [escala(kiev,0), tramo(1), escala(moscu,3), tramo(5),escala(nuevaDelhi,6), tramo(2), escala(hongKong,4), tramo(2), escala(shanghai,5), tramo(3), escala(tokyo,0)]).

vuelo("DSM3450", 75, [escala(santiagoDeChile,0), tramo(1), escala(buenosAires,2), tramo(7), 
escala(washington,4), tramo(15), escala(berlin,3), tramo(15), escala(tokyo,0)]).

%Definir los siguientes predicados; en todos vamos a identificar cada vuelo por su código.

/*1)
tiempoTotalVuelo/2 : Relaciona un vuelo con el tiempo que lleva en total, 
contando las esperas en las escalas (y eventualmente en el origen y/o destino) más el tiempo de vuelo.
*/

tiempoTotalVuelo(CodigoVuelo, TiempoTotal):-
    vuelo(CodigoVuelo, _, ListaDestinos),
    tiempoDestino(ListaDestinos, 0, TiempoTotal).

tiempoDestino([], Acumulador, Acumulador).

tiempoDestino([escala(_, TiempoEspera) | Destinos], Acumulador, TiempoTotal):-
    NuevoTiempo is Acumulador + TiempoEspera,
    tiempoDestino(Destinos, NuevoTiempo, TiempoTotal).

tiempoDestino([tramo(TiempoVuelo) | Destinos], Acumulador, TiempoTotal):-
    NuevoTiempo is Acumulador + TiempoVuelo,
    tiempoDestino(Destinos, NuevoTiempo, TiempoTotal).

/*2)
escalaAburrida/2 : Relaciona un vuelo con cada una de sus escalas aburridas; 
una escala es aburrida si hay que esperar mas de 3 horas.
*/

escalaAburrida(CodigoVuelo,EscalasAburridas):-
    vuelo(CodigoVuelo,_, ListaDestinos),
    listaAburridas(ListaDestinos, EscalasAburridas).

listaAburridas([], []).

listaAburridas([escala(L,T)|RestoDestinos], [escala(L,T)|RestoEscalasAburridas]):-
    T > 3,
    listaAburridas(RestoDestinos, RestoEscalasAburridas).

listaAburridas([escala(L,T)|RestoDestinos], EscalasAburridas):-
    T =< 3,
    listaAburridas(RestoDestinos, EscalasAburridas).

listaAburridas([tramo(_)|RestoDestinos], EscalasAburridas):-
    listaAburridas(RestoDestinos, EscalasAburridas).

/*3)
ciudadesAburridas/2 : Relaciona un vuelo con la lista de ciudades de sus escalas aburridas.
*/

ciudadesAburridas(Vuelo,CiudadesAburridas):-
    escalaAburrida(Vuelo, EscalasAburridas),
    listaCiudades(EscalasAburridas, CiudadesAburridas).

listaCiudades([],[]).

listaCiudades([escala(C,_)| RestoEscalas], [C|RestoCiudades]):-
    listaCiudades(RestoEscalas,RestoCiudades).

/*4)
vueloLargo/1: Si un vuelo pasa 10 o más horas en el aire, entonces es un vuelo largo. 
OJO que dice "en el aire", en este punto no hay que contar las esperas en tierra. 
conectados/2: Relaciona 2 vuelos si tienen al menos una ciudad en común.
*/

vueloLargo(Vuelo):-
    vuelo(Vuelo, _, ListaDestinos),
    tiempoTramos(ListaDestinos, 0, TiempoTotal),
    TiempoTotal >= 10.

tiempoTramos([], Acumulador, Acumulador).

tiempoTramos([tramo(TiempoVuelo) | Destinos], Acumulador, TiempoTotal):-
    NuevoTiempo is Acumulador + TiempoVuelo,
    tiempoTramos(Destinos, NuevoTiempo, TiempoTotal).

tiempoTramos([escala(_,_) | Destinos], Acumulador, TiempoTotal):-
    tiempoTramos(Destinos, Acumulador, TiempoTotal).

/*4)b 
conectados/2: Relaciona 2 vuelos si tienen al menos una ciudad en común.
*/

conectados(Vuelo, Vuelo2):-
    vuelo(Vuelo, _, ListaDestinos),
    vuelo(Vuelo2, _, ListaDestinos2),
    ciudades(ListaDestinos, Ciudades),
    ciudades(ListaDestinos2, Ciudades2),
    hayEnComun(Ciudades, Ciudades2).

hayEnComun(Ciudades, Ciudades2):-
    member(Ciudad,Ciudades),
    member(Ciudad,Ciudades2).

ciudades([],[]).

ciudades([escala(C,_)|RestoDestinos],[C|RestoCiudades]):-
    ciudades(RestoDestinos, RestoCiudades).

ciudades([tramo(_)|RestoDestinos],RestoCiudades):-
    ciudades(RestoDestinos, RestoCiudades).

/*5) 
bandaDeTres/3: Relaciona 3 vuelos si están conectados, el primero con el segundo, 
y el segundo con el tercero.
*/

bandaDeTres(Vuelo, Vuelo2, Vuelo3):-
    conectados(Vuelo, Vuelo2),
    conectados(Vuelo2, Vuelo3).

/*6) 
distanciaEnEscalas/3: Relaciona dos ciudades que son escalas del mismo vuelo y 
la cantidad de escalas entre las mismas; si no hay escalas intermedias la distancia es 1.
P.ej. París y Berlín están a distancia 1 (por el vuelo BLE849), Berlín y Seúl 
están a distancia 3 (por el mismo vuelo). No importa de qué vuelo, lo que tiene 
que pasar es que haya algún vuelo que tenga como escalas a ambas ciudades. 
 
Consejo: usar nth1.
*/

distanciaEnEscalas(Ciudad, Ciudad2, Distancia):-
    vuelo(_,_,Lista),
    vuelosCoincidentes(escala(Ciudad,_), escala(Ciudad2,_), Lista), 
    distancia(escala(Ciudad,_), escala(Ciudad2,_) ,Lista, Distancia).


vuelosCoincidentes(Ciudad,Ciudad2,[],[]).

vuelosCoincidentes(Ciudad, Ciudad2, Lista):-
    member(Ciudad, Lista),
    member(Ciudad2, Lista).

distancia(Ciudad, Ciudad2,[],[]).

distancia(Ciudad, Ciudad2, Lista, Distancia):-
    nth1(Pos, Lista, Ciudad),
    nth1(Pos2, Lista, Ciudad2),
    Distancia is abs(Pos2 - Pos)/2.

/*7) 
vueloLento/1: Un vuelo es lento si no es largo, y además cada escala es aburrida.
*/

vueloLento(Vuelo):-
    not(vueloLargo(Vuelo)),
    escalaAburrida(Vuelo,EscalasAburridas),
    vuelo(Vuelo ,_ ,ListaDestinos),
    soloEscalas(ListaDestinos,Escalas), 
    length(EscalasAburridas, Cantidad),
    length(Escalas, Cantidad2),
    %Num is Cantidad - (Cantidad2 - 2),
    %Num == 0.
    Cantidad =:= (Cantidad2 - 2).
    %Cantidad == (Cantidad2 - 2).

soloEscalas([],[]).

soloEscalas([escala(L,T)|RestoDestinos], [escala(L,T)|Escalas]):-
    soloEscalas(RestoDestinos, Escalas).

soloEscalas([tramo(_)|RestoDestinos], Escalas):-
    soloEscalas(RestoDestinos, Escalas).