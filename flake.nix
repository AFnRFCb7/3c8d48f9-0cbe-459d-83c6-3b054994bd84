{
    inputs =
        {
            bootstrap.url = "github:AFnRFCb7/860cb71f-fd34-4d2e-8206-fcf28820adf9" ;
            sequential.url = "github:AFnRFCb7/404a4e0b-3126-4dcc-a59b-5590bc5917f6" ;
            studio.url = "github:AFnRFCb7/de0eafcd-800f-49c4-a867-19bf29a43f9a" ;
        } ;
    outputs =
        { bootstrap , self , sequential , studio } :
            {
                lib =
                    { input ? x : x , output ? x : x } :
                        let
                            check =
                                system : runNixosTest : { } :
                                    runNixosTest
                                        {
                                            name = "personal-machine" ;
                                            nodes.client =
                                                { pkgs , ... } :
                                                    {
                                                        config =
                                                            {
                                                                environment.systemPackages =
                                                                    [
                                                                        (
                                                                            pkgs.writeShellApplication
                                                                                {
                                                                                    name = "check" ;
                                                                                    runtimeInputs = [ pkgs.coreutils ] ;
                                                                                    text =
                                                                                        ''
                                                                                            getent passwd personal
                                                                                        '' ;
                                                                                }
                                                                        )
                                                                    ] ;
                                                                personal =
                                                                    {
                                                                        description = "test user" ;
                                                                        email = "personal@personal" ;
                                                                        name = "personal" ;
                                                                    } ;
                                                            } ;
                                                        imports = [ implementation ] ;
                                                    } ;
                                            testScript =
                                                ''
                                                    client.wait_for_unit("multi-user.target")
                                                    client.succeed("check")
                                                '' ;
                                        } ;
                            implementation =
                                { lib , pkgs , ... } @module :
                                    let
                                        identified = input module ;
                                        in
                                            with identified ;
                                                {
                                                    config =
                                                        {
                                                            networking.wireless =
                                                                {
                                                                    enable = true ;
                                                                    networks = config.personal.wifi ;
                                                                } ;
                                                            security.sudo.enable = true ;
                                                            services =
                                                                {
                                                                    atd.enable = true ;
                                                                    blueman.enable = true ;
                                                                    dbus.packages = [ pkgs.gcr ] ;
                                                                    openssh =
                                                                        {
                                                                            enable = true ;
                                                                        } ;
                                                                    pcscd.enable = true ;
                                                                    pipewire =
                                                                        {
                                                                            alsa =
                                                                                {
                                                                                    enable = true ;
                                                                                    support32Bit = true ;
                                                                                } ;
                                                                            enable = true ;
                                                                            pulse.enable = true ;
                                                                        };
                                                                    printing.enable = true ;
                                                                    redis.enable = true ;
                                                                    tlp =
                                                                        {
                                                                            enable = true;
                                                                            settings =
                                                                                {
                                                                                    START_CHARGE_THRESH_BAT0 = 40 ;
                                                                                    STOP_CHARGE_THRESH_BAT0 = 80 ;
                                                                                } ;
                                                                        } ;
                                                                    xserver =
                                                                        {
                                                                            desktopManager =
                                                                                {
                                                                                    xfce.enable = true;
                                                                                    xterm.enable = false;
                                                                                }   ;
                                                                            displayManager =
                                                                                {
                                                                                    defaultSession = "none+i3" ;
                                                                                    lightdm.enable = true ;
                                                                                } ;
                                                                            enable = true ;
                                                                            layout = "us" ;
                                                                            libinput =
                                                                                {
                                                                                    enable = true ;
                                                                                    touchpad =
                                                                                        {
                                                                                            horizontalScrolling = true ;
                                                                                            scrollMethod = "twofinger" ;
                                                                                        } ;
                                                                                } ;
                                                                            windowManager =
                                                                                {
                                                                                    fvwm2.gestures = true ;
                                                                                    i3 =
                                                                                        {
                                                                                            enable = true ;
                                                                                            extraPackages =
                                                                                                [
                                                                                                    pkgs.dmenu
                                                                                                    pkgs.i3status
                                                                                                    pkgs.i3lock
                                                                                                    pkgs.i3blocks
                                                                                                ] ;
                                                                                        } ;
                                                                                } ;
                                                                            xkbVariant = "" ;
                                                                        } ;
                                                                } ;
                                                            studio.repository =
                                                                let
                                                                    bootstrap =
                                                                        config.bootstrap
                                                                            {
                                                                                email = config.personal.email ;
                                                                                meta = { ... } : { } ;
                                                                                name = config.personal.name ;
                                                                                passthru = { ... } : { } ;
                                                                                posts = [ ] ;
                                                                                target = "main" ;
                                                                           } ;
                                                                    in
                                                                        {
                                                                            bootstrap =
                                                                                {
                                                                                    configs =
                                                                                        {
                                                                                            "alias.bootstrap" = "!${ bootstrap }/bin/bootstrap" ;
                                                                                        } ;
                                                                                    hooks = { } ;
                                                                                    init = "true" ;
                                                                                    remotes.origin = "git@github.com:AFnRFCb7/be0cfbe6-f274-4046-82a7-638d6f10e662.git" ;
                                                                                } ;
                                                                            deployments =
                                                                                {
                                                                                    configs =
                                                                                        {
                                                                                            "alias.bootstrap" = "!${ bootstrap }/bin/bootstrap" ;
                                                                                        } ;
                                                                                    hooks = { } ;
                                                                                    init = "true" ;
                                                                                    remotes.origin = "git@github.com:AFnRFCb7/bda0a68f-0c0c-4729-8157-5b7a2e4b4f48.git" ;
                                                                                } ;
                                                                            personal =
                                                                                {
                                                                                    configs =
                                                                                        {
                                                                                            "alias.bootstrap" = "!${ bootstrap }/bin/bootstrap" ;
                                                                                        } ;
                                                                                    hooks = { } ;
                                                                                    init = "true" ;
                                                                                    remotes.origin = "git@github.com:AFnRFCb7/860cb71f-fd34-4d2e-8206-fcf28820adf9.git" ;
                                                                                } ;
                                                                            secrets =
                                                                                {
                                                                                    configs = { } ;
                                                                                    hooks = { } ;
                                                                                    init = "true" ;
                                                                                    remotes = { } ;
                                                                                } ;
                                                                            studio =
                                                                                {
                                                                                    configs =
                                                                                        {
                                                                                            "alias.bootstrap" = "!${ bootstrap }/bin/bootstrap" ;
                                                                                        } ;
                                                                                    hooks = { } ;
                                                                                    init = "true" ;
                                                                                    remotes.origin = "git@github.com:AFnRFCb7/3c8d48f9-0cbe-459d-83c6-3b054994bd84.git" ;
                                                                                } ;
                                                                            write-lazy-shell-application =
                                                                                {
                                                                                    configs =
                                                                                        {
                                                                                            "alias.bootstrap" = "!${ bootstrap }/bin/bootstrap" ;
                                                                                        } ;
                                                                                    hooks = { } ;
                                                                                    init = "true" ;
                                                                                    remotes.origin = "git@github.com:AFnRFCb7/75785aa4-b09d-4224-92b3-f4ac9616efa2.git" ;
                                                                                } ;
                                                                        } ;
                                                            systemd.services.sequential-setup =
                                                                {
                                                                    before = [ "multi-user.target" ] ;
                                                                    serviceConfig =
                                                                        {
                                                                            Type = "oneshot" ;
                                                                            ExecStart = "${ config.sequential.packages.setup }/bin/sequential" ;
                                                                            RemainAfterExit = true ;
                                                                        } ;
                                                                    wantedBy = [ "multi-user.target" ] ;
                                                                } ;
                                                            users.users.user =
                                                                {
                                                                    description = config.personal.description ;
                                                                    extraGroups = [ "sequential" "wheel" ] ;
                                                                    hashedPasswordFile = config.personal.hashed-password-file ;
                                                                    isNormalUser = true ;
                                                                    name = config.personal.name ;
                                                                    packages =
                                                                        [
                                                                            config.studio.packages.emacs
                                                                            config.studio.packages.idea
                                                                            config.studio.packages.shell
                                                                            pkgs.git
                                                                        ] ;
                                                                } ;
                                                        } ;
                                                    key = "4754649494181462" ;
                                                    imports =
                                                        [
                                                            ( bootstrap.lib { } ).implementation
                                                            ( studio.lib { } ).implementation
                                                        ] ;
                                                    options.personal =
                                                        {
                                                            description = lib.mkOption { default = "Emory Merryman" ; type = lib.types.str ; } ;
                                                            identity-file = lib.mkOption { default = "/var/lib/secrets/agenix" ; type = lib.types.str ; } ;
                                                            email = lib.mkOption { default = "emory.merryman@gmail.com" ; type = lib.types.str ; } ;
                                                            name = lib.mkOption { default = "emory" ; type = lib.types.str ; } ;
                                                            hashed-password-file = lib.mkOption { default = "/var/lib/secrets/password.hash.asc" ; type = lib.types.str ; } ;
                                                            wifi =
                                                                lib.mkOption
                                                                    {
                                                                        default = { } ;
                                                                        type =
                                                                            let
                                                                                config =
                                                                                    lib.types.submodule
                                                                                        {
                                                                                            options =
                                                                                                {
                                                                                                    psk = lib.mkOption { type = lib.types.str ; } ;
                                                                                                } ;
                                                                                        } ;
                                                                                    in lib.types.attrsOf config ;
                                                                    } ;
                                                        } ;
                                                } ;
                                in
                                    {
                                        check = check ;
                                        checks = system : runNixosTest : { easy = check system runNixosTest { } ; } ;
                                        implementation = output implementation ;
                                    } ;
                        } ;
}