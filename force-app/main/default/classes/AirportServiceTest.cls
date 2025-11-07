@isTest
public class AirportServiceTest {
    
    // 🔹 Mock response for Airport API
    private class AirportServiceMock implements HttpCalloutMock {
        public HTTPResponse respond(HTTPRequest req) {
            HttpResponse res = new HttpResponse();
            res.setHeader('Content-Type', 'application/json');
            res.setBody('[{"icao": "VIDP", "iata": "DEL", "name": "Indira Gandhi International Airport", "city": "New Delhi", "region": "NCT", "country": "IN"}]');
            res.setStatusCode(200);
            return res;
        }
    }

    @isTest
    static void testGetAirportsByCode_Success() {
        Test.setMock(HttpCalloutMock.class, new AirportServiceMock());
        
        Test.startTest();
        List<AirportService.AirportWrapper> result = AirportService.getAirportsByCode('DEL');
        Test.stopTest();

        System.assertNotEquals(0, result.size(), 'Airport list should not be empty');
        System.assertEquals('DEL', result[0].iata, 'IATA code should match DEL');
        System.assertEquals('Indira Gandhi International Airport', result[0].name, 'Airport name should match');
    }

    // 🔹 Test error handling (Bad Request)
    private class AirportServiceErrorMock implements HttpCalloutMock {
        public HTTPResponse respond(HTTPRequest req) {
            HttpResponse res = new HttpResponse();
            res.setStatusCode(400);
            res.setBody('{"error":"Invalid parameters."}');
            return res;
        }
    }

    @isTest
    static void testGetAirportsByCode_Error() {
        Test.setMock(HttpCalloutMock.class, new AirportServiceErrorMock());
        
        Test.startTest();
        List<AirportService.AirportWrapper> result = AirportService.getAirportsByCode('XXX');
        Test.stopTest();

        System.assertEquals(0, result.size(), 'Should return empty list for invalid response');
    }
}