/// A thrall loses the role when borged, and the vampire is not left with a thrall that is gone.
/datum/unit_test/borged_thralls
	abstract_type = /datum/unit_test/borged_thralls
	var/datum/role/vampire/vampire
	var/datum/mind/thrall_mind

/datum/unit_test/borged_thralls/proc/make_player()
	var/mob/living/carbon/human/player = allocate(/mob/living/carbon/human)
	player.mind = new /datum/mind("borged_thralls_unit_test") // Not allocate()d: minds must never be deleted
	player.mind.current = player
	return player

/// Makes a vampire with one thrall, and returns the thrall's body.
/datum/unit_test/borged_thralls/proc/make_thrall()
	var/mob/living/carbon/human/master = make_player()
	var/mob/living/carbon/human/victim = make_player()
	vampire = new(master.mind, new /datum/faction/vampire)
	vampire.handle_enthrall(victim.mind)
	thrall_mind = victim.mind
	TEST_ASSERT_NOTNULL(thrall_mind.GetRole(THRALL), "the victim was not enthralled")
	TEST_ASSERT_EQUAL(length(vampire.faction.members), 2, "Wrong number of clan members before the borging.")
	return victim

/datum/unit_test/borged_thralls/proc/check_freed()
	TEST_ASSERT_NULL(thrall_mind.GetRole(THRALL), "the thrall is still a thrall after being borged")
	TEST_ASSERT_EQUAL(length(vampire.faction.members), 1, "Wrong number of clan members after the borging.")
	TEST_ASSERT(vampire in vampire.faction.members, "the vampire left the clan when the thrall was borged")

/datum/unit_test/borged_thralls/robotize/start()
	var/mob/living/carbon/human/victim = make_thrall()
	allocated += victim.Robotize(skipnaming = TRUE)
	check_freed()

/datum/unit_test/borged_thralls/mommify/start()
	var/mob/living/carbon/human/victim = make_thrall()
	allocated += victim.MoMMIfy(skipnaming = TRUE)
	check_freed()
