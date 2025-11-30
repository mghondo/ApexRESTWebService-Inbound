@IsTest
private class LeadApiServiceTest {
    
    @TestSetup
    static void setupTestData() {
        Lead testLead = new Lead(
            FirstName = 'John',
            LastName = 'Doe',
            Email = 'john.doe@example.com',
            Company = 'Test Company',
            Phone = '555-123-4567',
            LeadSource = 'Web'
        );
        insert testLead;
    }
    
    @IsTest
    static void testGetLeadById_Success() {
        Lead testLead = [SELECT Id FROM Lead LIMIT 1];
        
        RestRequest req = new RestRequest();
        RestResponse res = new RestResponse();
        req.requestURI = '/services/apexrest/leads/' + testLead.Id;
        req.httpMethod = 'GET';
        RestContext.request = req;
        RestContext.response = res;
        
        Test.startTest();
        LeadApiService.getLeadById();
        Test.stopTest();
        
        System.assertEquals(200, res.statusCode, 'Should return 200 status code');
        
        String responseBody = res.responseBody.toString();
        LeadApiResponse response = (LeadApiResponse) JSON.deserialize(responseBody, LeadApiResponse.class);
        
        System.assertEquals(true, response.success, 'Response should indicate success');
        System.assertEquals('Lead retrieved successfully', response.message, 'Should have success message');
        System.assertNotEquals(null, response.data, 'Should return lead data');
    }
    
    @IsTest
    static void testGetLeadById_NotFound() {
        RestRequest req = new RestRequest();
        RestResponse res = new RestResponse();
        req.requestURI = '/services/apexrest/leads/001000000000000';
        req.httpMethod = 'GET';
        RestContext.request = req;
        RestContext.response = res;
        
        Test.startTest();
        LeadApiService.getLeadById();
        Test.stopTest();
        
        System.assertEquals(404, res.statusCode, 'Should return 404 status code');
        
        String responseBody = res.responseBody.toString();
        LeadApiResponse response = (LeadApiResponse) JSON.deserialize(responseBody, LeadApiResponse.class);
        
        System.assertEquals(false, response.success, 'Response should indicate failure');
        System.assertEquals('Lead not found', response.message, 'Should have not found message');
        System.assertEquals('NOT_FOUND', response.errorCode, 'Should have correct error code');
    }
    
    @IsTest
    static void testGetLeadById_MissingId() {
        RestRequest req = new RestRequest();
        RestResponse res = new RestResponse();
        req.requestURI = '/services/apexrest/leads/';
        req.httpMethod = 'GET';
        RestContext.request = req;
        RestContext.response = res;
        
        Test.startTest();
        LeadApiService.getLeadById();
        Test.stopTest();
        
        System.assertEquals(400, res.statusCode, 'Should return 400 status code');
        
        String responseBody = res.responseBody.toString();
        LeadApiResponse response = (LeadApiResponse) JSON.deserialize(responseBody, LeadApiResponse.class);
        
        System.assertEquals(false, response.success, 'Response should indicate failure');
        System.assertEquals('Lead ID is required', response.message, 'Should have missing ID message');
        System.assertEquals('MISSING_ID', response.errorCode, 'Should have correct error code');
    }
    
    @IsTest
    static void testCreateLead_Success() {
        Map<String, Object> leadData = new Map<String, Object>{
            'FirstName' => 'Jane',
            'LastName' => 'Smith',
            'Email' => 'jane.smith@example.com',
            'Company' => 'New Company',
            'Phone' => '555-987-6543',
            'LeadSource' => 'Email'
        };
        
        RestRequest req = new RestRequest();
        RestResponse res = new RestResponse();
        req.requestURI = '/services/apexrest/leads/';
        req.httpMethod = 'POST';
        req.requestBody = Blob.valueOf(JSON.serialize(leadData));
        RestContext.request = req;
        RestContext.response = res;
        
        Test.startTest();
        LeadApiService.createLead();
        Test.stopTest();
        
        System.assertEquals(201, res.statusCode, 'Should return 201 status code');
        
        String responseBody = res.responseBody.toString();
        LeadApiResponse response = (LeadApiResponse) JSON.deserialize(responseBody, LeadApiResponse.class);
        
        System.assertEquals(true, response.success, 'Response should indicate success');
        System.assertEquals('Lead created successfully', response.message, 'Should have success message');
        System.assertNotEquals(null, response.data, 'Should return new lead ID');
        
        List<Lead> leads = [SELECT Id, FirstName, LastName, Company FROM Lead WHERE LastName = 'Smith'];
        System.assertEquals(1, leads.size(), 'Should have created one lead');
        System.assertEquals('Jane', leads[0].FirstName, 'Should have correct first name');
        System.assertEquals('New Company', leads[0].Company, 'Should have correct company');
    }
    
