extends RefCounted
# Expire only navigation help and control legends. Dialogue, alerts, timed
# instructions and invitations never go through the visibility timer.
const HOLD=5.0
const FADE=.65
const MODES=[
	"Controls • Auto|Sterowanie • Znika|Steuerung • Auto|Controles • Auto|Commandes • Auto|Bediening • Auto|Comandi • Auto|Controles • Auto",
	"Controls • Always|Sterowanie • Zawsze|Steuerung • Immer|Controles • Siempre|Commandes • Toujours|Bediening • Altijd|Comandi • Sempre|Controles • Sempre"
]
const HELP="On trails, raise your left hand and look at it • M|Na trasie unieś lewą dłoń i spójrz na nią • M|Auf dem Weg die linke Hand heben und ansehen • M|En ruta, levanta la mano izquierda y mírala • M|En chemin, lève la main gauche et regarde-la • M|Hef op de route je linkerhand en kijk ernaar • M|Sul percorso alza la mano sinistra e guardala • M|No percurso, levante a mão esquerda e olhe para ela • M"
var expires:=0.
var context:=[]
var last_hint:=""
var until_hint:=0.
var fading:=false
var held:=0.
var recall:=false
# A deliberate look at a raised left hand also works on trails with no map.
# Do not intercept grip, touch, hand physics or other controller actions.
func glance(dt:float,raised:bool):
	held=minf(.45,held+dt) if raised else 0.
	recall=held>=.45

func reset():
	context.clear()
	held=0.
	recall=false
	last_hint=""
	until_hint=0.
	expires=0.

func alpha(deadline:float,now:float,quiet:bool)->float:
	if quiet: return float(now<deadline)
	return clampf((deadline-now)/FADE,0.,1.)

func show(a,lines:Array,optional:bool,tip_id:=""):
	var hud=a.hud
	var menu:bool=a.panel not in ["","court","round","voyage52"]
	var protected_ui:bool=menu or a.paused or a.blocked or a.zone==0 and a.panel=="" or a.room.can_answer() or a.journal.failed or not a.room.invites.is_empty()
	if a.ritual and a.ritual.enabled and a.ritual.eye.visible: protected_ui=true
	if a.walk and (a.walk.scene_lock.active or (a.walk.boss and a.walk.boss.active) or (a.walk.trial and a.walk.trial.active)): protected_ui=true
	var bottom:=1.
	var clue:=1.
	if protected_ui or a.journal.data.get("controls_always65",false):
		reset()
	else:
		var key:=[a.zone,a.panel,a.city.foot if a.city else false,a.walk.goal if a.walk else -1,lines[4]]
		var now:float=a.stamp
		if key!=context or recall or a.wrist.visible or a.coach.message!="":
			context=key
			expires=now+HOLD+FADE
			last_hint=""
		bottom=alpha(expires,now,hud.gentle)
		if optional and a.flash_time<=0 and not a.coach.message:
			if tip_id.is_empty(): tip_id=lines[3]
			if last_hint!=tip_id:
				last_hint=tip_id
				until_hint=now+HOLD+FADE
			clue=alpha(until_hint,now,hud.gentle)
		else: last_hint=""
	if bottom==0.: lines[4]=""
	if clue==0.: lines[3]=""
	if fading or bottom<1. or clue<1.:
		hud.fade_line(3,clue)
		hud.fade_line(4,bottom)
	fading=bottom<1. or clue<1.
