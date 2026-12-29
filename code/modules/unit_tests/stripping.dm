// Pickpocket's gloves speed up their wearer's stripping, not stripping done to them
/datum/unit_test/pickpocket_strip_speed/start()
	var/mob/living/carbon/human/gloved = allocate(/mob/living/carbon/human)
	var/mob/living/carbon/human/bare = allocate(/mob/living/carbon/human)
	gloved.equip_to_slot(allocate(/obj/item/clothing/gloves/black/thief), slot_gloves)

	var/fast = time_to_take_hat(gloved, bare)
	var/normal = time_to_take_hat(bare, gloved)
	TEST_ASSERT(fast < HUMAN_STRIP_DELAY * 0.75, "Stripping someone while wearing pickpocket's gloves took [fast] ds.")
	TEST_ASSERT(normal > HUMAN_STRIP_DELAY * 0.75, "Stripping someone who wears pickpocket's gloves took [normal] ds.")

/datum/unit_test/pickpocket_strip_speed/proc/time_to_take_hat(mob/living/thief, mob/living/victim)
	var/obj/item/hat = allocate(/obj/item/clothing/head/soft)
	victim.equip_to_slot(hat, slot_head)
	usr = thief
	. = world.time
	victim.Topic("", list("item" = "[slot_head]"))
	. = world.time - .
	TEST_ASSERT(hat.loc != victim, "The hat wasn't stripped.")
