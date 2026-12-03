bool IsDevMode() {
    return Meta::IsDeveloperMode();
}

[Setting category="API" name="Player Round Time URL" description="Called once per player finish. Supports the {matchId} and {apiKey} placeholders."]
string Setting_PlayerRoundTimesUrl = "https://us-central1-fantasy-trackmania.cloudfunctions.net/match-addRoundTime?matchId=";

[Setting category="API" name="Player Round Full Data URL" description="Called at the end of every round with the full field. Supports the {matchId} and {apiKey} placeholders."]
string Setting_PlayerRoundFullDataUrl = "https://us-central1-fantasy-trackmania.cloudfunctions.net/match-addRound?matchId=";

[Setting category="API" name="HTTP Method" description="POST (default), PUT, PATCH or DELETE."]
string Setting_HttpMethod = "POST";

[Setting category="API" name="Auth Header" description="Header the API key is sent in. Leave empty to send no auth header, e.g. when the key belongs in the URL via {apiKey}."]
string Setting_AuthHeader = "Authorization";

[Setting category="API" name="Auth Value Prefix" description="Placed in front of the API key in the auth header, e.g. 'Bearer '. Leave empty to send the key as-is (ECM)."]
string Setting_AuthValuePrefix = "";

[Setting category="API" name="Extra Headers" description="One 'Name: Value' per line, sent with every request. Use this to override Content-Type (default application/json)."]
string Setting_ExtraHeaders = "";
