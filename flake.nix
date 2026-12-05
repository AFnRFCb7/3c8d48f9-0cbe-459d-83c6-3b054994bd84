{
    inputs =
        {
            baseline-core.url = "github:AFnRFCb7/860cb71f-fd34-4d2e-8206-fcf28820adf9" ;
            git-utilities-core.url = "github:AFnRFCb7/ec2f1b01-983c-4310-b07a-e9c394a8f489" ;
            promoter-core.url = "github:AFnRFCb7/5ed1b239-ef69-406b-a793-03d07826b6a5" ;
            secrets-core.url = "github:AFnRFCb7/c7e8394b-2e6c-4a06-ac5f-2ca8ac045851" ;
            studio-core.url = "github:AFnRFCb7/de0eafcd-800f-49c4-a867-19bf29a43f9a" ;
        } ;
    outputs =
        { baseline-core , git-utilities-core , promoter-core , self , secrets-core , studio-core } :
            {
                lib =
                    { input ? x : x , output ? x : x } :
                        let
                            check =
                                system : runNixosTest : { pass } :
                                    runNixosTest
                                        {
                                            name = "personal-machine" ;
                                            nodes.client = { ... } : { } ;
                                            testScript =
                                                if pass then
                                                    ''
                                                        client.wait_for_unit("multi-user.target")
                                                    ''
                                                else
                                                    ''
                                                        assert False, "Intentional test failure"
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
                                                            users.users.user =
                                                                {
                                                                    description = config.personal.description ;
                                                                    extraGroups = [ "wheel" ] ;
                                                                    hashedPasswordFile = config.personal.hashed-password-file ;
                                                                    isNormalUser = true ;
                                                                    name = config.personal.name ;
                                                                    packages =
                                                                        [
                                                                            config.promoter.bin.poll
                                                                            config.secrets.utilities.make-password
                                                                            config.studio.utilities.idea
                                                                            pkgs.git
                                                                        ] ;
                                                                } ;
                                                        } ;
                                                    imports =
                                                        [
                                                            # ( baseline-core.lib { } ).implementation
                                                            ( git-utilities-core.lib { } ).implementation
                                                            ( promoter-core.lib { } ).implementation
                                                            ( secrets-core.lib { } ).implementation
                                                            ( studio-core.lib { } ).implementation
                                                        ] ;
                                                    options.personal =
                                                        {
                                                            description = lib.mkOption { type = lib.types.str ; } ;
                                                            email = lib.mkOption { type = lib.types.str ; } ;
                                                            name = lib.mkOption { type = lib.types.str ; } ;
                                                            hashed-password-file = lib.mkOption { default = config.secrets.files.password ; type = lib.types.str ; } ;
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
                                        checks = system : runNixosTest : { easy = check system runNixosTest { pass = false ; } ; } ;
                                        implementation = output implementation ;
                                    } ;
                        } ;
}