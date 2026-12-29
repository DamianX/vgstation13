/datum/unit_test/challenger_reward
	abstract_type = /datum/unit_test/challenger_reward
	var/mob/living/carbon/human/killer
	var/mob/living/carbon/human/victim
	var/obj/item/device/pda/killer_pda
	var/obj/item/device/pda/victim_pda
	var/datum/objective/target/assassinate/kill_objective
	var/list/kill_objectives = list()
	var/list/test_minds = list()

// Two challengers who hunt each other, each with 20 telecrystals in an uplink PDA on the floor.
/datum/unit_test/challenger_reward/proc/set_up_challengers()
	killer = allocate(/mob/living/carbon/human)
	victim = allocate(/mob/living/carbon/human)
	killer_pda = make_challenger(killer)
	victim_pda = make_challenger(victim)
	kill_objective = give_target(killer, victim)
	give_target(victim, killer)

/datum/unit_test/challenger_reward/proc/make_challenger(mob/living/carbon/human/H)
	H.mind = new /datum/mind("challenger")
	H.mind.current = H
	ticker.minds += H.mind
	test_minds += H.mind
	var/obj/item/device/pda/uplink_pda = allocate(/obj/item/device/pda, H)
	var/datum/role/traitor/challenger/role = allocate(/datum/role/traitor/challenger, H.mind, null, null, TRUE)
	role.equip_traitor(H, 20)
	uplink_pda.forceMove(run_loc_bottom_left)
	return uplink_pda

/datum/unit_test/challenger_reward/proc/give_target(mob/living/hunter, mob/living/prey)
	var/datum/role/traitor/challenger/role = hunter.mind.GetRole(CHALLENGER)
	var/datum/objective/target/assassinate/objective = new(null, FALSE)
	objective.set_target(prey.mind, TRUE)
	role.AppendObjective(objective)
	kill_objectives += objective
	return objective

/datum/unit_test/challenger_reward/proc/check_telecrystals(killer_expected, victim_expected)
	var/datum/component/uplink/killer_uplink = killer_pda.get_component(/datum/component/uplink)
	var/datum/component/uplink/victim_uplink = victim_pda.get_component(/datum/component/uplink)
	TEST_ASSERT_EQUAL(killer_uplink.telecrystals, killer_expected, "Wrong amount of telecrystals in the killer's uplink.")
	TEST_ASSERT_EQUAL(victim_uplink.telecrystals, victim_expected, "Wrong amount of telecrystals in the victim's uplink.")

/datum/unit_test/challenger_reward/Destroy()
	assassination_objectives -= kill_objectives
	ticker.minds -= test_minds
	return ..()

/datum/unit_test/challenger_reward/own_uplink/start()
	set_up_challengers()
	killer_pda.forceMove(killer)
	kill_objective.SyndicateCertification()
	check_telecrystals(40, 0)

// The victim's uplink is found first here, but it's drained, so the reward must not go into it.
/datum/unit_test/challenger_reward/own_and_victims_uplink/start()
	set_up_challengers()
	victim_pda.forceMove(killer)
	killer_pda.forceMove(killer)
	TEST_ASSERT_EQUAL(killer.mind.find_syndicate_uplink(), killer_pda.get_component(/datum/component/uplink), "The killer's own uplink wasn't preferred over the victim's.")
	kill_objective.SyndicateCertification()
	check_telecrystals(40, 0)

// Uplinks looted from other challengers are passed over, and one that isn't anyone's still gets the reward.
/datum/unit_test/challenger_reward/looted_uplinks_and_implant/start()
	set_up_challengers()
	var/mob/living/carbon/human/earlier_victim = allocate(/mob/living/carbon/human)
	var/obj/item/device/pda/earlier_victim_pda = make_challenger(earlier_victim)
	victim_pda.forceMove(killer)
	earlier_victim_pda.forceMove(killer)
	TEST_ASSERT_NULL(killer.mind.find_syndicate_uplink(skip_others_uplinks = TRUE), "Another challenger's uplink was picked for the reward.")
	var/obj/item/weapon/implant/uplink/implant = allocate(/obj/item/weapon/implant/uplink, killer)
	kill_objective.SyndicateCertification()
	check_telecrystals(20, 0)
	var/datum/component/uplink/implant_uplink = implant.get_component(/datum/component/uplink)
	var/datum/component/uplink/earlier_victim_uplink = earlier_victim_pda.get_component(/datum/component/uplink)
	TEST_ASSERT_EQUAL(implant_uplink.telecrystals, 30, "Wrong amount of telecrystals in the killer's uplink implant.")
	TEST_ASSERT_EQUAL(earlier_victim_uplink.telecrystals, 20, "Wrong amount of telecrystals in the earlier victim's uplink.")
