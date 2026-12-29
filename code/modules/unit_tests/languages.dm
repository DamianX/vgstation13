// Every language needs its own key, or the prefix a player types picks the wrong one.
/datum/unit_test/languages/start()
	var/list/keys_used = list()
	for (var/language in subtypesof(/datum/language))
		var/datum/language/L = allocate(language)

		// 1. Check the list
		var/list/dupes = list()
		for (var/name in keys_used)
			if (keys_used[name] == L.key)
				dupes += name
		if (dupes.len)
			TEST_FAIL("[L.name] ([L.key]) uses a duplicate key. Dupes: [english_list(dupes)]")

		// 2. Add it
		keys_used[L.name] = L.key

/// Universal speak/understand cover languages missing from the languages list, so pickers and help pages must use the language helpers.
/datum/unit_test/languages/universal_languages_cover_all_languages/start()
	var/mob/living/test_mob = allocate(/mob/living)

	var/datum/language/outside = null
	var/datum/language/restricted = null
	var/datum/language/common = all_languages[LANGUAGE_GALACTIC_COMMON]
	for (var/language_name in all_languages)
		var/datum/language/candidate = all_languages[language_name]
		if (candidate in test_mob.languages)
			continue
		if ((candidate.flags & RESTRICTED) && !istype(candidate, /datum/language/common))
			if (!restricted)
				restricted = candidate
			continue
		if (!outside)
			outside = candidate

	TEST_ASSERT_NOTNULL(outside, "every non-restricted language is already in the test mob's languages list")

	TEST_ASSERT(!test_mob.can_speak_lang(outside), "a mob can speak [outside.name] without knowing it")
	TEST_ASSERT(!(outside in test_mob.get_spoken_languages()), "a mob lists [outside.name] as spoken without knowing it")
	TEST_ASSERT(!(outside in test_mob.get_known_languages()), "a mob lists [outside.name] as known without knowing it")

	test_mob.universal_speak = TRUE
	TEST_ASSERT(test_mob.can_speak_lang(outside), "universal speak does not let a mob speak [outside.name]")
	TEST_ASSERT(outside in test_mob.get_spoken_languages(), "universal speak does not list [outside.name] as spoken")
	TEST_ASSERT(outside in test_mob.get_known_languages(), "universal speak does not list [outside.name] as known")

	test_mob.set_default_language(outside)
	TEST_ASSERT_EQUAL(test_mob.default_language, outside, "A mob with universal speak could not pick [outside.name] as its default language.")

	test_mob.universal_speak = FALSE
	test_mob.universal_understand = TRUE
	TEST_ASSERT(!(outside in test_mob.get_spoken_languages()), "universal understand lists [outside.name] as spoken")
	TEST_ASSERT(outside in test_mob.get_known_languages(), "universal understand does not list [outside.name] as known")

	test_mob.universal_speak = TRUE
	if (restricted)
		TEST_ASSERT(test_mob.can_speak_lang(restricted), "universal speak does not let a mob speak the restricted [restricted.name]")
		TEST_ASSERT(!(restricted in test_mob.get_spoken_languages()), "universal speak lists the restricted [restricted.name] in the picker")
		var/datum/language/previous = test_mob.default_language
		test_mob.set_default_language(restricted)
		TEST_ASSERT_EQUAL(test_mob.default_language, previous, "A mob picked the restricted [restricted.name] as its default language through universal speak.")

	// Galactic Common is restricted but should still be selectable by a mob that
	// can speak it through the universal flags.
	if (common && !(common in test_mob.languages))
		TEST_ASSERT(common in test_mob.get_spoken_languages(), "universal speak does not list Galactic Common in the picker")
		test_mob.set_default_language(common)
		TEST_ASSERT_EQUAL(test_mob.default_language, common, "A mob with universal speak could not pick Galactic Common as its default language.")

/datum/unit_test/languages/default_language_falls_back_when_unspeakable/start()
	var/mob/living/test_mob = allocate(/mob/living)

	var/datum/language/known = null
	var/datum/language/outside = null
	for (var/language_name in all_languages)
		var/datum/language/candidate = all_languages[language_name]
		if (candidate.flags & RESTRICTED)
			continue
		if (!known)
			known = candidate
		else if (!outside)
			outside = candidate

	TEST_ASSERT(known && outside, "not enough non-restricted languages to run this test")

	test_mob.languages.Add(known)
	test_mob.init_language = known

	test_mob.universal_speak = TRUE
	test_mob.set_default_language(outside)
	TEST_ASSERT_EQUAL(test_mob.default_language, outside, "A mob with universal speak could not pick [outside.name] as its default language.")

	test_mob.universal_speak = FALSE
	TEST_ASSERT_EQUAL(test_mob.get_default_language(), known, "A mob that lost universal speak did not fall back to its init_language.")

