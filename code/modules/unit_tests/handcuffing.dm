// Things that cuff people refuse, like handcuffs do, whoever hasn't got both hands
/datum/unit_test/handcuffing
	abstract_type = /datum/unit_test/handcuffing

/datum/unit_test/handcuffing/proc/make_human(list/missing)
	var/mob/living/carbon/human/H = allocate(/mob/living/carbon/human, get_test_centre())
	for(var/limb in missing)
		lose_limb(H, limb)
	return H

/datum/unit_test/handcuffing/proc/lose_limb(mob/living/carbon/human/H, limb)
	var/datum/organ/external/organ = H.organs_by_name[limb]
	organ.droplimb(TRUE, TRUE, FALSE, FALSE)

/datum/unit_test/handcuffing/proc/make_bot(type)
	var/obj/machinery/bot/bot = allocate(type, get_step(get_test_centre(), WEST))
	bot.on = FALSE // Only move when the test says so
	bot.emagged = TRUE // Cuffs in two seconds rather than six
	return bot

/datum/unit_test/handcuffing/bots/start()
	for(var/bot_type in list(/obj/machinery/bot/secbot, /obj/machinery/bot/ed209))
		check_arrest(bot_type, "nothing", list(), TRUE)
		check_arrest(bot_type, "both arms", list(LIMB_LEFT_ARM, LIMB_RIGHT_ARM), FALSE)
		check_arrest(bot_type, "one arm", list(LIMB_LEFT_ARM), FALSE)
		check_arrest(bot_type, "both hands", list(LIMB_LEFT_HAND, LIMB_RIGHT_HAND), FALSE)
		check_arm_lost(bot_type)

/datum/unit_test/handcuffing/bots/proc/check_arrest(bot_type, description, list/missing, can_cuff)
	var/mob/living/carbon/human/H = make_human(missing)
	var/obj/machinery/bot/bot = make_bot(bot_type)
	bot.target = H
	bot.process_bot()
	TEST_ASSERT(H.isStunned(), "[bot_type] didn't stun someone missing [description].")
	TEST_ASSERT_EQUAL(bot.can_path(), !can_cuff, "[bot_type] is[can_cuff ? "n't" : ""] cuffing someone missing [description].")
	if(can_cuff)
		sleep(2.5 SECONDS)
		TEST_ASSERT_NOTNULL(H.handcuffed, "[bot_type] didn't cuff someone missing [description].")
	qdel(bot)
	qdel(H)

/datum/unit_test/handcuffing/bots/proc/check_arm_lost(bot_type)
	var/mob/living/carbon/human/H = make_human()
	var/obj/machinery/bot/bot = make_bot(bot_type)
	bot.target = H
	bot.process_bot()
	lose_limb(H, LIMB_LEFT_ARM)
	sleep(2.5 SECONDS)
	TEST_ASSERT_NULL(H.handcuffed, "[bot_type] cuffed someone who lost an arm meanwhile.")
	TEST_ASSERT(bot.can_path(), "[bot_type] is stuck after its target lost an arm.")
	qdel(bot)
	qdel(H)

// An ED-209 standing on someone it can't cuff arrests them again, rather than raising the alert over and over
/datum/unit_test/handcuffing/ed209_same_tile/start()
	var/mob/living/carbon/human/H = make_human(list(LIMB_LEFT_ARM, LIMB_RIGHT_ARM))
	var/obj/machinery/bot/ed209/bot = make_bot(/obj/machinery/bot/ed209)
	bot.forceMove(H.loc)
	bot.process_bot()
	TEST_ASSERT(H.name in bot.old_targets, "The ED-209 didn't arrest the person on its tile.")

/datum/unit_test/handcuffing/mutual/start()
	var/mob/living/carbon/human/officer = make_human()
	var/mob/living/carbon/human/first = make_human()
	var/mob/living/carbon/human/second = make_human(list(LIMB_LEFT_ARM))
	var/obj/item/weapon/handcuffs/cuffs = allocate(/obj/item/weapon/handcuffs)
	officer.put_in_hands(cuffs)
	cuffs.apply_mutual_cuffs(first, second, officer)
	TEST_ASSERT_NULL(first.mutual_handcuffed_to, "Someone was cuffed to a person with one arm.")
	TEST_ASSERT(officer.is_holding_item(cuffs), "The handcuffs left the officer's hands.")
