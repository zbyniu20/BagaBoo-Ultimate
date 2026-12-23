extends RefCounted

# English and Polish are authored alongside each activity. The other six
# columns are offline, keyed by their exact English source before formatting.
const CODES:=["en","pl","de","es","fr","nl","it","pt"]
const NAMES:=["English","Polski","Deutsch","Español","Français","Nederlands","Italiano","Português"]
static var index:=0
static var words:={}
static var missing:={}

static func select(code):
	index=CODES.find(code) if code is String else 0
	if index<0: index=0
	words.clear()
	missing.clear()
	if index<2: return
	for part in ["interface","journey","stories"]:
		var path:String="res://i18n/"+part+".txt"
		for row in FileAccess.get_file_as_string(path).split("\n",false):
			var fields:=row.strip_edges().split("|")
			if fields.size()==7:
				words[fields[0].replace("\\n","\n")]=fields[index-1].replace("\\n","\n")

static func word(value:String)->String:
	if index<2 or value=="": return value
	var key:=value.strip_edges()
	if not words.has(key):
		if missing.size()<128: missing[key]=true
		return value
	var result:String=words[key]
	if value.length()==key.length(): return result
	var start:=value.find(key)
	return value.left(start)+result+value.substr(start+key.length())
