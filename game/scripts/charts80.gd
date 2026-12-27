extends RefCounted
# Compact routes. X/Z distances are metres. No campaign or harbour unlocks here.
const DISTRICTS=["Saltspire|Solna Iglica","Glow orchard|Świetlisty sad","Bone reef|Kościana rafa","Saffron|Szafran","The forge|Kuźnia","Moonwell|Studnia","Sky port|Port nieba","Mothmill|Ćmi młyn","Blue tomb|Błękitny grobowiec","Amber forest|Bursztynowy las","Rose bay|Zatoka róż","Black lighthouse|Czarna latarnia"]
const TINT=["60f6d2","fa7978","6edfff","ffc673","ff8850","c49bff","68defa","ff92bd","87a8ff","ffb340","ff687f","91f1da"]
const ITEMS=["Anchor|Kotwica","Shell|Muszla","Opal|Opal","Flask|Flaszka","Battery|Ogniwo","Lamp|Lampa","Bell|Dzwonek","Prism|Pryzmat","Seed|Nasiono","Gear|Tryb"]
const FAMILY=["Storm|Burza","Salt|Sól","Ice|Lód","Mist|Mgła","Night|Noc","Rust|Rdza","Moon|Księżyc","Moss|Mech","Glass|Szkło","Sun|Słońce"]
const MON=["Widow|Wdowa","Wick|Knot","Jester|Błazen","Gale|Wicher","Rook|Wieża","Piper|Flecista","Hive|Rój","Flood|Potop","Omen|Omen","Dusk|Zmierzch"]
const ROOMS=["Observatory|Obserwatorium","Orchard|Sad","Shipwreck|Wrak","Carnival|Karnawał","Furnace|Piec","Planetarium|Planetarium","Airfield|Lotnisko","Bell tower|Dzwonnica","Crypt|Krypta","Greenhouse|Szklarnia","Cinema|Kino","Sanctuary|Sanktuarium"]
const PARTY=["Tag|Berek","Infection|Infekcja","Last light|Ostatnie światło","Twins|Bliźnięta"]
const ROUTES=["Wake the buoys|Obudź boje","Smugglers|Przemytnicy","Drifting spar|Dryfujący maszt","Harbour run|Bieg do portu","Storm signals|Znaki burzy","Diving bell|Dzwon nurkowy",
"Frost harvest|Lodowe zbiory","Two roots|Dwa korzenie","Moon bees|Księżycowe pszczoły","Tangled|Splątani","Wildfire|Pożar","Sap hunt|Żywica",
"Whisper code|Kod szeptów","Twin statues|Dwa posągi","Quiet steps|Ciche kroki","Lost letter|Zgubiony list","The librarian|Bibliotekarz","Glass gallery|Galeria szkła",
"Bell choir|Chór dzwonów","Floodgates|Śluzy","Lens array|Soczewki","The pendulum|Wahadło","Midnight|Północ","Clock thief|Złodziej czasu",
"Sky courier|Podniebny kurier","Lightning rods|Piorunochrony","Eye of the wind|Oko wiatru","Constellation|Konstelacja","Solar sails|Słoneczne żagle","The lost pilot|Zagubiony pilot",
"Sleepwalker|Lunatyk","Salt mirrors|Solne lustra","Last ember|Ostatnia iskra","Return ticket|Bilet powrotny","Silent crossing|Cicha przeprawa","Aurora|Zorza"]
const GAMES=["Beacon rush|Gonitwa","Relay|Sztafeta","Tug of light|Przeciąganie","Twins|Bliźniacy","Lantern keeper|Latarnik","Moving target|Ruchomy cel","Heist|Kradzież","Still water|Cisza","Chain|Łańcuch","Batteries|Baterie","Time bank|Bank czasu","Clock strike|Godzina zero","Freeze|Mróz","Hot heels|Gorące pięty","Shadow hunter|Łowca cieni","Defend|Obrona","Three keys|Trzy klucze","Drummers|Perkusja","Vortex|Wir","Ambush|Zasadzka","Last train|Ostatni pociąg","Market race|Targ","Double time|Podwójne tempo","Sabotage|Sabotaż","Final sprint|Finał"]
const STORY=["A missing diver|Zaginiony nurek","Salt prints|Ślady soli","The last tram|Ostatni tramwaj","A blue coat|Błękitny płaszcz","The informant|Informator","Broken lock|Zepsuty zamek","No return|Bez powrotu","Red lantern|Czerwona latarnia","Two witnesses|Dwaj świadkowie","The exchange|Wymiana","Buried film|Zakopany film","Low tide|Odpływ","Tail lights|Tylne światła","Quiet channel|Cichy kanał","The forger|Fałszerz","False alarm|Fałszywy alarm","Under glass|Pod szkłem","Live signal|Na żywo","His voice|Jego głos","First light|Świt"]
const NOTES=["Our diver vanished near the last tram.|Nurek zniknął przy ostatnim tramwaju.","His prints lead away from the water.|Ślady prowadzą w głąb lądu.","The driver kept a blue coat.|Kierowca zachował błękitny płaszcz.","A ticket is sewn into the collar.|W kołnierz wszyto bilet.","A passenger saw two identical divers.|Pasażer widział dwóch takich samych nurków.","Someone broke out of the vault.|Ktoś wyłamał zamek od środka.","The return ferry sailed empty.|Prom wrócił pusty.","Red lights signal the next exchange.|Czerwone światła zapowiadają wymianę.","Both witnesses describe your face.|Obaj świadkowie opisują twoją twarz.","The cargo is a reel of film.|Ładunkiem jest rolka filmu.","The reel shows tomorrow's tide.|Film pokazuje jutrzejszy przypływ.","At low tide there are two cities.|Odpływ odsłania drugie miasto.","Follow the car without a shadow.|Śledź auto bez cienia.","A radio message repeats your name.|Radio powtarza twoje imię.","The diver was forging memories.|Nurek fałszował wspomnienia.","The siren is a recording.|Syrena to nagranie.","You find a helmet lined with mirrors.|W hełmie znajdujesz lustra.","A live signal comes from the pier.|Z molo płynie sygnał na żywo.","He asks you to cut the relay.|Prosi o odcięcie przekaźnika.","The second city fades. The diver surfaces.|Drugie miasto znika. Nurek wypływa."]
const JOB=["Parcel|Paczka","Evidence|Dowód","Intercept|Przechwycenie","Race|Wyścig","Rescue|Ratunek","Scanner|Skaner","Escort|Eskorta","Getaway|Ucieczka"]
const EVENTS=["Aurora|Zorza","Tailwind|Wiatr","Fog bank|Mgła","Black tide|Czarna fala","Emberfall|Iskry","Salvage|Wrak","Lighthouse relay|Sztafeta latarni","Drifting sparks|Dryfujące iskry","Flood surge|Przypływ","Night market|Nocny targ","Silent harbour|Cichy port","Twin signal|Podwójny sygnał"]
static func centre(k:int)->Vector3:
	return Vector3(k%4*124-186,0,k/4*166-166)
