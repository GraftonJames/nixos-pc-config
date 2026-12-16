{ config, lib, pkgs, repo, ... }:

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
