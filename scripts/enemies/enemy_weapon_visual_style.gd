extends RefCounted
## Placeholder procedural weapons for Scout / Raider / Brute. Presentation only.
## Takes archetype as int (0=Scout, 1=Raider, 2=Brute) to avoid script resolve cycles.


const WeaponArt := preload("res://scripts/visual/weapon_art.gd")

static func style_for_archetype(archetype: int) -> Dictionary:
	match archetype:
		0: # Scout
			return _dagger()
		2: # Brute
			return _warhammer()
		_:
			return _sword()


static func _dagger() -> Dictionary:
	return {
		"display_name": "Dagger",
		"form": WeaponArt.Form.DAGGER,
		"blade_scale": Vector2(0.95, 0.95),
		"rest_offset": Vector2(10.0, -1.0),
		"rest_angle_deg": -8.0,
		"windup_angle_deg": -42.0,
		"strike_angle_deg": 38.0,
	}


static func _sword() -> Dictionary:
	return {
		"display_name": "Sword",
		"form": WeaponArt.Form.SWORD,
		"blade_scale": Vector2.ONE,
		"rest_offset": Vector2(12.0, -1.5),
		"rest_angle_deg": -5.0,
		"windup_angle_deg": -48.0,
		"strike_angle_deg": 52.0,
	}


static func _warhammer() -> Dictionary:
	# Heavy head silhouette — distinct from player polearm.
	return {
		"display_name": "Warhammer",
		"form": WeaponArt.Form.HAMMER,
		"blade_scale": Vector2(1.05, 1.05),
		"rest_offset": Vector2(14.0, 0.0),
		"rest_angle_deg": 12.0,
		"windup_angle_deg": -55.0,
		"strike_angle_deg": 62.0,
		"rush_windup_angle_deg": -70.0,
	}