static func region(p:Vector3)->int:
	return clampi(floori((p.x+248)/124),0,3)+4*clampi(floori((p.z+249)/166),0,2)
static func site(k:int)->Vector3:
	var t=k%12
	var r=k/12
	var angle=float(r)*TAU/(7 if t<8 else 6)+t*.65
	return centre(t)+Vector3(sin(angle)*39,0,cos(angle)*54)
static func clear_land(p:Vector3)->bool:
	if absf(p.x)>250 or absf(p.z)>250: return false
	var d=(p-centre(region(p))).abs()
	return (d.x<=57 and d.z<=76) or d.x<4 or d.z<4
static func route(id:int,stage:int)->Vector3:
	var c=centre(id%12)
	var a=TAU*(stage*2+id%7)/7.+id*.23
	return c+Vector3(sin(a)*(14+id%4*6),0,cos(a)*(20+id%5*7))
static func port(id:int,step:int)->Vector3:
	var x=posmod(id*17+step*13,55)-27
	var z=posmod(id*19+step*11,34)-33
	if abs(x)<4 and z in range(-6,0): x+=7
	return Vector3(x*12,0,z*12)
static func target(kind:int,id:int,step:int)->Vector3:
	match kind:
		1: return route(id,step)
		2: return site(id+12*(step%2))
		3: return site(posmod(id*7+step*13,80))
		4: return site(id+12*step)
		5,6,7: return port(id+(kind-5)*43,step)
	return Vector3.ZERO
# 18 individual motor and body variants using the original coachwork.
const EDITIONS=["Krait","Otter","Horizon","Reef","Vega","Orca","Gull","Flux","Volt","Cinder","Falcon","Warden","Eclipse","Nautilus","Quartz","Lumen","Strata","Polaris"]
static func fleet()->Array:
	var out=[]
	for i in 18: out.append([EDITIONS[i],EDITIONS[i],280+70*i,9.3+float(i*7%18)*.31,4.6+float(i*3%13)*.24,1.31+float(i%7)*.084])
	return out
