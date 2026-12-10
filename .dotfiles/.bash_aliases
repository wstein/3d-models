# whr.bash - aliases of the whr dev container for interactive bash. shipped by whr-init into <whr-repo>/config/ and copied to
# ~/.bash_aliases by whr-up; edit it there; whr-config update brings new versions. ~/.bashrc loads it for interactive shells only (never in the shells of the agents).
alias ll='ls -lah'
alias la='ls -A'
# lsd replaces ll la lt when installed (interactive only; ls, cat and find stay; ls is never mapped to lsd, scripts parse its output)
if command -v lsd >/dev/null 2>&1; then
	alias ll='lsd -lAh' la='lsd -A' lt='lsd --tree'
fi
alias g=git
alias gs='git status -sb'
alias gd='git diff'
# same meanings as the fish git abbreviations (plugin-git: gd gl gco gca)
alias gl='git pull'
alias gco='git checkout'
alias gca='git commit -v -a'
cdw() { # cdw [NAME]: workspace root ($WHR_WORKSPACE, set by whr-up); NAME = first worktree (.worktrees/*NAME*), else subfolder (*NAME*)
	[ -n "${WHR_WORKSPACE:-}" ] || { echo "cdw: WHR_WORKSPACE is not set (run whr-up again)" >&2; return 1; }
	[ $# -gt 0 ] || { cd "$WHR_WORKSPACE"; return; }
	local m
	for m in "$WHR_WORKSPACE"/.worktrees/*"$1"*/ "$WHR_WORKSPACE"/*"$1"*/; do
		[ -d "$m" ] && { cd "$m"; return; }
	done
	echo "cdw: no match for $1" >&2
	return 1
}
cdr() { local top; top=$(git rev-parse --show-toplevel 2>/dev/null) || { echo "cdr: not in a git repository" >&2; return 1; }; cd "$top"; }
alias c=claude
alias cx=codex
alias cb='cargo build'
alias ct='cargo test'

# GH_TOKEN: same order as tools/bin/whr-gh-token (keep in step): gh-token.$WHR_WORKSPACE_NAME, gh-token from the read-only secrets mount
# /run/whr-secrets, else gh-host-token (gh=host); nothing when ~/.config/whr/gh-off exists (gh explicitly off). Files are never copied or printed.
if [ -z "${GH_TOKEN:-}" ] && [ ! -e "$HOME/.config/whr/gh-off" ]; then
	_t=""
	for _f in "gh-token.${WHR_WORKSPACE_NAME:-}" gh-token; do
		[ "$_f" != gh-token. ] && [ -s "/run/whr-secrets/$_f" ] || continue
		_t=$(tr -d '\r\n' <"/run/whr-secrets/$_f"); [ -z "$_t" ] || break
	done
	[ -n "$_t" ] || { [ ! -r "$HOME/.config/whr/gh-host-token" ] || _t=$(tr -d '\r\n' <"$HOME/.config/whr/gh-host-token"); }
	[ -z "$_t" ] || export GH_TOKEN=$_t
	unset _t _f
fi
# the other agents: whr-up --auth lists them in ~/.config/whr/auth-tokens; the values come from the secrets mount (never copied; nothing is printed)
if [ -r "$HOME/.config/whr/auth-tokens" ]; then
	while IFS= read -r _a; do
		case "$_a" in
		claude) _f=claude-token _v=CLAUDE_CODE_OAUTH_TOKEN ;;
		codex) _f=codex-api-key _v=OPENAI_API_KEY ;;
		agy) _f=agy-key _v=GEMINI_API_KEY ;;
		*) continue ;;
		esac
		[ -r "/run/whr-secrets/$_f" ] && export "$_v=$(tr -d '\r\n' <"/run/whr-secrets/$_f")"
	done <"$HOME/.config/whr/auth-tokens"
	unset _a _f _v
fi

# editor: helix when installed, otherwise nano (git follows EDITOR)
if command -v hx >/dev/null 2>&1; then export EDITOR=hx VISUAL=hx; else export EDITOR=nano VISUAL=nano; fi
# ripgrep has no default config path
export RIPGREP_CONFIG_PATH="$HOME/.config/ripgrep/ripgreprc"
# bat (config in ~/.config/bat/config); cat stays cat
command -v bat >/dev/null 2>&1 && alias b=bat

# starship prompt (interactive bash only, when installed; config ~/.config/starship.toml)
if command -v starship >/dev/null 2>&1; then
	eval "$(starship init bash)"
fi

# fastfetch greeting: interactive LOGIN shells on a terminal (whr-shell --bash = bash -l), once, when installed. Shells without login (nested, exec bash),
# the shells of the agents, output into a pipe (editors probe the environment with bash -lic) and CI stay quiet; a nested login shell (bash -l,
# reload-shell) greets again. Off with WHR_NO_FASTFETCH set (not 0 or empty) or the file ~/.config/whr/no-fastfetch. No message when fastfetch is missing or fails.
case $- in
*i*)
	if shopt -q login_shell && [ -t 1 ] && [ -z "${CI:-}" ] && [ "${WHR_NO_FASTFETCH:-0}" = 0 ] && [ ! -e "$HOME/.config/whr/no-fastfetch" ] && command -v fastfetch >/dev/null 2>&1; then
		_ff=(fastfetch)
		[ ! -f "$HOME/.config/fastfetch/config.jsonc" ] || _ff+=(--config "$HOME/.config/fastfetch/config.jsonc")
		! command -v timeout >/dev/null 2>&1 || _ff=(timeout -k 0.1s 6s "${_ff[@]}")
		# the shell module of fastfetch names the parent process (timeout), so the shell is handed over
		WHR_GREET_SHELL="bash ${BASH_VERSION%%(*}" "${_ff[@]}" 2>/dev/null || true
		unset _ff
	fi
	;;
esac

# small helpers of the owner (bash counterparts of conf.d/aliases.fish)
alias reload-shell='exec bash -l'
alias cmx='chmod +x'
xcurl() { curl --include --location --silent --show-error "$@" | bat --plain; }
alias qscp='scp -o UserKnownHostsFile=/dev/null -o StrictHostKeyChecking=off'
alias qssh='ssh -o UserKnownHostsFile=/dev/null -o StrictHostKeyChecking=off'
alias qssh-copy-id='ssh-copy-id -o UserKnownHostsFile=/dev/null -o StrictHostKeyChecking=off -o PreferredAuthentications=keyboard-interactive'
alias qpscp='scp -o UserKnownHostsFile=/dev/null -o StrictHostKeyChecking=off -o PreferredAuthentications=keyboard-interactive'
alias qpssh='ssh -o UserKnownHostsFile=/dev/null -o StrictHostKeyChecking=off -o PreferredAuthentications=keyboard-interactive'
