# bash completion for towel
#
# Enable by sourcing this file from your ~/.bashrc:
#   [ -f "$HOME/.local/share/towel/completions/towel.bash" ] && \
#       source "$HOME/.local/share/towel/completions/towel.bash"

_towel() {
	local cur cword words
	COMPREPLY=()
	cur="${COMP_WORDS[COMP_CWORD]}"
	cword=$COMP_CWORD
	words=("${COMP_WORDS[@]}")

	local commands="create enter exec export install remove update"

	# Locate the subcommand: first non-option word after "towel".
	local i subcmd="" sub_index=-1
	for ((i = 1; i < cword; i++)); do
		case "${words[i]}" in
		-*) ;;
		*)
			subcmd="${words[i]}"
			sub_index=$i
			break
			;;
		esac
	done

	# No subcommand yet: complete commands and top-level options.
	if [ -z "$subcmd" ]; then
		mapfile -t COMPREPLY < <(compgen -W "$commands -h --help -v --version" -- "$cur")
		return 0
	fi

	local opts=""
	case "$subcmd" in
	update)
		opts="--check --apply --no-auto-check --auto-check -y --yes --quiet -h --help"
		;;
	install)
		opts="-y --yes"
		;;
	remove)
		opts="-y --yes -h --help"
		;;
	exec)
		# The first token after "exec" is the command to run in the container.
		if [ "$cword" -eq $((sub_index + 1)) ]; then
			mapfile -t COMPREPLY < <(compgen -c -- "$cur")
		fi
		return 0
		;;
	export | create | enter)
		opts=""
		;;
	esac

	# Offer flags only when the user is typing one; package names are left to
	# default completion to avoid slow container/dnf queries.
	if [[ "$cur" == -* ]]; then
		mapfile -t COMPREPLY < <(compgen -W "$opts" -- "$cur")
	fi
	return 0
}

complete -F _towel towel