/// Carbons override get_default_language(), so a human that loses a default granted through universal speak must fall back too.
/datum/unit_test/languages/human_default_language_falls_back_when_unspeakable/start()
	var/mob/living/carbon/human/test_human = allocate(/mob/living/carbon/human)

	var/datum/language/outside = null
	for (var/language_name in all_languages)
		var/datum/language/candidate = all_languages[language_name]
		if ((candidate.flags & RESTRICTED) || (candidate in test_human.languages))
			continue
		outside = candidate
		break

	TEST_ASSERT_NOTNULL(outside, "every non-restricted language is already in the test human's languages list")

	var/datum/language/original = test_human.get_default_language()

	test_human.universal_speak = TRUE
	test_human.set_default_language(outside)
	TEST_ASSERT_EQUAL(test_human.default_language, outside, "A human with universal speak could not pick [outside.name] as their default language.")

	test_human.universal_speak = FALSE
	var/datum/language/fallback = test_human.get_default_language()
	TEST_ASSERT(test_human.can_speak_lang(fallback), "a human that lost universal speak fell back to a language they cannot speak")
	TEST_ASSERT_EQUAL(fallback, original, "A human that lost universal speak did not fall back to their original default language.")

#define TEST_SPEECH_MESSAGE "hello there friend"

// A listener that understands the speech, with no need to compose its own line,
// reads it as it was said.
/datum/unit_test/languages/understood_speech_is_untouched/start()
	var/mob/living/listener = allocate(/mob/living)
	var/datum/language/language = get_test_language()
	TEST_ASSERT_NOTNULL(language, "no non-restricted language to test with")
	var/datum/speech/speech = new_test_speech(listener, language)

	var/datum/speech/prepared = listener.prepare_heard_speech(speech, TRUE)
	if (prepared != speech)
		allocated += prepared
	TEST_ASSERT_EQUAL(prepared.message, TEST_SPEECH_MESSAGE, "A listener who understands the language did not get the speech as it was said.")
	TEST_ASSERT_EQUAL(speech.message, TEST_SPEECH_MESSAGE, "Preparing speech for a listener who understands it changed the original speech.")

// force_compose (AI hrefs) still needs the filtered copy, but it keeps the text
// readable; the original speech is left untouched.
/datum/unit_test/languages/force_compose_filters_a_copy/start()
	var/mob/living/listener = allocate(/mob/living)
	var/datum/language/language = get_test_language()
	TEST_ASSERT_NOTNULL(language, "no non-restricted language to test with")
	listener.force_compose = TRUE
	var/datum/speech/speech = new_test_speech(listener, language)

	var/datum/speech/prepared = listener.prepare_heard_speech(speech, TRUE)
	TEST_ASSERT(prepared != speech, "force_compose filtered the shared speech instead of a copy")
	allocated += prepared
	TEST_ASSERT_EQUAL(prepared.message, capitalize(TEST_SPEECH_MESSAGE), "The filtered copy is not the readable, capitalised message.")
	TEST_ASSERT_EQUAL(speech.message, TEST_SPEECH_MESSAGE, "Filtering a copy changed the original speech.")

// A listener that does not understand the language reads one garbled copy, and
// the original speech stays intact for everybody else.
/datum/unit_test/languages/foreign_speech_is_garbled_in_a_copy/start()
	var/mob/living/listener = allocate(/mob/living)
	var/datum/language/language = get_test_language()
	TEST_ASSERT_NOTNULL(language, "no non-restricted language to test with")
	var/datum/speech/speech = new_test_speech(listener, language)

	var/datum/speech/prepared = listener.prepare_heard_speech(speech, FALSE)
	TEST_ASSERT(prepared != speech, "foreign speech was garbled in the shared speech instead of a copy")
	allocated += prepared
	TEST_ASSERT(prepared.message != TEST_SPEECH_MESSAGE, "a listener who does not understand the language read it as it was said")
	TEST_ASSERT_EQUAL(speech.message, TEST_SPEECH_MESSAGE, "Garbling a copy changed the original speech.")
	check_chat_line_shows(listener, prepared)