    @IsTest
    static void testCreateLead_MissingRequiredFields() {
        Map<String, Object> leadData = new Map<String, Object>{
            'FirstName' => 'Jane',
            'Email' => 'jane.smith@example.com'
        };
        
        RestRequest req = new RestRequest();
        RestResponse res = new RestResponse();
        req.requestURI = '/services/apexrest/leads/';
        req.httpMethod = 'POST';
        req.requestBody = Blob.valueOf(JSON.serialize(leadData));
        RestContext.request = req;
        RestContext.response = res;
        
        Test.startTest();
        LeadApiService.createLead();
        Test.stopTest();
        
        System.assertEquals(400, res.statusCode, 'Should return 400 status code');
        
        String responseBody = res.responseBody.toString();
        LeadApiResponse response = (LeadApiResponse) JSON.deserialize(responseBody, LeadApiResponse.class);
        
        System.assertEquals(false, response.success, 'Response should indicate failure');
        System.assertEquals('LastName and Company are required fields', response.message, 'Should have validation error message');
        System.assertEquals('VALIDATION_ERROR', response.errorCode, 'Should have correct error code');
    }
    
    @IsTest
    static void testCreateLead_EmptyBody() {
        RestRequest req = new RestRequest();
        RestResponse res = new RestResponse();
        req.requestURI = '/services/apexrest/leads/';
        req.httpMethod = 'POST';
        req.requestBody = Blob.valueOf('');
        RestContext.request = req;
        RestContext.response = res;
        
        Test.startTest();
        LeadApiService.createLead();
        Test.stopTest();
        
        System.assertEquals(400, res.statusCode, 'Should return 400 status code');
        
        String responseBody = res.responseBody.toString();
        LeadApiResponse response = (LeadApiResponse) JSON.deserialize(responseBody, LeadApiResponse.class);
        
        System.assertEquals(false, response.success, 'Response should indicate failure');
        System.assertEquals('Request body is required', response.message, 'Should have missing body message');
        System.assertEquals('MISSING_BODY', response.errorCode, 'Should have correct error code');
    }
    
    @IsTest
    static void testCreateLead_InvalidJSON() {
        RestRequest req = new RestRequest();
        RestResponse res = new RestResponse();
        req.requestURI = '/services/apexrest/leads/';
        req.httpMethod = 'POST';
        req.requestBody = Blob.valueOf('invalid json');
        RestContext.request = req;
        RestContext.response = res;
        
        Test.startTest();
        LeadApiService.createLead();
        Test.stopTest();
        
        System.assertEquals(400, res.statusCode, 'Should return 400 status code');
        
        String responseBody = res.responseBody.toString();
        LeadApiResponse response = (LeadApiResponse) JSON.deserialize(responseBody, LeadApiResponse.class);
        
        System.assertEquals(false, response.success, 'Response should indicate failure');
        System.assertEquals(true, response.message.contains('Invalid JSON format'), 'Should have JSON error message');
        System.assertEquals('JSON_ERROR', response.errorCode, 'Should have correct error code');
    }
    
    @IsTest
    static void testUpdateLead_Success() {
        Lead testLead = [SELECT Id FROM Lead LIMIT 1];
        
        Map<String, Object> updateData = new Map<String, Object>{
            'FirstName' => 'John Updated',
            'Phone' => '555-999-8888'
        };
        
        RestRequest req = new RestRequest();
        RestResponse res = new RestResponse();
        req.requestURI = '/services/apexrest/leads/' + testLead.Id;
        req.httpMethod = 'PATCH';
        req.requestBody = Blob.valueOf(JSON.serialize(updateData));
        RestContext.request = req;
        RestContext.response = res;
        
        Test.startTest();
        LeadApiService.updateLead();
        Test.stopTest();
        
        System.assertEquals(200, res.statusCode, 'Should return 200 status code');
        
        String responseBody = res.responseBody.toString();
        LeadApiResponse response = (LeadApiResponse) JSON.deserialize(responseBody, LeadApiResponse.class);
        
        System.assertEquals(true, response.success, 'Response should indicate success');
        System.assertEquals('Lead updated successfully', response.message, 'Should have success message');
        
        Lead updatedLead = [SELECT FirstName, Phone FROM Lead WHERE Id = :testLead.Id];
        System.assertEquals('John Updated', updatedLead.FirstName, 'Should have updated first name');
        System.assertEquals('555-999-8888', updatedLead.Phone, 'Should have updated phone');
    }
    
    @IsTest
    static void testUpdateLead_NotFound() {
        Map<String, Object> updateData = new Map<String, Object>{
            'FirstName' => 'John Updated'
        };
        
        RestRequest req = new RestRequest();
        RestResponse res = new RestResponse();
        req.requestURI = '/services/apexrest/leads/001000000000000';
        req.httpMethod = 'PATCH';
        req.requestBody = Blob.valueOf(JSON.serialize(updateData));
        RestContext.request = req;
        RestContext.response = res;
        
        Test.startTest();
        LeadApiService.updateLead();
        Test.stopTest();
        
        System.assertEquals(404, res.statusCode, 'Should return 404 status code');
        
        String responseBody = res.responseBody.toString();
        LeadApiResponse response = (LeadApiResponse) JSON.deserialize(responseBody, LeadApiResponse.class);
        
        System.assertEquals(false, response.success, 'Response should indicate failure');
        System.assertEquals('Lead not found', response.message, 'Should have not found message');
        System.assertEquals('NOT_FOUND', response.errorCode, 'Should have correct error code');
    }
    
