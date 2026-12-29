/datum/unit_test/ai_holopad
	abstract_type = /datum/unit_test/ai_holopad
	var/mob/living/silicon/ai/ai
	var/list/chunks_before

/datum/unit_test/ai_holopad/New()
	..()
	chunks_before = cameranet.chunks.Copy()

// The AI's eye makes camera chunks, which would last for the rest of the run. Turfs that later tests change lose the
// static such a chunk gave them.
/datum/unit_test/ai_holopad/Destroy()
	..()
	for(var/key in cameranet.chunks - chunks_before)
		var/datum/camerachunk/chunk = cameranet.chunks[key]
		for(var/turf/T in chunk.obscuredTurfs)
			T.obscured = null
		cameranet.chunks -= key

/datum/unit_test/ai_holopad/proc/new_pad(dx, dy)
	var/obj/machinery/hologram/holopad/pad = allocate(/obj/machinery/hologram/holopad, get_test_turf(dx, dy))
	pad.stat &= ~NOPOWER // The test area has no power
	return pad

/// Clicks the pad as the AI: once to look at it, and once more to project from it
/datum/unit_test/ai_holopad/proc/project_from(obj/machinery/hologram/holopad/pad)
	ai.eyeobj.forceMove(pad.loc)
	pad.attack_ai(ai)
	TEST_ASSERT_EQUAL(pad.master, ai, "The AI could not project from a holopad.")
	TEST_ASSERT_NOTNULL(pad.holo, "The holopad has no hologram.")

/datum/unit_test/ai_holopad/proc/new_ai()
	ai = allocate(/mob/living/silicon/ai, get_test_turf(1, 1), null, null, TRUE)
	ai.mind = new /datum/mind("unit_test_ai") // Not allocated: a mind must never be deleted
	ai.mind.current = ai
	if(!ai.eyeobj)
		ai.make_eyeobj()

/datum/unit_test/ai_holopad/proc/card_ai()
	var/mob/living/carbon/human/user = allocate(/mob/living/carbon/human, get_test_turf(1, 2))
	var/obj/item/device/aicard/card = allocate(/obj/item/device/aicard, get_test_turf(1, 2))
	card.attack(ai, user)
	TEST_ASSERT_EQUAL(ai.loc, card, "The AI was not carded.")

/datum/unit_test/ai_holopad/proc/assert_idle(obj/machinery/hologram/holopad/pad, when)
	TEST_ASSERT_NULL(pad.master, "A holopad still belongs to the AI [when].")
	TEST_ASSERT_NULL(pad.holo, "A holopad still shows the AI's hologram [when].")
	TEST_ASSERT_NULL(pad.ray, "A holopad still projects a ray [when].")
	TEST_ASSERT_EQUAL(pad.icon_state, "holopad0", "A holopad still looks active [when].")
	TEST_ASSERT_EQUAL(pad.use_power, MACHINE_POWER_USE_IDLE, "A holopad still uses active power [when].")

/datum/unit_test/ai_holopad/carded/start()
	new_ai()
	var/obj/machinery/hologram/holopad/pad = new_pad(3, 1)
	project_from(pad)
	card_ai()
	assert_idle(pad, "after it was carded")

// Two pads so close that the hologram doesn't leave the first one's range on its way to the second
/datum/unit_test/ai_holopad/second_pad/start()
	new_ai()
	var/obj/machinery/hologram/holopad/first = new_pad(2, 1)
	var/obj/machinery/hologram/holopad/second = new_pad(5, 1)
	project_from(first)
	project_from(second)
	assert_idle(first, "after it moved on to another one")
	TEST_ASSERT_EQUAL(ai.current, second, "The AI is not using the second holopad.")
	card_ai()
	assert_idle(first, "after it was carded")
	assert_idle(second, "after it was carded")
