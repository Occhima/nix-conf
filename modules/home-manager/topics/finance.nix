{
  flake.modules.homeManager.finance = { pkgs, ... }: {
    config = {
      home.packages = with pkgs; [
        beancount
        beancount-language-server

        #NOTE: Broken
        # fava

        hledger-ui
        hledger-web
      ];
      programs.ledger.enable = true;
    };
  };
}
