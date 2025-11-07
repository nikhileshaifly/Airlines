public with sharing class AirportService {
    
    // 🔹 Method: Fetch airports by IATA code (works for free plan)
    @AuraEnabled(cacheable=true)
    public static List<AirportWrapper> getAirportsByCode(String airportCode) {
        List<AirportWrapper> airportsList = new List<AirportWrapper>();
        
        try {
            Http http = new Http();
            HttpRequest req = new HttpRequest();
            
            // Using Named Credential 'Airports_API'
            req.setEndpoint('callout:Airports_API?iata=' + EncodingUtil.urlEncode(airportCode, 'UTF-8'));
            req.setMethod('GET');
            
            HttpResponse res = http.send(req);
            System.debug('Airport API Response: ' + res.getBody());
            
            if (res.getStatusCode() == 200) {
                List<Object> results = (List<Object>) JSON.deserializeUntyped(res.getBody());
                
                for (Object o : results) {
                    Map<String, Object> airport = (Map<String, Object>) o;
                    AirportWrapper aw = new AirportWrapper();
                    
                    aw.name = (String) airport.get('name');
                    aw.city = (String) airport.get('city');
                    aw.country = (String) airport.get('country');
                    aw.iata = (String) airport.get('iata');
                    aw.icao = (String) airport.get('icao');
                    
                    airportsList.add(aw);
                }
            } else {
                System.debug('Error: ' + res.getStatus() + ' - ' + res.getBody());
            }
        } catch (Exception e) {
            System.debug('Error fetching airports: ' + e.getMessage());
        }
        
        return airportsList;
    }
    
    // 🔸 Wrapper Class for Airports
    public class AirportWrapper {
        @AuraEnabled public String name;
        @AuraEnabled public String city;
        @AuraEnabled public String country;
        @AuraEnabled public String iata;
        @AuraEnabled public String icao;
    }
}