{ pkgs, ... }:
{
  fonts.packages =
    with pkgs;
    [ comic-mono ]
    ++ [
      pkgs.nerd-fonts.ubuntu-mono
      pkgs.nerd-fonts.inconsolata
    ]
    #++ builtins.filter lib.attrsets.isDerivation (builtins.attrValues pkgs.nerd-fonts)
    ++ [
      corefonts
      ipafont
    ];
}
