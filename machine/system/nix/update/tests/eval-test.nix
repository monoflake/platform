{
  flake,
  pointerKey,
  nixKey,
}:
let
  inherit (flake.inputs.nixpkgs) lib;
  options = {
    bucket = "fixture";
    at = "13:00";
    pointerPublicKey = pointerKey;
    nixPublicKey = nixKey;
    credentialsFile = "/run/secrets/systems-credentials";
    endpointFile = "/run/secrets/systems-endpoint";
  };
  configured =
    system: update: extra:
    (lib.nixosSystem {
      modules = [
        flake.nixosModules.machine
        ../../../template/configuration.nix
        {
          nixpkgs.hostPlatform = system;
          machine.update = {
            enable = true;
          }
          // update;
          nixpkgs.overlays = [
            (_: previous: {
              writeTextFile =
                args:
                if args.name == "nix.conf" then
                  builtins.toFile args.name (builtins.unsafeDiscardStringContext args.text)
                else
                  previous.writeTextFile args;
              writeText =
                name: text:
                if name == "system-update-credentials.conf" || name == "machine-update.json" then
                  builtins.toFile name (builtins.unsafeDiscardStringContext text)
                else
                  previous.writeText name text;
            })
          ];
        }
        extra
      ];
    }).config;
  rejected = c: lib.any (a: !a.assertion && lib.hasPrefix "machine.update." a.message) c.assertions;
  check =
    system:
    let
      c = configured system options { machine.upgrade.flake = "fixture"; };
      disabled = configured system { enable = false; } { };
      package = c.machine.update.package;
      checkPackage = lib.findFirst (
        p: p.name == "machine-update-check"
      ) null c.environment.systemPackages;
      scriptLines =
        text: builtins.filter (line: line != "" && !lib.hasPrefix "#!" line) (lib.splitString "\n" text);
      unit = c.systemd.services."update-now@";
      daemon = c.systemd.services.nix-daemon;
      timer = c.systemd.timers."update-now@system".timerConfig;
      nixConf = builtins.readFile c.environment.etc."nix/nix.conf".source;
      missing = map (name: configured system (builtins.removeAttrs options [ name ]) { }) (
        builtins.attrNames options
      );
    in
    assert lib.all rejected missing;
    assert !rejected c;
    assert !rejected disabled;
    assert !(disabled.systemd.services ? "update-now@");
    assert !c.system.autoUpgrade.enable;
    assert c.nix.settings.substituters == disabled.nix.settings.substituters;
    assert builtins.elem nixKey c.nix.settings.trusted-public-keys;
    assert lib.all (
      key: builtins.elem key c.nix.settings.trusted-public-keys
    ) disabled.nix.settings.trusted-public-keys;
    assert !lib.hasInfix options.credentialsFile nixConf;
    assert !lib.hasInfix options.endpointFile nixConf;
    assert !lib.hasInfix "endpoint=" nixConf;
    assert !(daemon.environment ? AWS_SHARED_CREDENTIALS_FILE);
    assert !(daemon.environment ? AWS_ACCESS_KEY_ID);
    assert !(daemon.environment ? AWS_SECRET_ACCESS_KEY);
    assert unit.environment.AWS_SHARED_CREDENTIALS_FILE == options.credentialsFile;
    assert !(unit.environment ? AWS_ACCESS_KEY_ID);
    assert !(unit.environment ? AWS_SECRET_ACCESS_KEY);
    assert unit.restartIfChanged == false;
    assert unit.unitConfig.X-StopOnRemoval == false;
    assert unit.serviceConfig.Type == "oneshot";
    assert unit.serviceConfig.StateDirectory == "machine-update/%i";
    assert unit.serviceConfig.StateDirectoryMode == "0700";
    assert unit.serviceConfig.ExecStart == "${lib.getExe' package "machine-update-fetch"} %i";
    assert checkPackage != null;
    assert
      scriptLines checkPackage.text == scriptLines ''
        export MACHINE_UPDATE_CONFIG=${unit.environment.MACHINE_UPDATE_CONFIG}
        export AWS_SHARED_CREDENTIALS_FILE=${options.credentialsFile}
        instance=''${1:-system}
        case $instance in system | driver) ;; *) echo 'update: unsupported instance' >&2; exit 1 ;; esac
        export STATE_DIRECTORY=/var/lib/machine-update/$instance
        exec ${lib.getExe' package "machine-update-fetch"} "$instance" --dry-run
      '';
    assert !(builtins.elem package c.environment.systemPackages);
    assert !lib.any (p: p.name == "machine-driver-rollback") c.environment.systemPackages;
    assert package == flake.packages.${system}.machine-update;
    assert
      (configured system (options // { tls = "graviola"; }) { }).machine.update.package
      == flake.packages.${system}.machine-update-graviola;
    assert package.drvPath != flake.packages.${system}.machine-update-graviola.drvPath;
    assert timer.OnCalendar == "*-*-* 13:00:00 UTC";
    assert timer.Persistent;
    {
      passed = true;
    };
in
lib.genAttrs [ "x86_64-linux" "aarch64-linux" ] check
