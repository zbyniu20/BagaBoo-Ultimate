extends RefCounted

# Each of two sockets holds one passive device. Never adjusts tournament scoring.
const GEAR:=[
	["Zacisk","Clamp","Szerszy chwyt liny","Reach the rope farther"],
	["Sprężyna","Spring","Wyższe odbicie dłoni","Higher palm jumps"],
	["Hak","Hook","Większy zasięg soczewki","Reach distant lenses"],
	["Mata","Mat","Łagodniejsze opadanie","Softer descent"],
	["Lampa","Lamp","Szerszy krąg światła","Wider pool of light"],
	["Próbnik","Probe","Licznik na czerwone oczy","Red-eye countdown"],
	["Korba","Crank","Szybsze gesty stacji","Shorter station holds"],
	["Klin","Wedge","Dłuższe okno światła","Longer light window"],
	["Kreda","Chalk","Częstsze punkty zapisu","More checkpoints"],
	["Szkło","Glass","Większy zasięg odłamków","Larger shard radius"],
	["Kompas","Compass","Odległość od łowcy","Hunter range"],
	["Lusterko","Mirror","Znacznik ukrytej taśmy","Hidden tape marker"],
	["Grzechotka","Rattle","Dłuższy wabik","Longer decoy"],
	["Tłumik","Silencer","Wolniej narasta hałas","Slower noise build-up"],
	["Projektor","Projector","Cztery powtórki zamiast trzech","Four repeats before the trap"],
	["Budzik","Alarm","Wcześniejsza aktywacja echa solo","Faster solo decoy recharge"],
	["Linka","Lifeline","Dalszy kontakt z rdzeniem","Longer core reach"],
	["Dzwonek","Bell","Wcześniejszy sygnał łowcy","Earlier hunter alert"],
	["Flara","Flare","Większe znaczniki celów","Larger target markers"],
	["Poduszka","Cushion","Dłuższa osłona po schwytaniu","Longer respawn protection"],
	["Podnośnik","Jack","Szybsze ruszanie","Quicker acceleration"],
	["Hamulec","Brake kit","Krótsze hamowanie","Shorter braking distance"],
	["Sonar","Sonar","Wczesny alarm przypływu","Early flood alarm"],
	["Przekładnia","Steering","Ciaśniejsze skręty","Tighter turns"]]

static func loadout(data:Dictionary)->Array:
	var out:=[]
	if data.get("kit") is Array:
		for v in data.kit:
			if typeof(v) in [TYPE_FLOAT,TYPE_INT] and int(v)>=0 and int(v)<24 and not out.has(int(v)):
				out.append(int(v))
			if out.size()==2: break
	return out
