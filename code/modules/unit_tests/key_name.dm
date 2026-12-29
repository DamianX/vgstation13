// The wizard's apprentice has an apostrophe in its id, which cut the tooltip on (A) short and showed the tag as text in the special tab.
/datum/unit_test/key_name_antag_tooltip/start()
	var/mob/living/carbon/human/player = allocate(/mob/living/carbon/human)
	player.mind = new /datum/mind("key_name_unit_test") // Not allocate()d: minds must never be deleted
	player.mind.current = player
	new /datum/role/wizard_master(player.mind)
	new /datum/role/wizard_apprentice(player.mind)

	var/regex/tooltip = regex(@"<span title='([^']*)'>\(A\)</span>$")
	var/name = key_name(player)
	TEST_ASSERT(tooltip.Find(name), "The antag tooltip is not a well-formed tag: [html_encode(name)]")
	TEST_ASSERT_EQUAL(html_decode(tooltip.group[1]), "[WIZAPP_MASTER] and [WIZAPP]", "The antag tooltip does not list the player's roles.")
