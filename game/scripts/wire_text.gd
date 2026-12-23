extends RefCounted
const Lang=preload("res://scripts/locale_book.gd")
const BOOK:={
"ferry":"Ferry|Prom|Fähre|Ferri|Ferry|Veerboot|Traghetto|Balsa",
"tower":"Beacon|Latarnia|Leuchtfeuer|Faro|Phare|Baken|Faro|Farol",
"inbox":"Inbox|Skrzynka|Postfach|Bandeja|Boîte|Postvak|Posta|Caixa",
"calls":"Contacts|Kontakty|Kontakte|Contactos|Contacts|Contacten|Contatti|Contatos",
"cases":"Case log|Dziennik spraw|Fallakte|Casos|Affaires|Zaken|Casi|Casos",
"last":"Last Run|Ostatni kurs|Letzte Fahrt|Último viaje|Dernier trajet|Laatste rit|Ultima corsa|Última viagem",
"base":"Hideout|Kryjówka|Versteck|Refugio|Refuge|Schuilplaats|Rifugio|Abrigo",
"park":"Call car|Przywołaj auto|Auto rufen|Pedir coche|Appeler la voiture|Auto roepen|Chiama auto|Chamar carro",
"jobs":"Deliveries|Dostawy|Lieferungen|Entregas|Livraisons|Leveringen|Consegne|Entregas",
"recent":"Recent|Ostatnie|Zuletzt|Recientes|Récents|Recent|Recenti|Recentes",
"m0":"The pier has a second deck|Pomost ma drugi poziom|Zweites Deck am Kai|Otro nivel en el muelle|Deux ponts au quai|Tweede dek bij de kade|Due piani sul molo|Outro piso no cais",
"m1":"Walk across at high tide|Przypływ? Idź kładką|Bei Flut zu Fuß|Con marea alta a pie|À pied à marée haute|Bij vloed te voet|Alta marea? A piedi|Maré alta? Vá a pé",
"m2":"Listen under the red roof|Słuchaj pod czerwonym dachem|Horch unterm roten Dach|Escucha bajo el techo rojo|Écoute sous le toit rouge|Luister onder het rode dak|Ascolta sotto il tetto rosso|Ouça sob o teto vermelho",
"m3":"The siren has a witness|Syrena ma świadka|Die Sirene hat einen Zeugen|La sirena tiene testigo|La sirène a un témoin|De sirene heeft een getuige|La sirena ha un testimone|A sirene tem testemunha",
"m4":"Rain hides footsteps|Deszcz tłumi kroki|Regen dämpft Schritte|La lluvia tapa los pasos|La pluie cache les pas|Regen dempt stappen|Pioggia copre i passi|Chuva abafa passos",
"m5":"A disguise needs cover|Przebierz się w ukryciu|In Deckung umziehen|Cámbiate a cubierto|Change en cachette|Verkleed je uit zicht|Cambiati al riparo|Mude fora de vista",
"m6":"Trophies above the garage|Trofea nad garażem|Pokale über der Garage|Trofeos sobre el garaje|Trophées sur le garage|Trofeeën boven de garage|Trofei sul garage|Troféus sobre a garagem",
"m7":"Find the lost operator|Znajdź operatora|Finde den Funker|Busca al operador|Trouve l’opérateur|Zoek de operator|Trova l’operatore|Ache o operador",
"again":"Save failed • retry|Błąd zapisu • ponów|Speicherfehler • erneut|Error • reintentar|Échec • réessayer|Fout • opnieuw|Errore • riprova|Erro • repetir",
"clue":"Clue board|Tablica tropów|Hinweise|Pistas|Indices|Hints|Indizi|Pistas",
"witness":"Witness|Świadek|Zeuge|Testigo|Témoin|Getuige|Testimone|Testemunha",
"patrol":"Patrol|Patrol|Streife|Patrulla|Patrouille|Patrouille|Pattuglia|Patrulha",
}
static func t(id:String)->String:
	return BOOK[id].split("|")[Lang.index]
