extends RefCounted

# English and Polish are kept with the interaction. The following columns use
# locale_book's remaining languages in order DE, ES, FR, NL, IT, PT.
const TEXT={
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
