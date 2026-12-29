// Pass the pumpkin, and the pumpkin itself once its victim passes it on, only work on somebody alive.

/datum/unit_test/pumpkin_head
	abstract_type = /datum/unit_test/pumpkin_head

/datum/unit_test/pumpkin_head/proc/make_human(dx, dead = FALSE, lying = FALSE)
	var/mob/living/carbon/human/H = allocate(/mob/living/carbon/human, get_test_turf(dx, 0))
	if(dead)
		H.death()
	if(lying)
		H.resting = TRUE
		H.update_canmove()
	return H

/datum/unit_test/pumpkin_head/proc/cast_at(atom/target)
	var/mob/living/carbon/human/caster = make_human(0)
	caster.see_invisible = SEE_INVISIBLE_OBSERVER // To see blob overminds and ghosts
	var/spell/targeted/pumpkin_head/S = new
	S.spell_flags &= ~NEEDSCLOTHES
	caster.add_spell(S)
	usr = caster
	S.perform(caster)
	S.channeled_spell(target)
	usr = null
	return S

/datum/unit_test/pumpkin_head/spell_on_living/start()
	for(var/lying in list(FALSE, TRUE))
		var/mob/living/carbon/human/victim = make_human(1, lying = lying)
		var/spell/S = cast_at(victim)
		TEST_ASSERT(victim.find_held_item_by_type(/obj/item/weapon/carnivorous_pumpkin), "The victim (lying: [lying]) wasn't given a pumpkin.")
		TEST_ASSERT(S.charge_counter < S.charge_cooldown_max, "The spell wasn't used up by a victim (lying: [lying]).")

/datum/unit_test/pumpkin_head/spell_refused/start()
	var/list/targets = list(
		make_human(1, dead = TRUE),
		allocate(/mob/camera/blob, get_test_turf(1, 0)),
		get_test_turf(1, 0),
	)
	for(var/atom/target in targets)
		var/spell/S = cast_at(target)
		if(locate(/obj/item/weapon/carnivorous_pumpkin) in target)
			TEST_FAIL("[target.type] was given a pumpkin.")
		if(S.charge_counter < S.charge_cooldown_max || !S.currently_channeled)
			TEST_FAIL("[target.type] used up the spell.")

/datum/unit_test/pumpkin_head/pass_on/start()
	var/mob/living/carbon/human/holder = make_human(0)
	var/obj/item/weapon/carnivorous_pumpkin/pumpkin = allocate(/obj/item/weapon/carnivorous_pumpkin)
	holder.put_in_hands(pumpkin)

	var/mob/living/carbon/human/corpse = make_human(1, dead = TRUE)
	corpse.attackby(pumpkin, holder)
	TEST_ASSERT(holder.is_holding_item(pumpkin), "The pumpkin was passed on to a corpse.")

	var/mob/living/carbon/human/victim = make_human(1, lying = TRUE)
	victim.attackby(pumpkin, holder)
	TEST_ASSERT(victim.is_holding_item(pumpkin), "The pumpkin wasn't passed on to somebody lying down.")
