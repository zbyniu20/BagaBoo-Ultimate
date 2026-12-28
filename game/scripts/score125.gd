extends RefCounted

# An instrument score is a chain of independent physical operations. Each
# confirmed operation is a safe restore point. Never store a depressed key.
const NAMES=[
	"Bell|Dzwon","Aerial|Antena","Raft channel|Kanał tratwy","Delayed echo|Opóźnione echo","Beacon|Nadajnik",
	"Root bridge|Most korzeni","Lantern brake|Hamulec latarni","Thread tension|Naciąg nici","Glass roof|Szklany dach","Seed net|Siatka nasion",
	"Cargo lift|Winda towarowa","Flywheel|Koło zamachowe","Empty prize|Pusta nagroda","Projector|Projektor","Crowd|Tłum",
	"Fuse bridge|Mostek","Shelf resonance|Drganie półki","Footprint|Ślad","Gutter|Rynna","Ground wire|Uziemienie",
	"Downbeat|Przedtakt","Trapdoor|Zapadnia","Audience|Widownia","Double|Dubler","Shadow|Cień",
	"Siding|Bocznica","Bellows|Miech","Gears|Przekładnia","Rewind|Przewiń","Last second|Ostatnia sekunda",
	"Polarity|Biegun","Tree rings|Słoje","Axle load|Nacisk osi","Dew ink|Atrament","Mask|Maska","Time loop|Pętla czasu"]
# W weights, P pressure, T intercept, R record/echo, C circuit, S settle,
# G grow, D divide flow, B counter-rotate, V reverse gesture.
const MAP=[
	["",""],["",""],["WTP","SDPW"],["RRPT","RTV"],["TCTG","VBT"],
	["GCP","DGP"],["GTB","PBT"],["GVRPS","DCS"],["DPS","PRCD"],["GWT","GTGD"],
	["WWC","CPP"],["BWT","TBB"],["WWT","SCWB"],["GTWS","BPT"],["DSD","GCTD"],
	["CPCG","DCCS"],["TPS","BTC"],["SRR","PWRS"],["DPDB","PWB"],["CST","DCTP"],
	["TRT","RDT"],["WSBW","TRS"],["VRC","TVT"],["RVC","BVC"],["WBC","RBS"],
	["DBT","CBTG"],["PDPDPD","DPDPDP"],["BWB","CBR"],["RVT","VVT"],["PST","VTS"],
	["CWT","CVCT"],["TGC","PGW"],["WTB","WBV"],["DPCVG","PCT"],["VBRP","RVB"],["VBT","RVS"]]
const ACTION={
	"W":"Balance|Wyrównaj","P":"Hold, release in band|Trzymaj, puść w polu","T":"Catch on beat|Złap na znak",
	"R":"Repeat|Powtórz","C":"Connect|Połącz","S":"Stop, then tap|Stój, potem dotknij","G":"Grow in pulses|Rośnij impulsami",
	"D":"Feed smaller tank|Napełnij mniejszy","B":"Brake at zero|Hamuj na zerze","V":"Mirror|Odbij"}
var route
var side
var pattern
var stage
var t=0.
var amount=0
var count=0
var fill=0.
var dead=false
var seed_value
var echo=0
var practice=false

func setup(k,b,seed_id,n=0):
	route=k
	side=b
	pattern=MAP[k][b-1]
	seed_value=seed_id
	stage=clampi(n,0,pattern.length()-1)
	reset()

func reset():
	t=0.
	count=0
	fill=0.
	dead=false
	amount=0
	echo=1+((route+side+stage+seed_value)%2)
	if kind()=="B": amount=3*direction()
	if kind()=="C": amount=1+(route+stage+side)%3

func kind():
	return pattern[stage] if stage<pattern.length() else ""

func direction():
	return -1 if echo==1 else 1

func offset():
	return (route+stage+side)%3+1

func cue():
	match kind():
		"W": return 1 if amount>direction()*offset() else 2
		"P": return echo if fill<.55 else 0
		"T": return echo if (practice and t>.4) or fmod(t,1.8)>.68 and fmod(t,1.8)<1.36 else 0
		"R","V":
			if t<.58: return 0
			return echo if kind()=="R" else 3-echo
		"C": return 1 if amount&1 else 2
		"S": return echo if t>.8 else 0
		"G": return (echo if count%2==0 else 3-echo) if t>.22 else 0
		"D": return 1 if amount<0 else (2 if amount>0 else echo)
		"B": return 1 if amount>0 else 2
	return 0

func dial():
	match kind():
		"P": return fill*6-3
		"T": return sin((t-.99)*TAU/1.8)*3
		"S": return maxf(0,3-4*t)
		"R","V": return direction()*2 if t<.58 else 0
		"G": return count-2
	return amount

func text(en):
	var name=ACTION[kind()].split("|")[int(not en)]
	var arrow=["○","←","→"][cue()]
	var info=""
	match kind():
		"W": info="%d / %d"%[amount,direction()*offset()]
		"P": info="%02d%%  55–95"%roundi(fill*100)
		"C": info="●" if amount==1 else ("● ●" if amount==3 else "  ●")
		"R","V": info=("←" if echo==1 else "→") if t<.58 else "?"
		"D": info="%d : %d"%[(count+amount)/2,(count-amount)/2]
		"B": info="%+d  →  0"%amount
		"G": info="%d / 4"%count
		"S","T": info="…" if not cue() else "!"
	return "%s   %s   %s"%[name,info,arrow]

# -1 rollback just this operation, 1 checkpoint, 2 complete.
func tick(dt,p,hit):
	if dead: return 0
	t+=dt
	var done=false
	var bad=hit==3
	if not bad:
		match kind():
			"W","B":
				if hit:
					amount+=-1 if hit==1 else 1
					if kind()=="B":
						done=amount==0
						if not done and not practice: t=0.
					else: done=amount==direction()*offset()
					bad=absi(amount)>3
				elif kind()=="B" and t>1.3 and not practice:
					amount=clampi(amount+direction(),-3,3)
					t=0.
			"P":
				if p==echo:
					fill+=dt*.8
					if practice: fill=minf(fill,.8)
					bad=fill>1.
				elif p: bad=true
				elif fill>0.:
					done=fill>=.55 and fill<=.95
					bad=not done
			"C":
				if hit:
					bad=not (amount&hit)
					amount=amount^hit
					done=amount==0
			"G","R","V","S","T":
				if hit:
					bad=hit!=cue()
					count+=1
					done=kind()!="G" or count==4
					t=0.
			"D":
				if hit:
					count+=1
					amount+=1 if hit==1 else -1
					bad=absi(amount)>1
					done=count==4 and amount==0
	if bad:
		reset()
		return -1
	if done:
		stage+=1
		if stage==pattern.length():
			dead=true
			return 2
		reset()
		return 1
	return 0
