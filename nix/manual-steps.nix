# Human steps nix cannot perform. Published to the host's `manual.steps` option
# when the consuming configuration declares one (a manual renderer); no-op otherwise.
{ config, lib, options, ... }:
let
  cfg = config.services.friend-location-collector;
  log = "/Users/${cfg.user}/Library/Logs/friend-location-collector/collector.log";
in
{
  config = lib.optionalAttrs (options ? manual.steps) {
    manual.steps = lib.mkIf cfg.enable {
      friend-location-collector-accessibility = {
        title = "Accessibility for the Find My collector";
        owner = "friend-location-collector";
        desktop = true;
        body = ''
          System Settings > Privacy & Security > Accessibility, switch on
          FriendLocationCollector (its first run adds it to the list; if it is
          missing, + and pick `/Applications/FriendLocationCollector.app`). The
          grant survives rebuilds: activation re-signs the app with the same
          `friend-location-collector-signing` identity in the System keychain.
        '';
        verify = "test -s ${log} && ! tail -n 1 ${log} | grep -q Accessibility";
        redo = "On a replacement Mac, or after that signing identity is removed from the System keychain.";
      };
      friend-location-collector-token = {
        title = "Find My collector hub token";
        owner = "friend-location-collector";
        desktop = true;
        body = ''
          Mint the collector its own Soma token granted exactly
          `streams:append:<stream>` and store it where `tokenCommand` reads it
          (the example: login Keychain service `friend-location-collector`,
          account `soma-hub`). SSH sessions cannot write the login Keychain:
          from the desktop session pipe
          `add-generic-password -A -U -s friend-location-collector -a soma-hub -w <token>`
          into `security -i` on stdin. Then
          `launchctl kickstart -k gui/$(id -u)/com.alexmiller.friend-location-collector`
          and check that the last line of `${log}` has `appended` and no `error`.
        '';
        verify = "${cfg.tokenCommand} >/dev/null";
        redo = "On a replacement Mac (mint a new token, revoke the old one) or after rotating the token.";
      };
      friend-location-collector-handles = {
        title = "Find My collector handle map";
        owner = "friend-location-collector";
        body = ''
          `${cfg.handles}` (0600) maps each
          Find My `source_handle_key` to a person id; rows without an entry are
          counted as `unresolved` in the collector log and never written.
        '';
        verify = "test -s ${cfg.handles}";
        redo = "When the collector log reports unresolved rows, or on a replacement Mac.";
      };
    };
  };
}