    @IsTest
    static void testUpdateLead_MissingId() {
        Map<String, Object> updateData = new Map<String, Object>{
            'FirstName' => 'John Updated'
        };
        
        RestRequest req = new RestRequest();
        RestResponse res = new RestResponse();
        req.requestURI = '/services/apexrest/leads/';
        req.httpMethod = 'PATCH';
        req.requestBody = Blob.valueOf(JSON.serialize(updateData));
        RestContext.request = req;
        RestContext.response = res;
        
        Test.startTest();
        LeadApiService.updateLead();
        Test.stopTest();
        
        System.assertEquals(400, res.statusCode, 'Should return 400 status code');
        
        String responseBody = res.responseBody.toString();
        LeadApiResponse response = (LeadApiResponse) JSON.deserialize(responseBody, LeadApiResponse.class);
        
        System.assertEquals(false, response.success, 'Response should indicate failure');
        System.assertEquals('Lead ID is required', response.message, 'Should have missing ID message');
        System.assertEquals('MISSING_ID', response.errorCode, 'Should have correct error code');
    }
    
    @IsTest
    static void testDeleteLead_Success() {
        Lead testLead = [SELECT Id FROM Lead LIMIT 1];
        
        RestRequest req = new RestRequest();
        RestResponse res = new RestResponse();
        req.requestURI = '/services/apexrest/leads/' + testLead.Id;
        req.httpMethod = 'DELETE';
        RestContext.request = req;
        RestContext.response = res;
        
        Test.startTest();
        LeadApiService.deleteLead();
        Test.stopTest();
        
        System.assertEquals(200, res.statusCode, 'Should return 200 status code');
        
        String responseBody = res.responseBody.toString();
        LeadApiResponse response = (LeadApiResponse) JSON.deserialize(responseBody, LeadApiResponse.class);
        
        System.assertEquals(true, response.success, 'Response should indicate success');
        System.assertEquals('Lead deleted successfully', response.message, 'Should have success message');
        
        List<Lead> leads = [SELECT Id FROM Lead WHERE Id = :testLead.Id];
        System.assertEquals(0, leads.size(), 'Lead should be deleted');
    }
    
    @IsTest
    static void testDeleteLead_NotFound() {
        RestRequest req = new RestRequest();
        RestResponse res = new RestResponse();
        req.requestURI = '/services/apexrest/leads/001000000000000';
        req.httpMethod = 'DELETE';
        RestContext.request = req;
        RestContext.response = res;
        
        Test.startTest();
        LeadApiService.deleteLead();
        Test.stopTest();
        
        System.assertEquals(404, res.statusCode, 'Should return 404 status code');
        
        String responseBody = res.responseBody.toString();
        LeadApiResponse response = (LeadApiResponse) JSON.deserialize(responseBody, LeadApiResponse.class);
        
        System.assertEquals(false, response.success, 'Response should indicate failure');
        System.assertEquals('Lead not found', response.message, 'Should have not found message');
        System.assertEquals('NOT_FOUND', response.errorCode, 'Should have correct error code');
    }
    
    @IsTest
    static void testDeleteLead_MissingId() {
        RestRequest req = new RestRequest();
        RestResponse res = new RestResponse();
        req.requestURI = '/services/apexrest/leads/';
        req.httpMethod = 'DELETE';
        RestContext.request = req;
        RestContext.response = res;
        
        Test.startTest();
        LeadApiService.deleteLead();
        Test.stopTest();
        
        System.assertEquals(400, res.statusCode, 'Should return 400 status code');
        
        String responseBody = res.responseBody.toString();
        LeadApiResponse response = (LeadApiResponse) JSON.deserialize(responseBody, LeadApiResponse.class);
        
        System.assertEquals(false, response.success, 'Response should indicate failure');
        System.assertEquals('Lead ID is required', response.message, 'Should have missing ID message');
        System.assertEquals('MISSING_ID', response.errorCode, 'Should have correct error code');
    }
    
    @IsTest
    static void testLeadApiResponse_Constructors() {
        LeadApiResponse response1 = new LeadApiResponse();
        System.assertEquals(false, response1.success, 'Default constructor should set success to false');
        System.assertEquals('', response1.message, 'Default constructor should set empty message');
        System.assertEquals('', response1.errorCode, 'Default constructor should set empty error code');
        
        LeadApiResponse response2 = new LeadApiResponse(true, 'test data', 'success message');
        System.assertEquals(true, response2.success, 'Should set success correctly');
        System.assertEquals('test data', response2.data, 'Should set data correctly');
        System.assertEquals('success message', response2.message, 'Should set message correctly');
        
        LeadApiResponse response3 = LeadApiResponse.createSuccess('test data', 'success');
        System.assertEquals(true, response3.success, 'Should create success response');
        
        LeadApiResponse response4 = LeadApiResponse.createError('error message', 'ERROR_CODE');
        System.assertEquals(false, response4.success, 'Should create error response');
        System.assertEquals('ERROR_CODE', response4.errorCode, 'Should set error code');
    }
}