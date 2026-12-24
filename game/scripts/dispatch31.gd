extends RefCounted
# In-world destinations only. Never store a user's location or a real address.
const NAME="Quick routes|Szybkie trasy|Schnellrouten|Rutas rápidas|Trajets rapides|Snelle routes|Percorsi rapidi|Rotas rápidas"
const WORDS:=[
	"Nearest door|Najbliższe wejście|Nächste Tür|Entrada cercana|Entrée proche|Dichtste deur|Porta vicina|Porta próxima",
	"Return to base|Wróć do bazy|Zur Basis|Volver a la base|Retour à la base|Terug naar basis|Torna alla base|Voltar à base",
	"Save GPS target|Zapisz cel GPS|GPS-Ziel merken|Guardar destino|Mémoriser la cible|GPS-doel opslaan|Salva meta GPS|Salvar destino",
	"Choose a district or door first|Najpierw wybierz dzielnicę lub wejście|Erst Bezirk oder Tür wählen|Elige zona o entrada|Choisir un quartier ou une porte|Kies eerst wijk of deur|Scegli una zona o porta|Escolha bairro ou porta",
	"Saved|Zapisano|Gespeichert|Guardado|Enregistré|Opgeslagen|Salvato|Salvo",
	"Resume GPS|Wznów GPS|GPS fortsetzen|Reanudar GPS|Reprendre GPS|GPS hervatten|Riprendi GPS|Retomar GPS",
	"Remove favourite|Usuń ulubione|Favorit löschen|Quitar favorito|Retirer favori|Favoriet wissen|Rimuovi preferito|Excluir favorito",
	"Pin after current activity|Trasa po zakończeniu zadania|Nach der Aufgabe|Tras la actividad|Après la mission|Na de activiteit|Dopo la missione|Depois da atividade",
	"Finish delivery first|Najpierw zakończ dostawę|Erst liefern|Termina el reparto|Finir la livraison|Bezorg eerst|Finisci la consegna|Termine a entrega",
	"No route|Brak trasy|Kein Weg|Sin ruta|Aucun trajet|Geen route|Nessun percorso|Sem rota",
	"Full • remove one first|Pełna lista • usuń jeden cel|Liste voll|Lista llena|Liste pleine|Lijst vol|Elenco pieno|Lista cheia",
	"Next|Dalej|Weiter|Siguiente|Suite|Volgende|Avanti|Próximo",
	"Walk|Pieszo|Zu Fuß|A pie|À pied|Te voet|A piedi|A pé",
	"Drive|Autem|Fahren|En coche|En voiture|Auto|In auto|Carro"]
var cache_key:=[]
var nearest:=-1

static func pins(j)->Array:
	var out:=[]
	var raw=j.data.get("routes31")
	if raw is Array:
		for v in raw.slice(0,3):
			if typeof(v) in [TYPE_INT,TYPE_FLOAT] and v>=0 and v<=19 and v==int(v) and not out.has(int(v)):
				out.append(int(v))
	return out

static func title(os,k:int)->String:
	if k<0 or k>19: return os.trn(WORDS[3])
	if k==19: return os.T.t("base")
	return os.district(k) if k<9 else os.Dive.SITES[k-9]

static func point(os,k:int)->Vector3:
	if k==19: return os.Route.BASE
	return os.hub(k) if k<9 else os.gate(k-9)

static func distance(road:PackedVector3Array,origin:Vector3,end:Vector3)->float:
	if road.is_empty(): return INF
	var length:=origin.distance_to(road[0])+end.distance_to(road[-1])
	for i in range(1,road.size()): length+=road[i].distance_to(road[i-1])
	return length

func closest(os,c)->int:
	var key:=[c.pos,c.foot,c.flooded]
	if key==cache_key: return nearest
	cache_key=key
	nearest=-1
	var best:=INF
	for i in 10:
		var to:Vector3=os.gate(i)
		var metres:=distance(os.navigation.path(c,to),c.pos,to)
		if metres<best:
			best=metres
			nearest=i+9
	return nearest

func rows(os)->Array:
	var list:=[os.trn(WORDS[0]),os.trn(WORDS[1]),os.trn(WORDS[2])]
	var saved:=pins(os.journal)
	for k in saved: list.append("★   "+title(os,k))
	for k in saved: list.append(os.trn(WORDS[6])+"   /   "+title(os,k))
	return list

func destination(os,c,i:int)->int:
	if i==0: return closest(os,c)
	if i==1: return 19
	var saved:=pins(os.journal)
	if i>=3 and i<3+saved.size(): return saved[i-3]
	return -1

func detail(os,i:int)->String:
	if i==2: return title(os,os.target)+"   •   %d/3"%pins(os.journal).size()
	if i>=3+pins(os.journal).size(): return os.trn(WORDS[6])
	return os.trn(WORDS[5])

func choose(app,os,i:int):
	var loc:=destination(os,app.city,i)
	if i==0 and loc<0:
		os.toast(app,os.trn(WORDS[9]))
		return
	if loc>=0:
		if os.apps.task>=0:
			os.toast(app,os.trn(WORDS[8]))
			return
		if os.navigation.path(app.city,point(os,loc)).is_empty():
			os.toast(app,os.trn(WORDS[9]))
			return
		os.pin(loc)
		app.go("")
		if not os.idle(app): os.toast(app,os.trn(WORDS[7]))
		return
	var saved:=pins(os.journal)
	if i==2:
		if os.target<0 or os.target>19:
			os.toast(app,os.trn(WORDS[3]))
			return
		if not saved.has(os.target) and saved.size()>=3:
			os.toast(app,os.trn(WORDS[10]))
			return
		saved.erase(os.target)
		saved.push_front(os.target)
	else:
		var idx:=i-3-saved.size()
		if idx<0 or idx>=saved.size(): return
		saved.remove_at(idx)
	var before=os.journal.snapshot()
	os.journal.data.routes31=saved
	if not os.journal.commit(before):
		os.toast(app,os.T.t("again"))
		return
	app.go("handset",2)
	os.toast(app,os.trn(WORDS[4]))