// Language-less speech a listener understands is never copied; one it does not
// understand is stars()-garbled in a copy, once, for both chat and runechat.
/datum/unit_test/languages/languageless_speech_is_garbled_in_a_copy/start()
	var/mob/living/listener = allocate(/mob/living)
	var/datum/speech/speech = new_test_speech(listener, null)

	var/datum/speech/understood = listener.prepare_heard_speech(speech, TRUE)
	if (understood != speech)
		allocated += understood
	TEST_ASSERT_EQUAL(understood.message, TEST_SPEECH_MESSAGE, "A listener who understands language-less speech did not get it as it was said.")

	var/datum/speech/prepared = listener.prepare_heard_speech(speech, FALSE)
	TEST_ASSERT(prepared != speech, "language-less speech was garbled in the shared speech instead of a copy")
	allocated += prepared
	TEST_ASSERT(prepared.message != TEST_SPEECH_MESSAGE, "a listener who does not understand language-less speech read it as it was said")
	TEST_ASSERT_EQUAL(speech.message, TEST_SPEECH_MESSAGE, "Garbling a copy changed the original speech.")
	check_chat_line_shows(listener, prepared)

// The chat line rendered from a prepared copy carries exactly the text runechat
// shows, so the two never disagree.
/datum/unit_test/languages/proc/check_chat_line_shows(var/mob/living/listener, var/datum/speech/prepared)
	var/rendered = listener.render_speech(prepared, TRUE)
	if (!findtext(rendered, html_encode(prepared.message)))
		TEST_FAIL("chat line \"[rendered]\" does not contain the runechat text \"[prepared.message]\"")

/datum/unit_test/languages/proc/get_test_language()
	for (var/language_name in all_languages)
		var/datum/language/candidate = all_languages[language_name]
		if (!(candidate.flags & RESTRICTED))
			return candidate
	return null

/datum/unit_test/languages/proc/new_test_speech(var/atom/movable/speaker, var/datum/language/language)
	var/datum/speech/speech = allocate(/datum/speech)
	speech.speaker = speaker
	speech.message = TEST_SPEECH_MESSAGE
	speech.language = language
	return speech

#undef TEST_SPEECH_MESSAGE

// A transplanted brain brings its own languages, and the new body's are gone.
/datum/unit_test/languages/brain_transplant
	abstract_type = /datum/unit_test/languages/brain_transplant

/datum/unit_test/languages/brain_transplant/proc/take_brain(mob/living/carbon/human/patient, mob/living/carbon/human/surgeon)
	var/obj/item/organ/internal/brain/brain = patient.remove_internal_organ(surgeon, patient.internal_organs_by_name["brain"], patient.get_organ(LIMB_HEAD))
	allocated += brain
	return brain

// Opens an MMI by hand, which makes a new brain out of the one inside.
/datum/unit_test/languages/brain_transplant/proc/spill_mmi(obj/item/device/mmi/mmi, mob/living/carbon/human/surgeon)
	mmi.locked = FALSE
	mmi.attack_self(surgeon)
	var/obj/item/organ/internal/brain/brain = locate() in surgeon.loc
	allocated += brain
	return brain

/datum/unit_test/languages/brain_transplant/proc/check_languages(mob/living/carbon/human/body, list/expected, datum/language/expected_default)
	for(var/datum/language/L in body.languages | expected)
		if(L in expected)
			TEST_ASSERT(body.can_speak_lang(L), "the [body.species.name] body cannot speak [L.name]")
		else
			TEST_FAIL("the [body.species.name] body speaks [L.name], which its brain never knew")
	TEST_ASSERT_EQUAL(body.get_default_language(), expected_default, "The [body.species.name] body has the wrong default language.")

/datum/unit_test/languages/brain_transplant/two_bodies_swap/start()
	var/mob/living/carbon/human/surgeon = allocate(/mob/living/carbon/human)
	var/mob/living/carbon/human/vox = allocate(/mob/living/carbon/human, null, "Vox")
	var/mob/living/carbon/human/human = allocate(/mob/living/carbon/human, null, "Human")
	human.add_language(LANGUAGE_GUTTER)
	human.default_language = all_languages[LANGUAGE_GUTTER]
	var/list/vox_languages = vox.languages.Copy()
	var/list/human_languages = human.languages.Copy()

	var/obj/item/organ/internal/brain/vox_brain = take_brain(vox, surgeon)
	var/obj/item/organ/internal/brain/human_brain = take_brain(human, surgeon)
	vox_brain.replaced(human)
	human_brain.replaced(vox)
	check_languages(human, vox_languages, all_languages[LANGUAGE_GALACTIC_COMMON])
	check_languages(vox, human_languages, all_languages[LANGUAGE_GUTTER])

