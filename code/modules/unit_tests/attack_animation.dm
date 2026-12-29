/// The item of an attack animation has to end on its target, whatever the size and offset of the target's icon.
/datum/unit_test/attack_animation/start()
	// Offsets relative to the target, which already move with its own pixel_x and pixel_y
	check(/mob/living/carbon/human, 0, 0)
	check(/mob/living/simple_animal/hostile/alien/queen/large, 16, 0) // 64x64, centred sideways only
	check(/mob/living/simple_animal/hostile/clown/wizard, 0, 0) // 64x64, but drawn in the lower left corner
	check(/obj/structure/shuttle/engine/propulsion/horizon/large_engine, 16, 16) // 64x64, takes up 2x2 tiles

	// A new blob acts on everything on its tile and counts towards the round's statistics
	var/old_total = blob_tiles_grown_total
	var/obj/effect/blob/blob = allocate(/obj/effect/blob, get_test_turf(4, 4))
	blob_tiles_grown_total = old_total
	check_offset(blob, 16, 16) // 64x64, centred on its tile

	var/mob/living/carbon/human/moved = allocate(/mob/living/carbon/human)
	moved.pixel_x = 8
	moved.pixel_y = -6
	check_offset(moved, 0, 0)

/datum/unit_test/attack_animation/proc/check(target_type, x, y)
	check_offset(allocate(target_type), x, y)

/datum/unit_test/attack_animation/proc/check_offset(atom/target, x, y)
	var/list/end = target.attack_animation_offset()
	if(end[1] != x || end[2] != y)
		TEST_FAIL("The item ends at [end[1]],[end[2]] on [target.type] instead of [x],[y].")
