{
    inputs =
        {
            git-utilities-core.url = "github:AFnRFCb7/ec2f1b01-983c-4310-b07a-e9c394a8f489" ;
            promoter-core.url = "github:AFnRFCb7/5ed1b239-ef69-406b-a793-03d07826b6a5" ;
            secrets-core.url = "github:AFnRFCb7/c7e8394b-2e6c-4a06-ac5f-2ca8ac045851" ;
            studio-core.url = "github:AFnRFCb7/de0eafcd-800f-49c4-a867-19bf29a43f9a" ;
        } ;
    outputs =
        { git-utilities-core , promoter-core , self , secrets-core , studio-core } :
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
                                { lib , ... } @module :
                                    let
                                        identified = input module ;
                                        in
                                            with identified ;
                                                {
                                                    config.security.sudo.enable = true ;
                                                    config.users.users.debug =
                                                        {
                                                            description = "debug" ;
                                                            extraGroups = [ "wheel" ] ;
                                                            isNormalUser = true ;
                                                            password = "password" ;
                                                        } ;
                                                    config.users.users.user =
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
                                                                ] ;
                                                        } ;
                                                    config.services.openssh.enable = true ;
                                                    config.services.openssh.settings.PermitRootLogin = "yes" ;
                                                    imports =
                                                        [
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
                                                        } ;
                                                } ;
                                in
                                    {
                                        check = check ;
                                        checks = system : runNixosTest : { } ;
                                        implementation = output implementation ;
                                    } ;
                        } ;
}