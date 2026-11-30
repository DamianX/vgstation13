#define IRC_FLAG_GENERAL "nudges"
#define IRC_FLAG_ADMINHELP "ahelps"

/proc/send2irc(var/flag, var/msg)
	set waitfor = FALSE
	if(config.use_irc_bot)
		// msg is often player-written (adminhelps, prayers), so every value goes through escape_shell_arg.
		var/a=" --key=[escape_shell_arg(config.comms_password)]"
		a += " --id=[escape_shell_arg(config.irc_bot_server_id)]"
		a += " --channel=[escape_shell_arg(flag)]"
		if(config.irc_bot_host)
			a+=" --host=[escape_shell_arg(config.irc_bot_host)]"
		if(config.irc_bot_port)
			a+=" --port=[escape_shell_arg(config.irc_bot_port)]"
		ext_python("ircbot_message.py", "[a] [escape_shell_arg(msg)]")

/proc/send2mainirc(var/msg)
	send2irc(IRC_FLAG_GENERAL,msg)

/proc/send2adminirc(var/msg)
	send2irc(IRC_FLAG_ADMINHELP,msg)
