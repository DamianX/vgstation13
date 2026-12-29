/datum/unit_test/ghost_follow
	abstract_type = /datum/unit_test/ghost_follow
	var/mob/dead/observer/ghost
	var/turf/ghost_turf
	var/mob/living/carbon/human/target

/datum/unit_test/ghost_follow/start()
	ghost_turf = get_test_turf(0, 0)
	ghost = allocate(/mob/dead/observer)
	ghost.forceMove(ghost_turf)
	target = allocate(/mob/living/carbon/human, get_test_turf(3, 0))

/datum/unit_test/ghost_follow/proc/click_follow_link()
	usr = ghost
	SSmob.Topic("", list("follow" = "\ref[target]"))

/// The follow link of an old message, from a mob that was deleted or turned into another one since.
/datum/unit_test/ghost_follow/old_message/start()
	..()
	click_follow_link()
	TEST_ASSERT_EQUAL(ghost.locked_to, target, "the link did not follow a mob that is there")
	ghost.unlock_from()
	ghost.forceMove(ghost_turf)

	target.forceMove(null)
	click_follow_link()
	TEST_ASSERT_EQUAL(ghost.loc, ghost_turf, "the ghost followed a mob into nullspace")
	TEST_ASSERT_NULL(ghost.locked_to, "the ghost is haunting a mob in nullspace")

	qdel(target)
	click_follow_link()
	TEST_ASSERT_EQUAL(ghost.loc, ghost_turf, "the ghost followed a deleted mob")
	TEST_ASSERT_NULL(ghost.locked_to, "the ghost is haunting a deleted mob")

/// The mob goes to nullspace while the ghost is following it.
/datum/unit_test/ghost_follow/target_vanishes/start()
	..()
	var/turf/target_turf = target.loc
	ghost.manual_follow(target)
	target.forceMove(null)
	target.forceMove(ghost_turf)
	sleep(world.tick_lag) // The ghost stops following in a spawn
	TEST_ASSERT_EQUAL(ghost.locked_to, target, "the ghost stopped following a mob that came straight back")
	TEST_ASSERT_EQUAL(ghost.loc, ghost_turf, "the ghost did not go where the mob came back")

	target.forceMove(target_turf)
	target.forceMove(null)
	sleep(world.tick_lag)
	TEST_ASSERT_EQUAL(ghost.loc, target_turf, "the ghost did not stay where the mob vanished")
	TEST_ASSERT_NULL(ghost.locked_to, "the ghost is still following a mob in nullspace")

/// A transmogrified mob goes to nullspace just before it is deleted, whichever of its forms goes first.
/datum/unit_test/ghost_follow/transmogrified/start()
	..()
	var/turf/target_turf = target.loc
	var/mob/new_form = target.transmogrify(/mob/living/simple_animal/corgi)
	ghost.manual_follow(new_form)
	new_form.transmogrify()
	TEST_ASSERT_EQUAL(ghost.loc, target_turf, "the ghost did not stay where the new form was")

	ghost.manual_follow(target)
	target.transmogrify(/mob/living/simple_animal/corgi)
	qdel(target)
	TEST_ASSERT(!ghost.gcDestroyed, "the ghost was deleted along with the original")
	TEST_ASSERT_EQUAL(ghost.loc, target_turf, "the ghost did not stay where the original was")

/// Admins can teleport to a thing that is gone, as a ghost or in a body.
/datum/unit_test/ghost_follow/admin_teleport/start()
	..()
	var/turf/target_turf = target.loc
	var/obj/item/gone = allocate(/obj/item/tool/wrench)
	qdel(gone)
	ghost.teleport_to(gone)
	TEST_ASSERT_EQUAL(ghost.loc, ghost_turf, "a ghost teleported to a deleted item")
	target.teleport_to(gone)
	TEST_ASSERT_EQUAL(target.loc, target_turf, "a human teleported to a deleted item")
	target.teleport_to(ghost)
	TEST_ASSERT_EQUAL(target.loc, ghost_turf, "a human did not teleport to a ghost")
