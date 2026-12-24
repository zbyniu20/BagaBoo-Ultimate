extends RefCounted
const Txt=preload("res://scripts/phrases.gd")
func select(app):
	match app.panel:
		"handset": app.street.night.choose(app,app.cursor)
		"phone":
			if app.street and app.cursor>=4:
				app.street.night.choose(app,app.cursor-4)
				return
			if app.street and (app.street.watch.mode>=0 or app.city.reserved33 or app.city.busy34 or app.city.road35 or app.city.pair35):
				app.notice(Txt.t(91),Txt.t(91))
				return
			if (app.cursor==3 or not app.room.seat) and app.phone.choose(app.cursor,app.city):
				app.world.tour.end()
				app.world.strand.enabled=false
				app.go("")
			elif app.cursor==0 and app.phone.album==9: app.notice("Album gotowy","Album complete")
			else: app.notice("Wróć pustym autem do garażu","Return to the garage empty")
