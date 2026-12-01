{ config, lib, pkgs, pkgs-unstable, repo, ... }:

let
	# `rebuild`: pull, `nh os switch`, then commit and push local changes. Script in scripts/rebuild.sh.
	rebuild = pkgs.writeShellApplication {
		name = "rebuild";
		excludeShellChecks = [ "SC2001"];
		runtimeInputs = [ pkgs.git config.programs.nh.package ];
		runtimeEnv.REPO = repo;
		text = builtins.readFile ../scripts/rebuild.sh;
	};

	# Neovim 0.12 from unstable. Plugins are installed by vim.pack (dots/nvim/lua/plugins.lua);
	# only nvim-treesitter and its compiled parsers come from Nix, so nothing needs a C compiler.
	neovim = pkgs-unstable.wrapNeovimUnstable pkgs-unstable.neovim-unwrapped {
		wrapRc = false;
		plugins = with pkgs-unstable.vimPlugins; [
			(nvim-treesitter.withPlugins (p: with p; [ haskell nix lua bash markdown markdown_inline vim vimdoc query ]))
		];
	};
in
{
	programs.zsh.enable = true;
	programs.zsh.shellAliases = {
		vim = "nvim";
		ls = "eza --group-directories-first";
		ll = "eza -l --git --group-directories-first";
		la = "eza -la --git --group-directories-first";
		lt = "eza --tree --level=2 --git-ignore";
	};

	# `z <part of a path>` jumps to the best match from visited folders; `zi` picks one with fzf.
	programs.zoxide.enable = true;

	# Rebuild with `nh os switch` from anywhere.
	programs.nh = {
		enable = true;
		flake = repo;
		# Weekly cleanup of old generations; keeps the last 3 and anything from the past 14 days.
		clean = {
			enable = true;
			dates = "weekly";
			extraArgs = "--keep-since 14d --keep 3";
		};
	};

	# Git identity for commits made on the NixOS machines (e.g. by `rebuild`). Written to /etc/gitconfig.
	programs.git = {
		enable = true;
		config.user = {
			name = "James Grafton";
			email = "jgrafton@posteo.net";
		};
	};

	# Link ~/.vimrc and ~/.config/nvim straight to the repo, so edits apply without a rebuild.
	home-manager.users.james = { config, ... }: {
		home.file.".vimrc".source = config.lib.file.mkOutOfStoreSymlink "${repo}/dots/vim/vimrc";
		xdg.configFile."nvim".source = config.lib.file.mkOutOfStoreSymlink "${repo}/dots/nvim";
	};

	# ssh-agent per login; the first ssh/git use asks for the key passphrase, later ones reuse it.
	programs.ssh.startAgent = true;
	programs.ssh.extraConfig = ''
		AddKeysToAgent yes
	'';

	environment.systemPackages = with pkgs; [
		vim
		neovim # config in dots/nvim, plugins in the let above
		ripgrep # live grep in neovim
		fd # file picker in neovim
		# Haskell fallback toolchain; a project's nix develop / direnv shell takes precedence on PATH
		ghc
		cabal-install
		haskell-language-server
		hlint
		nix-output-monitor
		rsync
		pciutils
		usbutils
		claude-code
		rebuild
		htop
		eza
		fzf
		zip
		unzip
	];
}
