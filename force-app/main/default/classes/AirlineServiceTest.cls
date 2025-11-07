@isTest
public class AirlineServiceTest {

    // 🔹 Mock response for Airline API (Success)
    private class AirlineServiceMock implements HttpCalloutMock {
        public HTTPResponse respond(HTTPRequest req) {
            HttpResponse res = new HttpResponse();
            res.setHeader('Content-Type', 'application/json');
            res.setBody('[{"name": "Air India", "country": "India", "iata": "AI", "icao": "AIC", "fleet": {"A320": 14, "B788": 27}}]');
            res.setStatusCode(200);
            return res;
        }
    }

    @isTest
    static void testGetAirlinesByCountry_Success() {
        Test.setMock(HttpCalloutMock.class, new AirlineServiceMock());
        
        Test.startTest();
        List<AirlineService.AirlineWrapper> result = AirlineService.getAirlinesByCountry('India');
        Test.stopTest();

        System.assertNotEquals(0, result.size(), 'Airline list should not be empty');
        System.assertEquals('Air India', result[0].name, 'First airline should be Air India');
        System.assertEquals('India', result[0].country, 'Country should be India');
        System.assertEquals('AI', result[0].iata, 'IATA code should be AI');
    }

    // 🔹 Mock response for Airline API (Error)
    private class AirlineServiceErrorMock implements HttpCalloutMock {
        public HTTPResponse respond(HTTPRequest req) {
            HttpResponse res = new HttpResponse();
            res.setStatusCode(500);
            res.setBody('{"error": "Server Error"}');
            return res;
        }
    }

    @isTest
    static void testGetAirlinesByCountry_Error() {
        Test.setMock(HttpCalloutMock.class, new AirlineServiceErrorMock());
        
        Test.startTest();
        List<AirlineService.AirlineWrapper> result = AirlineService.getAirlinesByCountry('InvalidCountry');
        Test.stopTest();

        System.assertEquals(0, result.size(), 'Should handle server error gracefully');
    }
}