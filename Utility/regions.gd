@tool
extends EditorScript

#region region1
var test
var test2
var test3

func test7():
	pass
#endregion

func _run() -> void:
	var button = Button.new()
	button.text = "Fold/Unfold all regions"
	var base = EditorInterface.get_script_editor()
	base.get_child(0).get_child(0).add_child(button)
	button.move_to_front()
	button.pressed.connect(func():
		var editor = EditorInterface.get_script_editor().get_current_editor().get_base_editor()
		if editor is CodeEdit:
			for i in editor.get_line_count():
				if editor.is_line_code_region_start(i):
					if editor.is_line_folded(i):
						editor.unfold_line(i)
					else:
						editor.fold_line(i)
	)


#region region2
var test4
var test5
var test6

func test8():
	pass
#endregion