// Vox raiders don't know Galactic Common, which a human body speaks by default.
/datum/unit_test/languages/brain_transplant/without_common_through_mmi/start()
	var/mob/living/carbon/human/surgeon = allocate(/mob/living/carbon/human)
	var/mob/living/carbon/human/raider = allocate(/mob/living/carbon/human, null, "Vox")
	var/mob/living/carbon/human/human = allocate(/mob/living/carbon/human, null, "Human")
	raider.remove_language(LANGUAGE_GALACTIC_COMMON)
	raider.default_language = all_languages[LANGUAGE_VOX]

	take_brain(human, surgeon)
	// What inserting a brain into an MMI does, once it found a client in the brain
	var/obj/item/organ/internal/brain/brain = take_brain(raider, surgeon)
	var/obj/item/device/mmi/mmi = allocate(/obj/item/device/mmi)
	mmi.brainmob = brain.brainmob
	brain.brainmob = null
	mmi.brainmob.forceMove(mmi)
	mmi.brainmob.container = mmi

	brain = spill_mmi(mmi, surgeon)
	brain.replaced(human)
	check_languages(human, list(all_languages[LANGUAGE_VOX]), all_languages[LANGUAGE_VOX])

// A cyborg made into another cyborg leaves a brain that knows no languages. The body it goes in keeps its own.
/datum/unit_test/languages/brain_transplant/cyborg_languages_stay_behind/start()
	var/mob/living/carbon/human/surgeon = allocate(/mob/living/carbon/human)
	var/mob/living/carbon/human/human = allocate(/mob/living/carbon/human, null, "Human")
	var/list/human_languages = human.languages.Copy()
	var/mob/living/silicon/robot/first_robot = allocate(/mob/living/silicon/robot)
	var/mob/living/silicon/robot/robot = first_robot.Robotize(skipnaming = TRUE)
	allocated += robot

	take_brain(human, surgeon)
	var/obj/item/organ/internal/brain/brain = spill_mmi(robot.mmi, surgeon)
	brain.replaced(human)
	check_languages(human, human_languages, all_languages[LANGUAGE_GALACTIC_COMMON])

// Borging takes the role away, and the language with it.
/datum/unit_test/languages/brain_transplant/cult_language_lost_on_borging
	var/role_type = /datum/role/cultist

/datum/unit_test/languages/brain_transplant/cult_language_lost_on_borging/legacy
	role_type = /datum/role/legacy_cultist

/datum/unit_test/languages/brain_transplant/cult_language_lost_on_borging/start()
	var/mob/living/carbon/human/cultist = allocate(/mob/living/carbon/human)
	cultist.mind = new /datum/mind("languages_unit_test") // Not allocate()d: minds must never be deleted
	cultist.mind.current = cultist
	new role_type(cultist.mind)
	cultist.add_language(LANGUAGE_CULT)

	var/mob/living/silicon/robot/robot = cultist.Robotize(skipnaming = TRUE)
	allocated += robot
	TEST_ASSERT_EQUAL(length(robot.mind.antag_roles), 0, "Borging did not remove the cultist's role.")
	TEST_ASSERT(!(all_languages[LANGUAGE_CULT] in robot.mmi.brainmob.languages), "a borged cultist's brain still knows Cult")
	TEST_ASSERT(all_languages[LANGUAGE_GALACTIC_COMMON] in robot.mmi.brainmob.languages, "a borged cultist's brain forgot Galactic Common")

/datum/unit_test/languages/brain_transplant/proc/make_vox_raider()
	var/mob/living/carbon/human/raider = allocate(/mob/living/carbon/human, null, "Vox")
	raider.remove_language(LANGUAGE_GALACTIC_COMMON)
	raider.default_language = all_languages[LANGUAGE_VOX]
	raider.mind = new /datum/mind("languages_unit_test") // Not allocate()d: minds must never be deleted
	raider.mind.current = raider
	return raider

// A silicon built around an MMI remembers what the brain knew, for when it gets a body again.
/datum/unit_test/languages/brain_transplant/hand_built_silicon
	abstract_type = /datum/unit_test/languages/brain_transplant/hand_built_silicon

/datum/unit_test/languages/brain_transplant/hand_built_silicon/proc/build(obj/item/device/mmi/mmi, mob/living/carbon/human/roboticist)
	return

