extends RefCounted

const WORLD := [
	["Pasmo Umarłych","Dead Air"],["Sad Dzwonków","Hanging Orchard"],
	["Miasteczko Ciszy","Silent Fair"],["Archiwum Burz","Storm Archive"],
	["Teatr Drugiej Twarzy","The Second Face"],["Serce Minuty","Heart of a Minute"]]
# Each movement lays a four metre span. N is the player's initial forward.
# Modes: trace, return, hush, ferry, pulse, mirror, silence.
const PATHS := [
	["Dzwonnica","Bell Tower","NN",0],
	["Druty nad przepaścią","Wires over the void","NENWN",0],
	["Kabina bez drzwi","Sealed cabin","NWNEES",1],
	["Audycja z jutra","Tomorrow on air","NNWSEEN",2],
	["Ktoś nadaje","Transmission","NEENWWNN",4],
	["Korzenie nad głową","Roots overhead","NWNNEN",0],
	["Owoc z zębami","Toothed fruit","NNENES",3],
	["Prządka","Weaver","NWWNEENW",1],
	["Szklarnia po zmroku","Glasshouse","NENESENNW",2],
	["Ostatnie zbiory","Last harvest","NNWWNNESEN",4],
	["Wejście dla obsługi","Staff entrance","NNENNWN",1],
	["Karuzela bez koni","Empty carousel","NEENNWWS",5],
	["Stoisko z nagrodami","Prize booth","NWWSWNNE",3],
	["Próba cienia","Shadow rehearsal","NNENWNNE",4],
	["Ostatnia parada","Final parade","NWWNNENESS",2],
	["Pismo błyskawic","Lightning script","NENNWNN",4],
	["Czytelnia ciszy","Quiet room","NNWWSWNN",2],
	["Katalog kroków","Step index","NWNEENWN",5],
	["Deszcz do góry","Upward rain","NEENNWWNE",3],
	["Burza pod szkłem","Storm under glass","NNNWNNESEN",1],
	["Próba generalna","Dress rehearsal","NWWNEEN",5],
	["Pod deskami","Under the stage","NNESENEN",2],
	["Fałszywa widownia","False audience","NENWWNWN",4],
	["Dubler ucieka","Runaway double","NNENNESEN",3],
	["Bez aktorów","No actors","NWNNENNEES",5],
	["Pod stacją","Beneath the station","NNNWNEEN",0],
	["Sześć oddechów","Six breaths","NENENWWNN",3],
	["Minuta w rozsypce","Broken minute","NWWNENENW",2],
	["Ten, który powtarza","The repeater","NNENWWNWNN",5],
	["Zaginiona sekunda","The lost second","NENNWNNENN",6],
	["Pokój ujemny","Negative room","NWNWNEES",1],
	["Pod korą","Under the bark","NENNEESWN",2],
	["Trzynasty wagonik","Car thirteen","NWWNNNEESS",4],
	["Biała strona","Blank page","NNNEENWWN",3],
	["Garderoba zero","Dressing room zero","NNWNENWNE",5],
	["Jutro o tej samej porze","Same time tomorrow","NENNWWNNEE",6],
	["Scary GTA • Martwa Fala","Scary GTA • Dead Tide","",7]]
const GOAL := [
	["Dotknij bursztynowych rdzeni","Touch amber cores"],
	["Zbierz rdzenie i wróć na start","Collect cores and return to start"],
	["Czerwone oczy? Zatrzymaj się","Red eyes? Stop moving"],
	["Nieś ładunek. Omijaj strażnika","Carry cargo. Avoid the sentinel"],
	["Dotknij rdzenia, kiedy świeci","Tap the core while lit"],
	["Dotykaj na zmianę. Zacznij lewą","Alternate hands. Left first"],
	["Na końcu stój w ciszy 3 sekundy","At the end, stand still for 3 seconds"]]
const MOVES := {"N":Vector3.FORWARD,"W":Vector3.LEFT,"S":Vector3.BACK,"E":Vector3.RIGHT}

static func world(id: int) -> int:
	return id/5 if id<30 else (id-30)%6

# Authored approach per campaign. Preserve the number of spans and gate
# indices so an existing save can be reconstructed without moving any rewards.
const START32:=[
	"NNENWN","NWNNEN","NENNWN","NWNENN","NNWNEEN","NENWWNN",
	"NNENWN","NNNWNW","NWNWNW","NEENNE","NENENWN","NNNEENW",
	"NWWNNN","NWNNNN","NWNNWW","NNNNEE","NNENNNN","NNWNNNN",
	"NWWNNE","NNEENE","NWWNNW","NEENNN","NNWWNEN","NWNWWNE",
	"NWNNNE","NWWNEN","NEENNW","NNNENN","NNENEEN","NWNNWNW",
	"NWNNEE","NEENEN","NWWNWN","NWNENE","NENNENE","NWNEENE"]
static func campaign(id:int)->String:
	return START32[id]+PATHS[id][2]

static func campaign31(id:int)->String:
	var prefix:String=["NNENWN","NWNNEN","NENNWN","NWNENN","NNWNEEN","NENWWNN"][id%6]
	return prefix+PATHS[id][2]

static func route(path: String) -> Array[Vector3]:
	var pts: Array[Vector3] = [Vector3.ZERO]
	for c in path:
		pts.append(pts.back()+MOVES[c]*4.0)
	return pts

static func postcard(number: int) -> String:
	var raw := "1%04d" % posmod(number,10000)
	return raw + "%02d" % (int(raw)*7%97)

static func from_card(code: String) -> String:
	if code.begins_with("2"): return decode_edit(code)
	if code.length()!=7 or not code.is_valid_int() or postcard(int(code.substr(1,4)))!=code: return ""
	var path := "N"
	for c in code.substr(1,4):
		path += ["WN","EN","NN","EEN","WWN"][int(c)%5]
	return path

# Only explicitly allowed movements can be shared. No arbitrary scene data.
static func valid_edit(path:String)->bool:
	if path.length()>16 or not path.begins_with("N"): return false
	var seen:={Vector3.ZERO:true}
	var pt:=Vector3.ZERO
	for c in path:
		if not MOVES.has(c): return false
		pt+=MOVES[c]
		if pt.z>=0 or seen.has(pt) or absf(pt.x)>6 or pt.z< -15: return false
		seen[pt]=true
	return true

static func encode_edit(path:String)->String:
	if path.length()<5 or not valid_edit(path): return ""
	var raw:="2"
	for c in path: raw+=str("NEWS".find(c)+1)
	return raw+"%02d"%(int(raw)%97)

static func decode_edit(code:String)->String:
	if code.length()<8 or code.length()>19 or not code.begins_with("2"): return ""
	var path:=""
	for c in code.substr(1,code.length()-3):
		if c not in "1234": return ""
		path+="NEWS"[int(c)-1]
	return path if encode_edit(path)==code else ""
