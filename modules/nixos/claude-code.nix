{ ... }:

{
  # Managed settings: highest precedence, can't be overridden by user or project settings.
  environment.etc."claude-code/managed-settings.json".text = builtins.toJSON {
    permissions.deny = [
      "Read(~/.ssh/**)"
      "Read(~/.claude/.credentials.json)"
      "Read(~/.claude.json)"
      "Read(**/.env)"
      "Read(**/.env.*)"
      "Bash(rm -rf /:*)"
      "Bash(rm -rf ~:*)"
      # Nix commands can run outside the sandbox, and --option can change
      # what they're allowed to do
      "Bash(nix * --option*)"
    ];
    # The Read() rules above only cover Claude's file tool; the sandbox gets
    # them too, but on Linux a leading ** matches nothing there, so shell
    # commands like cat could still read .env files. Wildcards work after
    # the first directory, hence /home/**
    sandbox.filesystem.denyRead = [
      "/home/**/.env"
      "/home/**/.env.*"
    ];
  };
}
