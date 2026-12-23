extends RefCounted

# Scenarios address a destination by its stable ID. Walk the two real pages
# so the tests still exercise the buttons, including direct access to Crew.
static func choose(app):
	if app.panel=="top" and app.cursor!=2:
		var action:int=app.cursor
		for i in app.GROUPS.size():
			var index:int=app.GROUPS[i].find(action)
			if index>=0:
				app.cursor=i
				app.select()
				app.cursor=index
				break
	app.select()
