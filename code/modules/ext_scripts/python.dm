// RCE prevention: turns arbitrary text into exactly one argument of a shell() command.
// Whatever arg contains, none of it may end up read as shell syntax or as a second argument.
/proc/escape_shell_arg(var/arg)
	arg = "[arg]"
	// A line break would end the command line early.
	arg = replacetext(arg, "\n", " ")
	arg = replacetext(arg, ascii2text(13), " ")
	if(world.system_type == MS_WINDOWS)
		// On Windows shell() starts the program directly, without cmd.exe, so the only parser
		// to satisfy is the program's own: text in double quotes is one argument.
		// Double quotes inside it are swapped for single quotes rather than escaped. That keeps
		// the argument in one piece under cmd.exe's quoting rules as well, should a command
		// ever be routed through it (cmd.exe cannot escape a quote inside a quoted string).
		var/static/regex/trailing_backslashes = regex(@"(\\+)$")
		arg = replacetext(arg, "\"", "'")
		arg = trailing_backslashes.Replace(arg, "$1$1") // or they would escape the closing quote
		arg = "\"[arg]\""
	else
		// Nothing is special inside single quotes for /bin/sh, not even a backslash.
		// A single quote is written by closing the string, adding \' and reopening it.
		arg = replacetext(arg, "'", @"'\''")
		arg = "'[arg]'"
	return arg

/proc/ext_python(var/script, var/arguments, var/scriptsprefix = 1, var/log_command=0)
	if(scriptsprefix)
		script = "scripts/" + script

	if(world.system_type == MS_WINDOWS)
		script = replacetext(script, "/", "\\")

	var/command = config.python_path + " " + script + " " + arguments
	if(log_command)
		testing(command)
	return shell(command)
