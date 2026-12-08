extends ColorRect
## Profile page: edit name and avatar (saved at once), read the stats.
## The avatar buttons under %Avatars are named by their units.csv id.

var _profile: Profile


func _ready() -> void:
	%NameEdit.max_length = Profile.NAME_MAX
	%NameEdit.text_changed.connect(_on_name_changed)
	%NameEdit.text_submitted.connect(func(_t): %NameEdit.release_focus())  # closes a phone keyboard
	for b: Button in %Avatars.get_children():
		b.pressed.connect(_on_avatar_picked.bind(String(b.name)))


## Fills the page from `profile` and shows it.
func open(profile: Profile) -> void:
	_profile = profile
	%NameEdit.text = profile.player_name
	%Avatars.get_node(profile.avatar).button_pressed = true
	%Won.text = str(profile.won)
	%Lost.text = str(profile.lost)
	%Fastest.text = Profile.time_text(profile.fastest_win) if profile.fastest_win > 0.0 else "-"
	%Highest.text = str(profile.highest_level) if profile.highest_level > 0 else "-"
	%Trained.text = str(profile.trained)
	%Defeated.text = str(profile.defeated)
	show()


func _on_name_changed(text: String) -> void:
	_profile.player_name = text.strip_edges()
	_profile.save()


func _on_avatar_picked(id: String) -> void:
	_profile.avatar = id
	_profile.save()
