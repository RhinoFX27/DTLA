extends CanvasLayer

@onready var concander = $theconcaner
@onready var middle = $theconcaner/Panel/HBoxContainer/middle
@onready var start = $theconcaner/Panel/HBoxContainer/start
@onready var end = $theconcaner/Panel/HBoxContainer/end
@onready var dude =$theconcaner/Panel/HBoxContainer2/name
var text_tween:Tween
var text_que=[]
var current_speaker: String = ""
enum State{
	ready,
	reading,
	finshed,
	inactive
}
var current_state=State.inactive

signal all_text_completed
signal text_line_completed

# Called when the node enters the scene tree for the first time.
func _ready() -> void:
	Hide_textbox()
	pass # Replace with function body.

func Hide_textbox():
	dude.text=""
	end.text=""
	start.text=""
	middle.text=""
	concander.hide()
	pass

func new_text():
	var next_text=text_que.pop_front()
	middle.text=next_text
	change_state(State.reading)
	middle.visible_characters=0
	if text_tween and text_tween.is_valid():
		text_tween.kill()
	text_tween=create_tween()
	
	text_tween.tween_property(middle,"visible_characters",next_text.length(),.5)
	end.text="v"
	end.visible_characters=0
	text_tween.tween_property(end,"visible_characters",1,.5)
	text_tween.tween_callback(func():
		change_state(State.finshed)
		)
	show_textbox()
	


func show_textbox():
	#set_process(true)
	start.text="*"
	dude.text= current_speaker
	concander.show()

func change_state(next_state):
	current_state = next_state
	match current_state:
		State.ready:
			print("Chaning state to: State.ready")
		State.reading:
			print("Chaning state to: State.reading")
		State.finshed:
			print("Chaning state to: State.finshed")
		State.inactive:
			print("Changing state to: State.inactive")

func  _process(_delta: float) -> void:
	match current_state:
		State.ready:
			if !(text_que.is_empty()):
				new_text()
			else:
				text_line_completed.emit()
			
		State.reading:
			if is_advance_input_pressed():
				middle.visible_characters=-1
				end.visible_characters=-1
				if text_tween and text_tween.is_valid():
					text_tween.kill()
				change_state(State.finshed)
		State.finshed:
			if is_advance_input_pressed():
				change_state(State.ready)
		State.inactive:
			Hide_textbox()
			all_text_completed.emit()
			set_process(false)

func is_advance_input_pressed() -> bool:
	return Input.is_action_just_pressed("ui_accept") or Input.is_action_just_pressed("mouse_left_click")

func Que_text(speaker_name: String, next_text: String):
	current_speaker = speaker_name
	text_que.push_back(next_text)
	if current_state == State.inactive:
		set_process(true)
		change_state(State.ready)

func set_inactive():
	change_state(State.inactive)
