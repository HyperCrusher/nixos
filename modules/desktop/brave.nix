{ pkgs, ... }:

{
  environment.systemPackages = [ pkgs.brave-origin ];

  programs.chromium = {
    enable = true;
    extensions = [
      "eimadpbcbfnmbkopoojfekhnkhdbieeh"
      "ghmbeldphafepmbegfdlkpapadhbakde"
      "clngdbkpkpeebahjckkjfobafhncgmne"
      "bakianbbbaibnicihafepcpnjfbdpmkh"
    ];
    extraOpts = {
      PasswordManagerEnabled = false;
      PasswordLeakDetectionEnabled = false;
      AutofillAddressEnabled = false;
      AutofillCreditCardEnabled = false;
      PaymentMethodQueryEnabled = false;
      BrowserSignin = 0;
      SyncDisabled = true;
      MetricsReportingEnabled = false;
      TorDisabled = true;
      DefaultSearchProviderEnabled = true;
      DefaultSearchProviderName = "Google";
      DefaultSearchProviderKeyword = ":g";
      DefaultSearchProviderSearchURL = "https://www.google.com/search?q={searchTerms}";
      DefaultSearchProviderSuggestURL = "https://www.google.com/complete/search?output=chrome&q={searchTerms}";
    };
  };
}
