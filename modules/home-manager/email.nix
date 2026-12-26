{
  flake.modules.homeManager.email = { config, ... }: {
    config = {
      accounts.email = {
        maildirBasePath = "${config.home.homeDirectory}/maildir";
        accounts = {
          usp = {
            primary = true;
            address = "marcoocchialini@usp.br";
            realName = "Marco Occhialini";
            userName = "marcoocchialini@usp.br";
            flavor = "gmail.com";

            maildir.path = "usp";
          };

          personal = {
            address = "marcoocchialini@hotmail.com";
            realName = "Marco Occhialini";
            userName = "marcoocchialini@hotmail.com";
            flavor = "outlook.office365.com";

            mu.enable = true;

            maildir.path = "personal";
          };

          gmail = {
            address = "marcoocchialini2@gmail.com";
            realName = "Marco Occhialini";
            userName = "marcoocchialini2@gmail.com";

            flavor = "gmail.com";

            maildir.path = "gmail";

            mu.enable = true;

            mbsync = {
              enable = true;
              create = "maildir";
              remove = "none";
              expunge = "both";
              groups.gmail.channels = {
                inbox = {
                  farPattern = "";
                  nearPattern = "inbox";
                  extraConfig = {
                    Create = "Near";
                    CopyArrivalDate = "yes";
                    MaxMessages = 1000000;
                    MaxSize = "10m";
                    Sync = "All";
                    SyncState = "*";
                    Expunge = "Both";
                  };
                };
                trash = {
                  farPattern = "[Gmail]/Trash";
                  nearPattern = "trash";
                  extraConfig = {
                    Create = "Near";
                    CopyArrivalDate = "yes";
                    MaxMessages = 1000000;
                    MaxSize = "10m";
                    Sync = "All";
                    SyncState = "*";
                  };
                };
                sent = {
                  farPattern = "[Gmail]/Sent Mail";
                  nearPattern = "sent";
                  extraConfig = {
                    Create = "Near";
                    CopyArrivalDate = "yes";
                    MaxMessages = 1000000;
                    MaxSize = "10m";
                    Sync = "All";
                    SyncState = "*";
                    Expunge = "Both";
                  };
                };
                archive = {
                  farPattern = "[Gmail]/All Mail";
                  nearPattern = "archive";
                  extraConfig = {
                    Create = "Near";
                    CopyArrivalDate = "yes";
                    MaxMessages = 1000000;
                    MaxSize = "10m";
                    Sync = "All";
                    SyncState = "*";
                  };
                };
                drafts = {
                  farPattern = "[Gmail]/Drafts";
                  nearPattern = "drafts";
                  extraConfig = {
                    Create = "Near";
                    CopyArrivalDate = "yes";
                    MaxMessages = 1000000;
                    MaxSize = "10m";
                    Sync = "All";
                    SyncState = "*";
                    Expunge = "Both";
                  };
                };
              };
            };
          };
        };
      };
    };
  };
}
