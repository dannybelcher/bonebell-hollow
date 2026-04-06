extends Node

enum Season {
	SPRING,
	SUMMER,
	FALL,
	WINTER
}

signal year_changed(new_year: int)
signal season_changed(new_season: int)
signal day_changed(new_day: int)
signal week_change(new_week: int)

var current_time: float = 0.0
var current_day: int = 1
var current_week: int = 1
var current_season: int = Season.SPRING
var current_year: int = 1
var day_length: float = 100.0
var is_24_hour: bool = false
var is_paused: bool = false

const DAYS_PER_WEEK: int = 7
const WEEKS_PER_SEASON: int = 4

func _physics_process(delta: float) -> void:
	if is_paused:
		return
	
	current_time += delta / day_length
	
	if current_time >= 1.0:
		current_time -= 1.0
		_advance_day()

func _compare_time(time_1: String, time_2: String) -> bool:
	return _parse_time_to_minutes(time_1) > _parse_time_to_minutes(time_2)

func _parse_time_to_minutes(time_str: String) -> int:
	var upper := time_str.to_upper().strip_edges()
	var is_pm := upper.ends_with("PM")
	var is_am := upper.ends_with("AM")
	
	if is_am or is_pm:
		upper = upper.substr(0, upper.length() - 2).strip_edges()
	
	var parts := upper.split(":")
	var hours := int(parts[0])
	var minutes := int(parts[1]) if parts.size() > 1 else 0
	
	if is_am or is_pm:
		if is_pm and hours != 12:
			hours += 12
		elif is_am and hours == 12:
			hours = 0
	
	return hours * 60 + minutes

func _advance_season() -> void:
	if current_season == Season.WINTER:
		current_year += 1
		emit_signal("year_changed", current_year)
	current_season = (current_season + 1) % 4
	emit_signal("season_changed", current_season)

func _advance_day() -> void:
	current_day += 1
	emit_signal("day_changed", current_day)
	
	if current_day > DAYS_PER_WEEK:
		current_day = 1
		_advance_week()

func _advance_week() -> void:
	current_week += 1
	emit_signal("week_change", current_week)
	
	if current_week > WEEKS_PER_SEASON:
		current_week = 1
		_advance_season()

func pause_time() -> void:
	is_paused = !is_paused

func get_day() -> int:
	return ((current_week - 1) * DAYS_PER_WEEK) + current_day
	
func get_time_as_string() -> String:
	var total_minutes := int(current_time * 24 * 60)
	var hours := total_minutes / 60
	var minutes := total_minutes % 60
	
	if is_24_hour:
		return "%02d:%02d" % [hours, minutes]
	else:
		var suffix := "AM"
		var display_hours := hours
		if hours == 0:
			display_hours = 12
		elif hours == 12:
			suffix = "PM"
		elif hours > 12:
			display_hours = hours - 12
			suffix = "PM"
		return "%d:%02d%s" % [display_hours, minutes, suffix]

func get_season_name() -> String:
	match current_season:
		Season.SPRING: return "Spring"
		Season.SUMMER: return "Summer"
		Season.FALL:   return "Fall"
		Season.WINTER: return "Winter"
	return "Unknown"
