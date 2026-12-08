extends ColorRect
## Leaderboard page: this device's fastest match wins, one grid row each under the headings.


## Fills the table from `profile` and shows the page.
func open(profile: Profile) -> void:
	var table: GridContainer = %Table
	for cell in table.get_children().slice(table.columns):  # keep the heading row
		table.remove_child(cell)
		cell.queue_free()
	for i in profile.wins.size():
		var w: Dictionary = profile.wins[i]
		for text: String in [str(i + 1), w.name if w.name else "Player", str(w.level), Profile.time_text(w.time), w.date]:
			var label := Label.new()
			label.auto_translate_mode = Node.AUTO_TRANSLATE_MODE_DISABLED  # names are shown as typed
			label.text = text
			label.add_theme_font_size_override("font_size", 22)
			table.add_child(label)
	table.visible = not profile.wins.is_empty()
	%Empty.visible = profile.wins.is_empty()
	show()
