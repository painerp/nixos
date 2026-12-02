let
  nix-master = "ssh-ed25519 AAAAC3NzaC1lZDI1NTE5AAAAINeMjHcHigAw7K5OAemN4vu3vFEwKfHZ5HCVXfpSmKbk";
  users = [ nix-master ];

  fpi = "ssh-ed25519 AAAAC3NzaC1lZDI1NTE5AAAAIK8dY2H07Px6Dh64JT7YANAWFgbFpu1KDJhwPv216Rsr";
  jbx = "ssh-ed25519 AAAAC3NzaC1lZDI1NTE5AAAAIPwNnBrvLYanuWqr1PUEI97pmsXCTDPdcp/N8+ozYkZn";
  sex = "ssh-ed25519 AAAAC3NzaC1lZDI1NTE5AAAAILo/lgKIJDIW3iRLAjkBfSKsa9y5l3wJLB21X7MCssay";
  log = "ssh-ed25519 AAAAC3NzaC1lZDI1NTE5AAAAIC2TuNrV3HTsPpPg2f3ziB2Iug4rqOvvi078DsBe/5GP";
  run = "ssh-ed25519 AAAAC3NzaC1lZDI1NTE5AAAAIDukRN3AKfGtGhjagYmCu3U8rr0Mh/FywyJDA2GN8iPE";
  inf = "ssh-ed25519 AAAAC3NzaC1lZDI1NTE5AAAAID+uAHS+HxLB0UnSoi64GYFO4KE9ypNdiL0AR6+R5sKN";
  gra = "ssh-ed25519 AAAAC3NzaC1lZDI1NTE5AAAAINBDDnSDmPNDQemH321BQZSxBESYZRE6mzXEJCTtdxtJ";
  gam = "ssh-ed25519 AAAAC3NzaC1lZDI1NTE5AAAAIEbkOe5w4Tj2hEkG2HdL4UqbwC7kVmS7Z4IsMgQvUcQD";
  cit = "ssh-ed25519 AAAAC3NzaC1lZDI1NTE5AAAAIL9kVFMfWDbqbzfFaOnEHSlofWUKZAJUATkHN+nlUK/X";
  arr = "ssh-ed25519 AAAAC3NzaC1lZDI1NTE5AAAAIGF1rLbYjyiGRfdPHKxmuiTd650+Iy0VR2/qM5T06PAv";

  kronos = "ssh-ed25519 AAAAC3NzaC1lZDI1NTE5AAAAIMzWDG01ypPUCmsrLBhr8xFMiIPeAcz51l5urH3itjMc";
  dionysus = "ssh-ed25519 AAAAC3NzaC1lZDI1NTE5AAAAICXwKn5oP1LcWZY0iXwHRqaKbAHadyrLkAKRJgCYAklU";
  artemis = "ssh-ed25519 AAAAC3NzaC1lZDI1NTE5AAAAIIYTIFFl8OW824+BS94juW4b9PAt5ZvYYJzUm11njeBI";
  demeter = "ssh-ed25519 AAAAC3NzaC1lZDI1NTE5AAAAIM3rWgNK9oXQ8BavFG7HfGBZNPeereDeBJc8hrfEqduF";
  systems = [
    fpi
    jbx
    log
    run
    inf
    gam
    cit
    gra
    arr
  ];
  main_systems = [
    kronos
    dionysus
    artemis
    demeter
  ];
  external_systems = [
    sex
  ];
