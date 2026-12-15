# Global instructions

## Missing tools on this machine

This is my NixOS laptop. Programs are installed declaratively through
`/home/etheryen/dotfiles/configuration.nix`, not ad hoc.

If a tool call fails because something is unavailable here (command not found,
missing binary, missing agent tool or MCP server):

1. Pause the work immediately. Do not substitute another tool, use
   `nix-shell -p` / `nix run`, or otherwise work around it.
2. Tell me exactly what is missing and what you needed it for.
3. Ask me to add it, preferably with the correct nixpkgs attribute name
   (verify with `nix search nixpkgs <name>` if unsure) under
   `environment.systemPackages` in `configuration.nix`, then reload with
   `sudo nixos-rebuild switch`. For an opencode tool/MCP/config gap, say what
   to add to the opencode config instead.
4. Stop and wait. Continue only after I tell you to.
