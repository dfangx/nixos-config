{ ... }:
{
  imports = [
    ./nfs.nix
    # ./auth.nix
    # ./borg.nix
    ./cups.nix
    ./nginx.nix
    ./samba.nix
    ./blocky.nix
    ./immich.nix
    ./monica.nix
    ./restic.nix
    ./pihole.nix
    ./radicale.nix
    ./etebase.nix
    ./grafana.nix
    ./unbound.nix
    ./hydroxide.nix
    ./navidrome.nix
    ./nextcloud.nix
    ./wireguard.nix
    # ./firefly-iii.nix
    ./vaultwarden.nix
    ./keycloak.nix
    ./authentik.nix
    ./homepage.nix
    ./glances.nix
    ./baikal.nix
    ./jellyfin.nix
    ./ftp.nix
  ];
}
