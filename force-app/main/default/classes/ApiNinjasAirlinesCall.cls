public class ApiNinjasAirlinesCall {
    public static String getAirlineInfo(String nameOrIATAOrICAO) {
        HttpRequest req = new HttpRequest();
        // using the Named Credential
        req.setEndpoint('callout:API_Ninjas_Airlines/v1/airlines?name=' + EncodingUtil.urlEncode(nameOrIATAOrICAO, 'UTF-8'));
        req.setMethod('GET');
        Http http = new Http();
        HttpResponse res = http.send(req);
        if (res.getStatusCode() == 200) {
            return res.getBody();
        } else {
            // handle error
            system.debug('API call failed: ' + res.getStatus() + ' ' + res.getBody());
            return null;
        }
    }
}