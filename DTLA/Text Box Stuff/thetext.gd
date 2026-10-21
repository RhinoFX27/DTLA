extends CanvasLayer

@onready var concander = $theconcaner
@onready var middle = $theconcaner/Panel/HBoxContainer/middle
@onready var start = $theconcaner/Panel/HBoxContainer/start
@onready var end = $theconcaner/Panel/HBoxContainer/end
@onready var dude =$theconcaner/Panel/HBoxContainer2/name
var text_tween:Tween
var text_que=[]
var list_dudes=[]
enum State{
	ready,
	reading,
	finshed
}
var current_state=State.ready

# Called when the node enters the scene tree for the first time.
func _ready() -> void:
	print("starting state to: State.ready")
	Hide_textbox()
	input_text("hello 2 ","tom")
	input_text("hello 1 ","tom")
	input_text("hello 3 ","mich")
	input_text("hello 4 ","vy")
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
	start.text="*"
	var next_dude=list_dudes.pop_front()
	dude.text=next_dude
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

func  _process(_delta: float) -> void:
	match current_state:
		State.ready:
			if !(text_que.is_empty()):
				new_text()
			
		State.reading:
			if (Input.is_action_just_pressed("ui_accept")):
				middle.visible_characters=-1
				end.visible_characters=-1
				text_tween.kill()
				change_state(State.finshed)
		State.finshed:
			if (Input.is_action_just_pressed("ui_accept")):
				change_state(State.ready)
				Hide_textbox()
func input_text(next_text,dude_text):
	text_que.push_back(next_text)
	list_dudes.push_back(dude_text)



# Called every frame. 'delta' is the elapsed time since the previous frame.
