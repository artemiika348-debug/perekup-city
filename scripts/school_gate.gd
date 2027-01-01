extends StaticBody3D
class_name SchoolGate

func interact(_player: PlayerController) -> void:
	var attended := not GameState.attended_today
	GameState.finish_school_day(attended)
	if attended:
		GameState.status_changed.emit("Ты пришёл на уроки. Следующий учебный день начался.")
	else:
		GameState.status_changed.emit("Ты решил прогулять. Родители расстроены, карманные деньги уменьшились.")
