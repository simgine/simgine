class_name ModifierRollRule
extends Resource
## Describes how to radomize a body modifier.

## Controls how values are sampled within the roll interval.
enum Distribution {
	## Samples evenly across the interval.
	UNIFORM,
	## Favors values near the midpoint over values near either end.
	TRIANGULAR,
}

## Selects which characters a roll range applies to.
enum GenderMatch {
	FEMALE,
	MALE,
	## Applies when the character has no matching gender-specific range.
	ANY,
}

@export var distribution: Distribution
@export var ranges: Dictionary[GenderMatch, Vector2]


## Samples within the backend's valid range. Fixed values don't advance the RNG.
func roll(
	rng: RandomNumberGenerator,
	gender: Character.Gender,
	value_range: Vector2,
	default_value: float,
) -> float:
	var interval := _resolve_range(gender, default_value)
	var lower := maxf(interval.x, value_range.x)
	var upper := minf(interval.y, value_range.y)
	if not interval.is_finite() or lower > upper:
		Log.error(
			"Invalid roll interval %s for range %s in '%s'",
			interval,
			value_range,
			resource_path,
		)
		return default_value

	if lower == upper:
		return lower

	var weight := rng.randf()
	if distribution == Distribution.TRIANGULAR:
		weight = (weight + rng.randf()) * 0.5

	return lerpf(lower, upper, weight)


func _resolve_range(gender: Character.Gender, default_value: float) -> Vector2:
	match gender:
		Character.Gender.FEMALE when ranges.has(GenderMatch.FEMALE):
			return ranges[GenderMatch.FEMALE]
		Character.Gender.MALE when ranges.has(GenderMatch.MALE):
			return ranges[GenderMatch.MALE]
		_:
			return ranges.get(GenderMatch.ANY, Vector2(default_value, default_value))
