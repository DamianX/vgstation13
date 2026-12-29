// The Vox trade probe's machine can only sell items, so the animals its crates hold must be sold in holders
/datum/unit_test/trade_probe_animals/start()
	// Fill the probe with nothing but one crate of two hamsters, and leave the round's own trade stock as it was
	var/list/round_merch = SStrade.all_trade_merch
	var/list/round_stuff = cloudnine_stuff
	var/datum/trade_product/cloudnine/crate = new
	crate.maxunits = INFINITY
	SStrade.all_trade_merch = list(crate)
	cloudnine_stuff = list(/mob/living/simple_animal/hamster, /mob/living/simple_animal/hamster)
	var/obj/machinery/vending/sale/trader/probe/probe = allocate(/obj/machinery/vending/sale/trader/probe)
	SStrade.all_trade_merch = round_merch
	cloudnine_stuff = round_stuff

	TEST_ASSERT_EQUAL(probe.product_records.len, 1, "Products the probe sells")
	var/datum/data/vending_product/product = probe.product_records[1]
	TEST_ASSERT_EQUAL(product.product_name, "colossal hamster", "Name of the product")
	TEST_ASSERT_EQUAL(product.amount, 2, "Hamsters for sale")
	TEST_ASSERT(product.price > 0, "The hamsters are free")

	for(var/sold = 1 to 2)
		probe.vend(product, null)
		sleep(probe.vend_delay + 1)
		for(var/obj/item/weapon/holder/animal/holder in probe.loc)
			holder.process() // Lets the animal out on the floor
		var/hamsters = 0
		for(var/mob/living/simple_animal/hamster/hamster in probe.loc)
			if(hamster.isDead())
				TEST_FAIL("The probe sold a dead hamster.")
			hamsters++
		TEST_ASSERT_EQUAL(hamsters, sold, "Hamsters let out after buying [sold]")
	TEST_ASSERT_EQUAL(product.amount, 0, "Hamsters still for sale once both were sold")
