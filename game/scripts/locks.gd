extends RefCounted
const Lang=preload("res://scripts/locale_book.gd")

const SIGNS := ["▲","●","◆","■","★","♥","☀","☾"]
const RUMORS := [
	["Zerknij pod antenę. W kałuży jest drugi pokój.","Look below the aerial. A second room in the puddle."],
	["Coś drapie pod korą. Odczytaj słoje.","Something scratches under the bark. Read the rings."],
	["Kto siedzi w trzynastym wagoniku?","Who sits in carriage number thirteen?"],
	["Pusta strona zostawia ślady w kurzu.","The blank page leaves tracks in the dust."],
	["Za lustrem jest jeszcze jedna garderoba.","Another dressing room lies beyond the mirror."],
	["Na taśmie słychać dzień po północy.","There is a day after midnight on the tape."],
	["Na zdjęciu ktoś trzyma klucze. Pod klifem słychać silnik.","Someone holds keys in the photo. An engine below the cliff."]]
const RULES := [
	["Policz krople","Count the drops"],["Której cyfry brakuje?","Which digit is missing?"],
	["Dodaj bilety","Add the tickets"],["Ile kartek zostanie?","Pages left?"],
	["Czytaj od prawej. Wybierz drugi znak","Read from the right. Pick the second sign"],
	["Wybierz większą liczbę","Pick the larger number"],["Znajdź numer znaku na kluczyku","Match the key symbol to its number"]]
var index := 0
var step := 0
var misses := 0
var answer := ""
var clues := []
var grid := ""
var waiting := false

# A distinct six-part solution per door and guest. Offline the random seed stays
# on that profile. A host reserves complete sequences to avoid room collisions.
func setup(door: int, n: int, reserved := {}, assigned := "") -> void:
	index = door
	step = 0
	misses = 0
	clues.clear()
	waiting = false
	var rng := RandomNumberGenerator.new()
	rng.seed = n*31 + door*17027
	while true:
		answer = ""
		for i in 6:
			answer += str(rng.randi_range(2 if door in [2,5] else 1,7 if door == 1 else 8))
		if assigned.length() == 6:
			answer = assigned
			break
		if not reserved.has(answer): break
	reserved[answer] = true
	var bag := SIGNS.duplicate()
	var layout := []
	grid = ""
	for i in 8:
		layout.append(bag.pop_at(rng.randi_range(0,bag.size()-1)))
		grid += "%d %s   " % [i+1,layout[i]]
	for c in answer:
		var v := int(c)
		var offset := rng.randi_range(1,4)
		match door:
			0: clues.append("● ".repeat(v))
			1: clues.append("%d    ?    %d" % [v-1,v+1])
			2:
				var a := rng.randi_range(1,v-1)
				clues.append("%d + %d" % [a,v-a])
			3: clues.append("%d − %d" % [v+offset,offset])
			4: clues.append("%d     %d     %d" % [1+(v+offset)%8,v,1+v%8])
			5:
				var small := rng.randi_range(1,v-1)
				clues.append("%d    |    %d" % ([v,small] if rng.randi()%2 else [small,v]))
			6: clues.append(layout[v-1])

func press(value: int) -> bool:
	if value < 1 or value > 8 or step >= 6 or waiting: return false
	if str(value) != answer[step]:
		misses += 1
		return false
	misses = 0
	step += 1
	return true

func help(en: int) -> String:
	if step >= 6: return ""
	var result: String = Lang.word(RULES[index][en]) + "    " + str(step+1)+"/6\n" + str(clues[step])
	if index == 6: result += "\n"+grid
	if misses >= 2: result += ("\n"+Lang.word("Try")+" " if en else "\nSpróbuj ")+answer[step]
	return result
