local mainMonitor = "desc:AOC Q27G3G3R3 QOWPAJA000746"

local function after(ms, fn)
	hl.timer(fn, { timeout = ms, type = "oneshot" })
end

local function spawn(cmd, opts)
	opts = opts or {}

	local function run()
		hl.exec_cmd(cmd, opts.rules)
	end

	if opts.delay then
		after(opts.delay, run)
	else
		run()
	end
end

hl.on("hyprland.start", function()
	spawn("hyprpaper", { delay = 1000 })
	spawn("mpv --no-terminal --no-video --volume=0 ~/.config/hypr/startup.mp3")
	spawn("mpv --no-terminal --no-video ~/.config/hypr/startup.mp3", { delay = 1500 })
	spawn("unlock-secrets", { delay = 1500 })
	spawn("protonvpn-app", { delay = 3000 })
	spawn("sh -c 'until [ -e ~/.config/sops-nix/secrets/github_ssh_key ]; do sleep 1; done; emacs --daemon'")

	after(5000, function()
		hl.dispatch(hl.dsp.focus({ monitor = mainMonitor }))
	end)
end)
