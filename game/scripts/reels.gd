extends RefCounted
const Atlas=preload("res://scripts/atlas.gd")
# Short radio captions. 0 and 36–39 are discoveries outside the route pickups.
const LINES:=[
["Na taśmie są trzy dłonie. Należysz tylko do dwóch.","There are three hands on the tape. Only two are yours."],
["Ptaki na przewodach patrzą w dół. Pod chmurami też jest niebo.","The birds on the wires look down. Another sky lies below."],
["Zamknąłem drzwi od środka. Kto schował klamkę w kieszeni?","I locked the door from inside. Who pocketed the handle?"],
["Jutrzejsza prognoza pogody wymienia cię z imienia.","Tomorrow’s forecast mentions you by name."],
["Radio jest wyłączone. Mimo to ktoś ścisza twój oddech.","The radio is off. Somebody turns your breathing down."],
["W korzeniach wiszą klucze do wszystkich domów, gdzie śpisz.","Keys to every home you sleep in hang from the roots."],
["Zęby w owocu są mleczne. Wróżka już tu była.","The fruit has baby teeth. The fairy has already been here."],
["Nić pękła wczoraj. Dziś pająk ceruje nią niebo.","The thread broke yesterday. Today it mends the sky."],
["W szklarni kiełkują cienie. Podlej swój przed wyjściem.","Shadows sprout in the greenhouse. Water yours before leaving."],
["Ostatni kosz jest pusty. Waga pokazuje twoją masę.","The last basket is empty. The scale shows your weight."],
["Za bramką słychać kroki. Każdy ma bilet w jedną stronę.","Footsteps beyond the gate. Every ticket is one way."],
["Konie uciekły o świcie. Wróciły tylko ich odbicia.","The horses fled at dawn. Only their reflections returned."],
["Wygrałem złotą kaczkę. Od tej pory śnię pod wodą.","I won a golden duck. Now I dream underwater."],
["Kiedy gasną lampy, mój cień wraca na scenę po bis.","When the lights go out my shadow takes an encore."],
["Parada mija nas po raz trzeci. Tym razem idziemy w niej.","The parade passes a third time. We are marching in it."],
["Błyskawice piszą od prawej. Ostatnie słowo brzmi WRÓĆ.","Lightning writes backwards. The last word is RETURN."],
["Cisza jest wypożyczona do północy. Nie zgub paragonu.","Silence is on loan until midnight. Keep your receipt."],
["Ktoś oddał twoje kroki. Zostały dwie pary na półce.","Your steps were returned. Two pairs remain on the shelf."],
["Każda kropla pamięta kałużę, z której spadła w górę.","Every drop remembers the puddle it fell up from."],
["Szkło było całe, gdy burza wyszła na korytarz.","The glass was intact when the storm walked out."],
["W scenariuszu jest adnotacja. Publiczność zna zakończenie.","A note in the script. The audience knows the ending."],
["Pod sceną ktoś klaszcze w tym samym rytmie co twoje serce.","Applause beneath the stage keeps time with your heart."],
["Puste fotele wstają. Na ostatnim leży ciepły płaszcz.","Empty seats rise. A warm coat lies on the last one."],
["Dubler dostał wolne. Kto więc wrócił do domu?","The double got the day off. So who went home?"],
["Kurtyna opada od dołu i odsłania drugą widownię.","The curtain falls upwards, revealing another audience."],
["Pod peronem jest morze. Zegar mierzy jego puls.","There is a sea beneath the platform. The clock takes its pulse."],
["Sześć oddechów w kabinie. Ciebie słychać dopiero w siódmym.","Six breaths in the booth. Yours is the seventh."],
["Rozsypane minuty wracają do kieszeni pasażerów.","The scattered minutes find their way into passengers’ pockets."],
["Powtarzaj za mną. Powtarzaj za mną. Teraz ty zacznij.","Repeat after me. Repeat after me. Now you start."],
["Zgubiona sekunda ma twój głos. Przez cały czas mówiła TU.","The lost second has your voice. It kept saying HERE."],
["Pokój ma minus jedno okno. Przez nie wpadła noc.","The room has minus one window. Night slipped through it."],
["Pod korą drzemie małe miasto. Nie stukaj.","A tiny city sleeps beneath the bark. Do not knock."],
["Numer trzynaście nie przewozi ludzi. Przewozi powroty.","Car thirteen carries no people. It carries returns."],
["Biała strona to śnieg. Czyjeś buty kończą zdanie.","The blank page is snow. Footprints finish the sentence."],
["Na wieszaku wisi mój wczorajszy uśmiech.","Yesterday’s smile hangs on the coat rack."],
["Jutro o tej porze znowu otworzysz tę kasetę.","Tomorrow at this hour you will open this tape again."],
["Ktoś patrzył z peronu. Teraz stoi po twojej stronie zegara.","A watcher on the platform is now on your side of the clock."],
["Trzecia porcja znika. Stworek nakarmił coś pod podłogą.","The third meal vanishes. Your pet fed something below."],
["Gdy odwrócisz melodię, z głośnika wypadnie kluczyk.","Play the tune backwards. A key falls out of the speaker."],
["Kino na Dnie wyświetla drogę, którą wrócisz do domu.","The drowned cinema shows the way you will go home."]]
const SPECIAL:=[
	["Duet bez pomyłki","Flawless duet","Odpowiedz na pierwsze echo","Answer the first echo"],
	["Obserwator","Watcher","Spójrz w prawo na stacji, gdy wybije czas","Look right on the platform when the hour strikes"],
	["Pod podłogą","Below the floor","Napełnij miseczkę trzy razy","Fill the bowl three times"],
	["Druga strona","B-side","Zagraj solo melodię od końca","Play the solo melody backwards"],
	["Zatopione kino","Drowned cinema","Przy odpływie stań pod latarnią na dwie sekundy","At low tide stop under the lighthouse for two seconds"]]

static func key(i:int)->String:
	return ("trace" if i>=1 and i<=35 else "afterhours")+str(i)

static func title(i:int,en:int)->String:
	if i==0 or i>35: return SPECIAL[0 if i==0 else i-35][en]
	return Atlas.PATHS[i][en]

static func clue(i:int,en:int)->String:
	if i==0 or i>35: return SPECIAL[0 if i==0 else i-35][2+en]
	return ["Na skraju ostatniego mostu szukaj dwóch złotych szpul.","Look for twin gold spools on the edge of the final bridge."][en]

static func count(journal)->int:
	var total:=0
	for i in LINES.size(): total+=int(journal.has(key(i)))
	return total
