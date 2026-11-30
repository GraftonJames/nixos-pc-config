{ config, lib, pkgs, ... }:

{
	environment.systemPackages = with pkgs; [
		firefox
		tor-browser
		discord
		stremio
		calibre # e-book library and reader
		foot # $term in dots/sway/config; CPU-rendered, no GPU needed
		qmk # QMK CLI for building and flashing the Corne's firmware
		dos2unix # qmk doctor requires it
	];

	# udev rules so the Corne can be flashed in bootloader mode without sudo.
	hardware.keyboard.qmk.enable = true;
}
