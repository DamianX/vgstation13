// Machines that move what's on their turf must leave a container's contents alone when they are inside one
/datum/unit_test/tunneled_machines
	abstract_type = /datum/unit_test/tunneled_machines
	var/obj/item/weapon/subspacetunneler/complete/tunneler

/datum/unit_test/tunneled_machines/proc/check_parts(culprit)
	TEST_ASSERT(tunneler.loaded_crystal?.loc == tunneler && tunneler.loaded_matter_bin?.loc == tunneler, "[culprit] took the subspace tunneler's own parts.")

// A tunneler that's deleted with something in it spawns that on a nearby turf, maybe outside the test area
/datum/unit_test/tunneled_machines/delete_allocated()
	tunneler?.stored_items.Cut()
	..()

/datum/unit_test/tunneled_machines/morgue/start()
	check_tray(/obj/structure/morgue)

/datum/unit_test/tunneled_machines/crematorium/start()
	check_tray(/obj/structure/crematorium)

/datum/unit_test/tunneled_machines/proc/check_tray(holder_type)
	var/mob/living/carbon/human/user = allocate(/mob/living/carbon/human)
	tunneler = allocate(/obj/item/weapon/subspacetunneler/complete)
	var/obj/structure/holder = allocate(holder_type, get_test_turf(3, 3))
	holder.dir = EAST
	holder.attack_hand(user)
	var/obj/structure/tray = holder:connected
	allocated += tray // a deleted crematorium leaves its tray behind
	TEST_ASSERT_EQUAL(tray?.loc, get_test_turf(4, 3), "\The [holder] didn't open.")

	tunneler.receive(tray, user)
	TEST_ASSERT_EQUAL(tray.loc, tunneler, "The tunneler didn't take the tray.")
	holder.attack_hand(user)
	check_parts(holder)
	tray.attack_hand(user)
	check_parts(tray)
	TEST_ASSERT_EQUAL(holder:connected, tray, "\The [holder] lost its tray while it was in the tunneler.")

	tunneler.send(get_test_turf(4, 3), user)
	TEST_ASSERT_EQUAL(tray.loc, get_test_turf(4, 3), "The tunneler didn't put the tray back.")
	var/mob/living/carbon/human/body = allocate(/mob/living/carbon/human, tray.loc)
	holder.attack_hand(user)
	TEST_ASSERT_EQUAL(body.loc, holder, "\The [holder] didn't take in the body after its tray was put back.")
	holder.attack_hand(user)
	TEST_ASSERT_EQUAL(body.loc, get_test_turf(4, 3), "\The [holder] didn't let the body out.")

	qdel(holder:connected)
	TEST_ASSERT_NULL(holder:connected, "\The [holder] still has a deleted tray.")

/datum/unit_test/tunneled_machines/conveyor/start()
	var/mob/living/carbon/human/user = allocate(/mob/living/carbon/human)
	tunneler = allocate(/obj/item/weapon/subspacetunneler/complete)
	var/obj/machinery/conveyor/belt = allocate(/obj/machinery/conveyor, get_test_turf(3, 3), EAST)
	var/obj/item/weapon/pen/pen = allocate(/obj/item/weapon/pen, belt.loc)
	run_belt(belt)
	TEST_ASSERT_EQUAL(pen.loc, get_test_turf(4, 3), "The conveyor didn't move the pen.")
	tunneler.receive(belt, user)
	TEST_ASSERT_EQUAL(belt.loc, tunneler, "The tunneler didn't take the conveyor.")
	run_belt(belt)
	check_parts(belt)

	tunneler.send(get_test_turf(3, 3), user)
	TEST_ASSERT_EQUAL(belt.loc, get_test_turf(3, 3), "The tunneler didn't put the conveyor back.")
	pen.forceMove(belt.loc)
	run_belt(belt)
	TEST_ASSERT_EQUAL(pen.loc, get_test_turf(4, 3), "The conveyor didn't move the pen after it was put back.")

/datum/unit_test/tunneled_machines/conveyor/proc/run_belt(obj/machinery/conveyor/belt)
	belt.stat = 0
	belt.operating = 1
	belt.movedir = EAST
	belt.process()
	sleep(2) // process() moves things after a tick
