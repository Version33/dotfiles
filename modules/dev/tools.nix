{ self, ... }:
{
  flake.modules.nixos.dev-tools =
    { pkgs, ... }:
    {
      environment.systemPackages = [
        self.packages.${pkgs.stdenv.hostPlatform.system}.godot
      ]
      ++ (with pkgs; [
        # Agents
        omp # oh-my-pi agent CLI
        # WORKAROUND(python-doc-build): python3.doc fails to build — see WORKAROUNDS.md
        (removeAttrs python3 [ "doc" ]) # omp's `eval` py kernel needs a bare interpreter on PATH
        claude-code

        # Compilers & build tools
        comma
        mold
        gcc
        clang
        lld
        lldb
        musl
        upx

        # Language servers
        markdown-oxide
      ]);
    };
}
