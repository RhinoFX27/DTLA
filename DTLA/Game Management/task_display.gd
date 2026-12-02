extends Control

var active_tasks = []
var labels = []

# Called when the node enters the scene tree for the first time.
func _ready() -> void:
	active_tasks = []
	labels = [$Labels/Label1, $Labels/Label2, $Labels/Label3, $Labels/Label4]
	GlobalRunManager.task_change.connect(_on_task_change)
	if not GlobalRunManager.tutorial_active:
		queue_free()


# Called every frame. 'delta' is the elapsed time since the previous frame.
func _process(delta: float) -> void:
	pass
	
func _on_task_change(task: GlobalRunManager.TUTORIAL_TASKS, state: GlobalRunManager.TUTORIAL_TASK_STATE):
	if state == GlobalRunManager.TUTORIAL_TASK_STATE.INTRODUCED:
		active_tasks.append(task)
	else:
		active_tasks.erase(task)
	
	for label in labels:
		label.text = ""
	
	for i in range(len(active_tasks)):
		labels[i].text = _task_to_text(active_tasks[i])

func _task_to_text(task: GlobalRunManager.TUTORIAL_TASKS) -> String:
	match task:
		GlobalRunManager.TUTORIAL_TASKS.PLAY_ROW:
			return "Click a button on the side to play a card in that row."
		GlobalRunManager.TUTORIAL_TASKS.PLAY_COL:
			return "Click a button on the side to play a card in that column."
		GlobalRunManager.TUTORIAL_TASKS.HURT_ENEMY:
			return "Score another blackjack to keep damaging the enemy."
		GlobalRunManager.TUTORIAL_TASKS.PLAYER_HURT:
			return "Lose some more sanity to show that you have what it takes."
		GlobalRunManager.TUTORIAL_TASKS.PLAYER_USE_ACTION:
			return "Play any action card in your hand."
		GlobalRunManager.TUTORIAL_TASKS.HIT_BLACK_JACK:
			return "Score the board with a line that has a sum of 21."
		GlobalRunManager.TUTORIAL_TASKS.HIT_BUST:
			return "Score the board with a line that has a sum over 21."
		GlobalRunManager.TUTORIAL_TASKS.PUSH_EDGE:
			return "Play cards in a row or column to push another card off the edge."
		GlobalRunManager.TUTORIAL_TASKS.SELECT_CHARM:
			return "Finish off the monster with more blackjacks to get out of here!"
		_:
			return "Unknown Task."
