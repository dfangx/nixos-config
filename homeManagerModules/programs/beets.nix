{ config, pkgs, lib, ... }:
let
  beetPackage = pkgs.beets.overrideAttrs (
    newAttrs: oldAttrs: {
      passthru = lib.recursiveUpdate oldAttrs.passthru {
        chroma.enable = true;
        replaygain.enable = true;
        edit.enable = true;
        unimported.enable = true;
        duplicates.enable = true;
        fetchart.enable = true;
        embedart.enable = true;
        lastgenre.enable = true;
        mbsync.enable = true;
        info.enable = true;
        musicbrainz.enable = true;
        spotify.enable = true;
      };
    }
  );
in
{
  options.beets.enable = lib.mkEnableOption "Enable beets";
  config = lib.mkIf config.beets.enable {
    programs.beets = {
      enable = true;
      package = beetPackage;
      settings = {
        threaded = "yes";
        directory = config.xdg.userDirs.music;
        library = "${config.xdg.userDirs.music}/.beets.db";
        plugins = "chroma replaygain edit unimported duplicates embedart fetchart lastgenre mbsync info spotify musicbrainz";
        chroma = {
          auto = "yes";
        };
        replaygain = {
          backend = "ffmpeg";
          # r128_targetlevel = 89;
          threads = 16;
        };
        unimported.ignore_subdirectories = "tmp";
        lastgenre = {
          count = 3;
          source = "track";
        };
      };
    };
  };
}
