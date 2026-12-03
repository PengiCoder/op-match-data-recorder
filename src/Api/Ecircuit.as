Json::Value@ MakePlayerFinishPayload(const string &in wsid, int finishTime, int roundNum, const string &in mapUid) {
    Json::Value@ payload = Json::Object();
    payload["ubisoftUid"] = wsid;
    payload["finishTime"] = finishTime;
    payload["roundNum"] = roundNum;
    payload["mapId"] = mapUid;
    payload["timestamp"] = Time::Stamp;
    return payload;
}

class PlayerFinishData {
    string wsid;
    int finishTime;
    int position;
    PlayerFinishData(const string &in wsid, int finishTime, int position) {
        this.wsid = wsid;
        this.finishTime = finishTime;
        this.position = position;
    }
}

Json::Value@ MakeRoundEndPayload(array<PlayerFinishData@>@ players, int roundNum, const string &in mapUid) {
    Json::Value@ payload = Json::Object();
    Json::Value@ playersArray = Json::Array();
    for (uint i = 0; i < players.Length; i++) {
        Json::Value@ player = Json::Object();
        player["ubisoftUid"] = players[i].wsid;
        player["finishTime"] = players[i].finishTime;
        player["position"] = players[i].position;
        playersArray.Add(player);
    }
    payload["players"] = playersArray;
    payload["roundNum"] = roundNum;
    payload["mapId"] = mapUid;
    payload["timestamp"] = Time::Stamp;
    return payload;
}

string ExpandApiUrl(const string &in urlTemplate, const string &in matchId, const string &in apiKey) {
    string url = urlTemplate.Trim();
    url = url.Replace("{matchId}", matchId);
    url = url.Replace("{apiKey}", apiKey);
    if (!urlTemplate.Contains("{matchId}")) {
        url += matchId;
    }
    return url;
}

Net::HttpMethod ParseApiMethod(const string &in methodName) {
    string m = methodName.Trim().ToUpper();
    if (m == "GET") return Net::HttpMethod::Get;
    if (m == "PUT") return Net::HttpMethod::Put;
    if (m == "PATCH") return Net::HttpMethod::Patch;
    if (m == "DELETE") return Net::HttpMethod::Delete;
    return Net::HttpMethod::Post;
}

void ApplyApiHeaders(Net::HttpRequest@ req, const string &in apiKey) {
    req.Headers["Content-Type"] = "application/json";
    string authHeader = Setting_AuthHeader.Trim();
    if (authHeader.Length > 0) {
        req.Headers[authHeader] = Setting_AuthValuePrefix + apiKey;
    }
    auto lines = Setting_ExtraHeaders.Split("\n");
    for (uint i = 0; i < lines.Length; i++) {
        string line = lines[i].Trim();
        if (line.Length == 0 || line.StartsWith("#")) continue;
        int sep = line.IndexOf(":");
        if (sep <= 0) continue;
        string name = line.SubStr(0, sep).Trim();
        if (name.Length == 0) continue;
        req.Headers[name] = line.SubStr(sep + 1).Trim();
    }
}

string RedactApiKey(const string &in url, const string &in apiKey) {
    if (apiKey.Length == 0) return url;
    return url.Replace(apiKey, "***");
}

ECMResponse@ AddOnPlayerFinishReq(const string &in apiKey, const string &in matchId, const string &in payload) {
    return MakeRequestEcircuit(apiKey, ExpandApiUrl(Setting_PlayerRoundTimesUrl, matchId, apiKey), payload);
}

ECMResponse@ AddOnEndRoundReq(const string &in apiKey, const string &in matchId, const string &in payload) {
    return MakeRequestEcircuit(apiKey, ExpandApiUrl(Setting_PlayerRoundFullDataUrl, matchId, apiKey), payload);
}


ECMResponse@ MakeRequestEcircuit(const string &in apiKey, const string &in url, const string &in payload) {
    string logUrl = RedactApiKey(url, apiKey);
#if DEV
    if (DevDryRun(logUrl, payload)) return ECMResponse(true, 0, "dry run");
#endif
    if (url.Length == 0) {
        return ECMResponse(false, 0, "No API URL configured: set one in the plugin's API settings.");
    }
    Net::HttpRequest@ req = Net::HttpRequest();
    req.Method = ParseApiMethod(Setting_HttpMethod);
    req.Url = url;
    print("Req: " + logUrl);
    req.Body = payload;
    print("Payload: " + payload);
    ApplyApiHeaders(req, apiKey);
    try {
        req.Start();
    } catch {
        return ECMResponse(false, 0, "Could not start request: " + getExceptionInfo());
    }
    while (!req.Finished()) {
        yield();
    }
    string msg = req.String();
    int status = req.ResponseCode();
    if (status < 200 || status >= 300) {
        print("Status Code: " + status);
        print("Error: " + msg);
        return ECMResponse(false, status, msg);
    } else {
        print("Success: " + msg);
        return ECMResponse(true, status, msg);
    }
}

class ECMResponse {
    bool success;
    int status;
    string message;
    ECMResponse(bool success, int status, const string &in message) {
        this.success = success;
        this.status = status;
        this.message = message;
    }
}