in
{
  # containers
  "containers/traefik.env.age".publicKeys = users ++ systems ++ external_systems;
  "containers/watchtower.env.age".publicKeys = users ++ systems ++ external_systems;

  "pkgs/upload-file.age".publicKeys = users ++ main_systems;

  "extras/smtp.age".publicKeys = users ++ systems ++ external_systems ++ main_systems;
  "extras/docker-config.json.age".publicKeys = users ++ [
    fpi
    inf
    arr
    sex
    run
  ];

  "jbx/wifi.age".publicKeys = users ++ [ jbx ];

  "fpi/wifi.age".publicKeys = users ++ [ fpi ];
  "fpi/yt2atv.env.age".publicKeys = users ++ [ fpi ];

  "ext/authentik.env.age".publicKeys = users ++ external_systems;
  "ext/authentik-pg.env.age".publicKeys = users ++ external_systems;
  "ext/bachelor.env.age".publicKeys = users ++ external_systems;
  "ext/bachelor-pg.env.age".publicKeys = users ++ external_systems;
  "ext/nuxt-pages.env.age".publicKeys = users ++ external_systems;
  "ext/nuxt-pages-pma.env.age".publicKeys = users ++ external_systems;
  "ext/nuxt-pages-mysql.env.age".publicKeys = users ++ external_systems;
  "ext/nuxt-pages-g2g.env.age".publicKeys = users ++ external_systems;
  "ext/nuxt-pages-metrics.env.age".publicKeys = users ++ external_systems;
  "ext/open-webui.env.age".publicKeys = users ++ external_systems;
  "ext/teamspeak.env.age".publicKeys = users ++ external_systems;

  "inf/authentik-proxy.env.age".publicKeys = users ++ [ inf ];
  "inf/agentmemory.env.age".publicKeys = users ++ main_systems ++ [ inf ];
  "inf/agentmemory-provider.env.age".publicKeys = users ++ [ inf ];
  "inf/jellystat.env.age".publicKeys = users ++ [ inf ];
  "inf/jellystat-pg.env.age".publicKeys = users ++ [ inf ];
  "inf/linkwarden.env.age".publicKeys = users ++ [ inf ];
  "inf/linkwarden-pg.env.age".publicKeys = users ++ [ inf ];
  "inf/unknown.env.age".publicKeys = users ++ [ inf ];
  "inf/unknown-mysql.env.age".publicKeys = users ++ [ inf ];
  "inf/unknown-pma.env.age".publicKeys = users ++ [ inf ];
  "inf/dawarich.env.age".publicKeys = users ++ [ inf ];
  "inf/dawarich-pg.env.age".publicKeys = users ++ [ inf ];

  "cit/git-pw.age".publicKeys = users ++ [ cit ];
  "cit/attic.env.age".publicKeys = users ++ [ cit ];
  "cit/authentik.env.age".publicKeys = users ++ [ cit ];
  "cit/authentik-pg.env.age".publicKeys = users ++ [ cit ];
  "cit/gluetun.env.age".publicKeys = users ++ [ cit ];
  "cit/peanut.env.age".publicKeys = users ++ [ cit ];
  "cit/paperless.env.age".publicKeys = users ++ [ cit ];
  "cit/paperless-pg.env.age".publicKeys = users ++ [ cit ];
  "cit/vaultwarden.env.age".publicKeys = users ++ [ cit ];
  "cit/mailflow.env.age".publicKeys = users ++ [ cit ];
  "cit/mailflow-pg.env.age".publicKeys = users ++ [ cit ];

  "gra/authentik-proxy.env.age".publicKeys = users ++ [ gra ];
  "gra/immich.env.age".publicKeys = users ++ [ gra ];
  "gra/immich-pg.env.age".publicKeys = users ++ [ gra ];
  "gra/jellyfin-exporter.env.age".publicKeys = users ++ [ gra ];

  "gam/palworld.env.age".publicKeys = users ++ [ gam ];
  "gam/minecraft.env.age".publicKeys = users ++ [ gam ];

  "arr/authentik-proxy.env.age".publicKeys = users ++ [ arr ];
  "arr/gluetun.env.age".publicKeys = users ++ [ arr ];
  "arr/rndlm.env.age".publicKeys = users ++ [ arr ];

  "run/forgejo-runner.yml.age".publicKeys = users ++ [ run ];
  "run/renovate.env.age".publicKeys = users ++ [ run ];

  "log/authentik-proxy.env.age".publicKeys = users ++ [ log ];
  "log/grafana.env.age".publicKeys = users ++ [ log ];
  "log/s3.env.age".publicKeys = users ++ [ log ];

  "dionysus/dionysus-pw.age".publicKeys = users ++ [ dionysus ];

  "kronos/kronos-pw.age".publicKeys = users ++ [ kronos ];

  "artemis/artemis-pw.age".publicKeys = users ++ [ artemis ];

  "demeter/demeter-pw.age".publicKeys = users ++ [ demeter ];

  "dev/deepseek-api-key.age".publicKeys = users ++ [
    artemis
    dionysus
  ];
  "dev/workmode-credentials.age".publicKeys = users ++ [
    artemis
    dionysus
  ];
  "dev/workmode-mailflow-token.age".publicKeys = users ++ [
    artemis
    dionysus
  ];
  "dev/ssh-config.age".publicKeys = users ++ [
    artemis
    dionysus
  ];
}