/datum/unit_test/languages/brain_transplant/hand_built_silicon/start()
	var/mob/living/carbon/human/roboticist = allocate(/mob/living/carbon/human)
	var/mob/living/carbon/human/raider = make_vox_raider()
	var/datum/mind/raider_mind = raider.mind
	var/obj/item/device/mmi/mmi = allocate(/obj/item/device/mmi)
	mmi.transfer_identity(raider)
	raider_mind.transfer_to(mmi.brainmob)
	var/mob/living/carbon/brain/brainmob = mmi.brainmob
	brainmob.key = "languages_unit_test" // Building refuses a brain without a player
	build(mmi, roboticist)
	brainmob.key = null

	var/mob/living/silicon/silicon = raider_mind.current
	allocated += silicon // Made by the construction
	TEST_ASSERT(issilicon(silicon), "the raider's brain was not made into a silicon, but is in [silicon]")
	var/mob/living/carbon/human/body = silicon.Humanize("Human")
	allocated += body // Made by the transformation
	check_languages(body, list(all_languages[LANGUAGE_VOX], all_languages[LANGUAGE_HUMAN], all_languages[LANGUAGE_GALACTIC_COMMON]), all_languages[LANGUAGE_GALACTIC_COMMON])

/datum/unit_test/languages/brain_transplant/hand_built_silicon/cyborg/build(obj/item/device/mmi/mmi, mob/living/carbon/human/roboticist)
	var/obj/item/robot_parts/robot_suit/frame = allocate(/obj/item/robot_parts/robot_suit)
	frame.l_arm = new(frame)
	frame.r_arm = new(frame)
	frame.l_leg = new(frame)
	frame.r_leg = new(frame)
	frame.head = new(frame)
	frame.chest = new(frame)
	frame.chest.cell = new(frame.chest)
	roboticist.put_in_hands(mmi)
	frame.attackby(mmi, roboticist)

/datum/unit_test/languages/brain_transplant/hand_built_silicon/mommi/build(obj/item/device/mmi/mmi, mob/living/carbon/human/roboticist)
	for(var/part in mmi.mommi_assembly_parts)
		for(var/i in 1 to mmi.mommi_assembly_parts[part])
			new part(mmi)
	mmi.attackby(allocate(/obj/item/tool/screwdriver), roboticist)

// What finishing an AI core with a brain in it does
/datum/unit_test/languages/brain_transplant/hand_built_silicon/ai/build(obj/item/device/mmi/mmi, mob/living/carbon/human/roboticist)
	var/mob/living/silicon/ai/ai = new(roboticist.loc, null, mmi)
	ai_list -= ai // Deleting an AI leaves it in the list
	sleep(2) // It writes to its mind's memory a moment after it is made

// A cyborg made into another one gets a new MMI, whose brain knows what the player did and not what the machine does.
/datum/unit_test/languages/brain_transplant/cyborg_made_into_mommi
	var/result_type = /mob/living/silicon/robot/mommi

/datum/unit_test/languages/brain_transplant/cyborg_made_into_mommi/proc/transform(mob/living/silicon/robot/robot)
	return robot.MoMMIfy(skipnaming = TRUE)

/datum/unit_test/languages/brain_transplant/cyborg_made_into_mommi/another_cyborg
	result_type = /mob/living/silicon/robot

/datum/unit_test/languages/brain_transplant/cyborg_made_into_mommi/another_cyborg/transform(mob/living/silicon/robot/robot)
	return robot.Robotize(skipnaming = TRUE)

/datum/unit_test/languages/brain_transplant/cyborg_made_into_mommi/start()
	var/mob/living/carbon/human/surgeon = allocate(/mob/living/carbon/human)
	var/mob/living/carbon/human/human = allocate(/mob/living/carbon/human, null, "Human")
	var/mob/living/carbon/human/raider = make_vox_raider()
	var/mob/living/silicon/robot/first_robot = raider.Robotize(skipnaming = TRUE)
	allocated += first_robot // Made by the transformation
	var/mob/living/silicon/robot/robot = transform(first_robot)
	allocated += robot // Made by the transformation
	TEST_ASSERT(istype(robot, result_type), "the cyborg was not made into another one")

	take_brain(human, surgeon)
	var/obj/item/organ/internal/brain/brain = spill_mmi(robot.mmi, surgeon)
	brain.replaced(human)
	check_languages(human, list(all_languages[LANGUAGE_VOX]), all_languages[LANGUAGE_VOX])
