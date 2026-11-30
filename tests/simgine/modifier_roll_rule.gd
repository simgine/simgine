extends TestSuite

const SEED := 42
const VALUE_RANGE := Vector2(0.0, 1.0)
const DEFAULT_VALUE := 0.5


func test_unmatched_gender() -> void:
	var rule := ModifierRollRule.new()
	rule.ranges = { ModifierRollRule.GenderMatch.FEMALE: Vector2(0.2, 0.4) }

	var rng := RandomNumberGenerator.new()
	rng.seed = SEED
	var initial_state := rng.state

	assert_eq(rule.roll(rng, Character.Gender.MALE, VALUE_RANGE, DEFAULT_VALUE), DEFAULT_VALUE)
	assert_eq(rng.state, initial_state, "shouldn't consume a draw")


func test_gender_ranges() -> void:
	var rule := ModifierRollRule.new()
	rule.ranges = {
		ModifierRollRule.GenderMatch.FEMALE: Vector2.ZERO,
		ModifierRollRule.GenderMatch.MALE: Vector2.ONE,
		ModifierRollRule.GenderMatch.ANY: VALUE_RANGE,
	}

	var rng := RandomNumberGenerator.new()
	rng.seed = SEED
	var initial_state := rng.state

	assert_eq(rule.roll(rng, Character.Gender.FEMALE, VALUE_RANGE, DEFAULT_VALUE), 0.0)
	assert_eq(rule.roll(rng, Character.Gender.MALE, VALUE_RANGE, DEFAULT_VALUE), 1.0)
	assert_eq(rng.state, initial_state, "fixed ranges shouldn't consume draws")

	var weight := rng.randf()
	rng.seed = SEED
	var value := rule.roll(rng, Character.Gender.NON_BINARY, VALUE_RANGE, DEFAULT_VALUE)
	assert_approx_eq(value, weight)


func test_triangular_roll() -> void:
	var rule := ModifierRollRule.new()
	rule.ranges = { ModifierRollRule.GenderMatch.ANY: Vector2(-2.0, 0.5) }
	rule.distribution = ModifierRollRule.Distribution.TRIANGULAR

	var rng := RandomNumberGenerator.new()
	rng.seed = SEED
	var weight := (rng.randf() + rng.randf()) * 0.5
	rng.seed = SEED

	var value := rule.roll(rng, Character.Gender.FEMALE, Vector2(-1.0, 1.0), 0.0)
	assert_approx_eq(value, lerpf(-1.0, 0.5, weight))
