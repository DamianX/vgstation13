// Tests that make sure items have valid sprites.
// If this test fails then you broke some sprite. Shame on you

/datum/unit_test/icons
	abstract_type = /datum/unit_test/icons

/datum/unit_test/icons/food/start()
	// basically every food item except those who have a special icon handling. We don't test those
	var/types = subtypesof(/obj/item/weapon/reagent_containers/food/snacks) - typesof(/obj/item/weapon/reagent_containers/food/snacks/multispawner)
	types -= typesof(/obj/item/weapon/reagent_containers/food/snacks/customizable)
	types -= /obj/item/weapon/reagent_containers/food/snacks/sliceable
	types -= /obj/item/weapon/reagent_containers/food/snacks/sliceable/pizza
	types -= /obj/item/weapon/reagent_containers/food/snacks/snackbar/nutriment
	types -= /obj/item/weapon/reagent_containers/food/snacks/sushi
	types -= /obj/item/weapon/reagent_containers/food/snacks/meat/animal/grue //because of meat recoloring
	for(var/type in types)
		var/obj/item/weapon/reagent_containers/food/snacks/food = allocate(type)
		if(!has_icon(food.icon, food.icon_state))
			TEST_FAIL("FAILED FOR [type] :: \"[food.name]\" with icon state: \"[food.icon_state]\"")
		qdel(food) // Thousands of them: don't keep them all until the test ends

/datum/unit_test/icons/seeds/start()
	// basically every seed packet
	var/types = subtypesof(/obj/item/seeds)
	for(var/type in types)
		var/obj/item/seeds/seed = allocate(type)
		if(!has_icon(seed.icon, seed.icon_state))
			TEST_FAIL("FAILED FOR [type] :: \"[seed.name]\" with icon: \"[seed.icon]\" and icon_state: \"[seed.icon_state]\"")
		qdel(seed)

// A photo asks for each sprite in the direction its atom faces, so a wrong count leaves the atom out of the photo
/datum/unit_test/icons/direction_count/start()
	TEST_ASSERT_EQUAL(get_icon_dir_count('icons/obj/computer.dmi', "arcade0"), 1, "still sprite with 1 direction")
	TEST_ASSERT_EQUAL(get_icon_dir_count('icons/obj/computer.dmi', "arcade"), 1, "animated sprite with 1 direction")
	TEST_ASSERT_EQUAL(get_icon_dir_count('icons/effects/32x32.dmi', "white"), 4, "still sprite with 4 directions")
	TEST_ASSERT_EQUAL(get_icon_dir_count('icons/effects/96x96.dmi', "smoke"), 4, "large animated sprite with 4 directions")
	TEST_ASSERT_EQUAL(get_icon_dir_count('icons/mob/blob/blob_64x64.dmi', "connect"), 8, "large sprite with 8 directions")

/datum/unit_test/icons/photo_of_turned_machine/start()
	var/obj/item/device/camera/camera = allocate(/obj/item/device/camera)
	camera.photo_size = 1
	var/turf/machine_turf = get_test_centre()
	var/obj/machinery/computer/arcade/machine = allocate(/obj/machinery/computer/arcade, machine_turf)
	machine.icon_state = "arcade"
	var/icon/sprite = icon(machine.icon, machine.icon_state, SOUTH, 1, 0)
	for(var/direction in cardinal)
		machine.dir = direction
		var/icon/photo = camera.camera_get_icon_deluxe(list(machine_turf), machine_turf)
		TEST_ASSERT_EQUAL(photo.GetPixel(16, 16), sprite.GetPixel(16, 16), "photo of an arcade machine facing [dir2text(direction)]")
