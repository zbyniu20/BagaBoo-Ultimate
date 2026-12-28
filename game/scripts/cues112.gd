extends RefCounted

# English and Polish are kept with the interaction. The following columns use
# locale_book's remaining languages in order DE, ES, FR, NL, IT, PT.
const TEXT={
	"Resume":["Fortsetzen", "Reanudar", "Reprendre", "Hervatten", "Riprendi", "Retomar"],
	"Last clue":["Letzter Hinweis", "Última pista", "Dernier indice", "Laatste hint", "Ultimo indizio", "Última pista"],
	"Show gesture":["Geste zeigen", "Mostrar gesto", "Voir le geste", "Gebaar tonen", "Mostra gesto", "Mostrar gesto"],
	"Grip and release":["Greifen und loslassen", "Agarra y suelta", "Saisis et relâche", "Pak vast en laat los", "Prendi e rilascia", "Agarra e solta"],
	"Dead Air":["Funkstille", "Silencio en el aire", "Silence radio", "Radiostilte", "Silenzio radio", "Silêncio no ar"],
	"Hanging Orchard":["Hängender Garten", "Huerto colgante", "Verger suspendu", "Hangende boomgaard", "Frutteto sospeso", "Pomar suspenso"],
	"Silent Fair":["Stiller Jahrmarkt", "Feria silenciosa", "Foire silencieuse", "Stille kermis", "Fiera silenziosa", "Feira silenciosa"],
	"Storm Archive":["Sturmarchiv", "Archivo de tormentas", "Archives des tempêtes", "Stormarchief", "Archivio delle tempeste", "Arquivo das tempestades"],
	"The Second Face":["Das zweite Gesicht", "El segundo rostro", "Le second visage", "Het tweede gezicht", "Il secondo volto", "O segundo rosto"],
	"Heart of a Minute":["Herz der Minute", "Corazón del minuto", "Cœur de la minute", "Hart van de minuut", "Cuore del minuto", "Coração do minuto"],
	"Pier":["Kai", "Muelle", "Jetée", "Pier", "Pontile", "Cais"],
	"Tunnel":["Tunnel", "Túnel", "Tunnel", "Tunnel", "Galleria", "Túnel"],
	"Docks":["Docks", "Dársenas", "Docks", "Dokken", "Banchine", "Docas"],
	"Workshop":["Werkstatt", "Taller", "Atelier", "Werkplaats", "Officina", "Oficina"],
	"Signals":["Ampeln", "Semáforos", "Feux", "Verkeerslichten", "Semafori", "Semáforos"],
	"Passengers":["Fahrgäste", "Pasajeros", "Passagers", "Passagiers", "Passeggeri", "Passageiros"],
	"Ferry cargo":["Fährladung", "Carga del ferry", "Fret du ferry", "Veerlading", "Carico traghetto", "Carga da balsa"],
	"Light":["Licht", "Luz", "Lumière", "Licht", "Luce", "Luz"],
	"Alarm":["Alarm", "Alarma", "Alarme", "Alarm", "Allarme", "Alarme"],
	"Fans":["Lüfter", "Ventiladores", "Ventilateurs", "Ventilatoren", "Ventole", "Ventiladores"],
	"Lift":["Aufzug", "Ascensor", "Ascenseur", "Lift", "Ascensore", "Elevador"],
	"Car ferry":["Autofähre", "Transbordador", "Bac auto", "Autoveer", "Traghetto auto", "Balsa de carros"],
	"Parts":["Teile", "Piezas", "Pièces", "Onderdelen", "Ricambi", "Peças"],
	"Emergency lane":["Rettungsgasse", "Carril de emergencia", "Voie de secours", "Hulpstrook", "Corsia soccorsi", "Faixa de emergência"],
	"Convoy":["Konvoi", "Convoy", "Convoi", "Konvooi", "Convoglio", "Comboio"],
	"Witness":["Zeuge", "Testigo", "Témoin", "Getuige", "Testimone", "Testemunha"],
	"Power":["Strom", "Energía", "Énergie", "Stroom", "Energia", "Energia"],
	"Signal 59":["Signal 59", "Señal 59", "Signal 59", "Signaal 59", "Segnale 59", "Sinal 59"],
	"Exit car":["Aussteigen", "Salir del coche", "Sortir du véhicule", "Uitstappen", "Scendi", "Sair do carro"],
	"L power / R evacuation":["L Strom / R Rettung", "L luz / R evacuar", "L courant / R évacuation", "L stroom / R evacuatie", "L rete / R evacua", "L energia / R evacuar"],
	"L workshop / R signals":["L Werkstatt / R Ampeln", "L taller / R semáforos", "L atelier / R feux", "L werkplaats / R lichten", "L officina / R semafori", "L oficina / R sinais"],
	"L passengers / R cargo":["L Fahrgäste / R Fracht", "L viajeros / R carga", "L passagers / R fret", "L reizigers / R vracht", "L passeggeri / R merci", "L passageiros / R carga"],
	"L mains / R bypass":["L Netz / R Umleitung", "L red / R desvío", "L réseau / R dérivation", "L net / R omleiding", "L rete / R bypass", "L rede / R desvio"],
	"L lights / R alarm":["L Licht / R Alarm", "L luz / R alarma", "L feux / R alarme", "L licht / R alarm", "L luce / R allarme", "L luz / R alarme"],
	"L fans / R lift":["L Lüfter / R Aufzug", "L aire / R ascensor", "L air / R ascenseur", "L lucht / R lift", "L ventole / R ascensore", "L ar / R elevador"],
	"L quay / R road":["L Kai / R Straße", "L muelle / R vía", "L quai / R route", "L kade / R weg", "L molo / R strada", "L cais / R rua"],
	"L ferry / R parts":["L Fähre / R Teile", "L ferry / R piezas", "L bac / R pièces", "L veer / R onderdelen", "L traghetto / R ricambi", "L balsa / R peças"],
	"L service / R convoy":["L Dienst / R Konvoi", "L servicio / R convoy", "L secours / R convoi", "L dienst / R konvooi", "L soccorso / R convoglio", "L serviço / R comboio"],
	"Repair • hold L":["Reparatur • L halten", "Repara • mantén L", "Répare • maintiens L", "Repareer • houd L vast", "Ripara • tieni L", "Repara • segura L"],
	"Alarm • stop, tap A":["Alarm • Stopp, A", "Alarma • para, A", "Alarme • stop, A", "Alarm • stop, A", "Allarme • fermati, A", "Alarme • para, A"],
	"Escort • walk with R":["Geleit • mit R gehen", "Escolta • anda con R", "Escorte • marche avec R", "Escort • loop met R", "Scorta • cammina con R", "Escolta • anda com R"],
	"Cargo • hold both":["Fracht • beide halten", "Carga • mantén ambos", "Fret • maintiens les deux", "Vracht • houd beide vast", "Carico • tieni entrambi", "Carga • segura ambos"],
	"Last Train":["Letzter Zug","Último tren","Dernier train","Laatste trein","Ultimo treno","Último trem"],
	"Relay • E1":["Staffel • E1","Relevo • E1","Relais • E1","Estafette • E1","Staffetta • E1","Revezamento • E1"],
	"A • Ticket":["A • Fahrkarte","A • Billete","A • Billet","A • Kaartje","A • Biglietto","A • Bilhete"],
	"L tunnel / R bridge":["L Tunnel / R Brücke","L túnel / R puente","L tunnel / R pont","L tunnel / R brug","L tunnel / R ponte","L túnel / R ponte"],
	"L • Lamp":["L • Lampe","L • Lámpara","L • Lampe","L • Lamp","L • Lampada","L • Lâmpada"],
	"R • Lamp":["R • Lampe","R • Lámpara","R • Lampe","R • Lamp","R • Lampada","R • Lâmpada"],
	"A • Rescue Mira or pass":["A • Mira retten oder weiter","A • Salva a Mira o sigue","A • Sauver Mira ou passer","A • Red Mira of loop door","A • Salva Mira o passa","A • Salve Mira ou siga"],
	"A • Board":["A • Einsteigen","A • Subir","A • Monter","A • Instappen","A • Sali","A • Embarcar"],
	"Cross the points":["Über die Weiche","Cruza el desvío","Passe l’aiguillage","Steek de wissel over","Supera lo scambio","Cruze o desvio"],
	"Empty carriage":["Leerer Wagen","Vagón vacío","Wagon vide","Lege wagon","Vagone vuoto","Vagão vazio"],
	"Mira is home":["Mira ist zurück","Mira ha vuelto","Mira est rentrée","Mira is thuis","Mira è a casa","Mira voltou"],
	"A seat for two":["Platz für zwei","Sitio para dos","Place pour deux","Plek voor twee","Posto per due","Lugar para dois"],
	"Wait for host":["Auf Host warten","Espera al anfitrión","Attends l’hôte","Wacht op de host","Attendi l’host","Aguarde o anfitrião"],
	"Next train":["Nächster Zug","Próximo tren","Train suivant","Volgende trein","Prossimo treno","Próximo trem"],
	"L • shield / R • decoy":["L • Schild / R • Köder","L • escudo / R • señuelo","L • bouclier / R • leurre","L • schild / R • lokaas","L • scudo / R • esca","L • escudo / R • isca"],
	"Tune antenna • tap L/R":["Antenne • L/R antippen","Antena • pulsa L/R","Antenne • touche L/R","Antenne • tik L/R","Antenna • premi L/R","Antena • toque L/R"],
	"Graft • hold then release":["Zweig • halten, lösen","Injerto • sujeta y suelta","Greffe • serre et lâche","Ent • houd vast en laat los","Innesto • tieni e lascia","Enxerto • segure e solte"],
	"Ballast • hold L/R, then stop":["Ballast • L/R halten, lösen","Lastre • mantén L/R y suelta","Lest • serre L/R puis lâche","Ballast • houd L/R en laat los","Peso • tieni L/R e lascia","Peso • segure L/R e solte"],
	"Storm • connect in order":["Sturm • der Reihe nach","Tormenta • une en orden","Orage • relie dans l’ordre","Storm • verbind op volgorde","Tempesta • unisci in ordine","Raio • ligue em ordem"],
	"Shadow • move sideways":["Schatten • seitwärts","Sombra • de lado","Ombre • pas de côté","Schaduw • opzij","Ombra • di lato","Sombra • de lado"],
	"Clock • stop each on ●":["Uhr • bei ● stoppen","Reloj • para en ●","Horloge • stop sur ●","Klok • stop bij ●","Orologio • ferma su ●","Relógio • pare em ●"],
	"Conductor • release":["Schaffner • loslassen","Revisor • suelta","Contrôleur • lâche","Conducteur • laat los","Capotreno • lascia","Cobrador • solte"],
	"Gardener • stay still":["Gärtner • stillhalten","Jardinero • no te muevas","Jardinier • reste immobile","Tuinman • sta stil","Giardiniere • resta fermo","Jardineiro • fique parado"],
	"Double • opposite grip":["Doppelgänger • andere Hand","Doble • otra mano","Double • autre main","Dubbelganger • andere hand","Sosia • altra mano","Duplo • outra mão"],
	"Tow • grip, keep straight":["Schleppen • gerade halten","Remolca • sigue recto","Remorque • tout droit","Sleep • houd koers","Rimorchia • vai dritto","Reboque • siga reto"],
	"Echo • reverse the arrow":["Echo • Pfeil umkehren","Eco • invierte la flecha","Écho • inverse la flèche","Echo • keer de pijl om","Eco • inverti la freccia","Eco • inverta a seta"],
	"Bridge • lay 3 boards":["Brücke • 3 Bretter legen","Puente • pon 3 tablas","Pont • pose 3 planches","Brug • leg 3 planken","Ponte • posa 3 assi","Ponte • ponha 3 tábuas"]
}

static func keys(line:String)->String:
	var words=line.split(" ")
	for i in words.size():
		match words[i]:
			"L": words[i]="Q"
			"R": words[i]="E"
			"L/R": words[i]="Q/E"
			"A": words[i]="SPACE"
	return " ".join(words)
