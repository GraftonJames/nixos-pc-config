{ config, lib, pkgs, repo, ... }:

let
	# Discord 1.0.171 no longer loads the modules nixpkgs stages in ~/.config/discord/<version>/modules
	# ("Cannot find module 'discord_desktop_core'"). It only uses local modules when build_info.json
	# sets disableUpdater, and then loads them from localModulesRoot: point that at the store copy.
	# Drop this once nixpkgs fixes the package.
	discord = pkgs.discord.override {
		unwrappedDiscord = pkgs.discord.unwrappedDiscord.overrideAttrs (old: {
			nativeBuildInputs = (old.nativeBuildInputs or [ ]) ++ [ pkgs.jq ];
			postInstall = (old.postInstall or "") + ''
				info=$out/opt/Discord/resources/build_info.json
				jq --arg root "$out/opt/Discord/modules" '. + { disableUpdater: true, localModulesRoot: $root }' "$info" > info.tmp
				mv info.tmp "$info"
			'';
		});
	};
in
{
	environment.systemPackages = with pkgs; [
		firefox
		tor-browser
		discord
		stremio-linux-shell
		calibre # e-book library and reader
		foot # $term in dots/sway/config; CPU-rendered, no GPU needed
		qmk # QMK CLI for building and flashing the Corne's firmware
		dos2unix # qmk doctor requires it
	];

	# udev rules so the Corne can be flashed in bootloader mode without sudo.
	hardware.keyboard.qmk.enable = true;

	# Corne keymap lives in dots/qmk as a QMK userspace (qmk.json + keyboards/crkbd/keymaps/james).
	# ~/qmk_userspace links straight to the repo, so new Configurator exports apply without a rebuild;
	# QMK_USERSPACE points `qmk compile/flash` at it. Build: qmk flash -kb crkbd/r2g -km james
	environment.sessionVariables.QMK_USERSPACE = "/home/james/qmk_userspace";
	home-manager.users.james = { config, ... }: {
		home.file."qmk_userspace".source = config.lib.file.mkOutOfStoreSymlink "${repo}/dots/qmk";
	};
}
