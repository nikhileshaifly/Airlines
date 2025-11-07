public with sharing class AirlineService {

    @AuraEnabled(cacheable=true)
    public static List<AirlineWrapper> getAirlinesByCountry(String countryName) {
        List<AirlineWrapper> airlinesList = new List<AirlineWrapper>();

        try {
            Http http = new Http();
            HttpRequest req = new HttpRequest();

            // ✅ Using name= because API doesn't support country=
            req.setEndpoint('callout:Airline_Api?name=' + EncodingUtil.urlEncode(countryName, 'UTF-8'));
            req.setMethod('GET');

            HttpResponse res = http.send(req);
            System.debug('✅ Airline API Response: ' + res.getBody());
            System.debug('✅ Status Code: ' + res.getStatusCode());

            if (res.getStatusCode() == 200) {
                List<Object> results = (List<Object>) JSON.deserializeUntyped(res.getBody());

                for (Object o : results) {
                    Map<String, Object> airline = (Map<String, Object>) o;
                    AirlineWrapper al = new AirlineWrapper();
                    al.name = (String) airline.get('name');
                    al.country = (String) airline.get('country');
                    al.iata = (String) airline.get('iata');
                    al.icao = (String) airline.get('icao');

                    // ✅ Handle fleet map safely
                    if (airline.containsKey('fleet') && airline.get('fleet') != null) {
                        Map<String, Object> fleetMap = (Map<String, Object>) airline.get('fleet');
                        List<String> fleetDetails = new List<String>();
                        for (String key : fleetMap.keySet()) {
                            fleetDetails.add(key + ':' + String.valueOf(fleetMap.get(key)));
                        }
                        al.fleet = String.join(fleetDetails, ', ');
                    } else {
                        al.fleet = 'N/A';
                    }

                    airlinesList.add(al);
                }

                System.debug('✅ Airlines Count: ' + airlinesList.size());
            } else {
                System.debug('❌ Error: ' + res.getStatus() + ' - ' + res.getBody());
            }

        } catch (Exception e) {
            System.debug('❌ Exception: ' + e.getMessage());
        }

        return airlinesList;
    }

    public class AirlineWrapper {
        @AuraEnabled public String name;
        @AuraEnabled public String country;
        @AuraEnabled public String iata;
        @AuraEnabled public String icao;
        @AuraEnabled public String fleet;
    }
}