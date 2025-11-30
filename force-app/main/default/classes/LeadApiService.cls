@RestResource(urlMapping='/leads/*')
global class LeadApiService {
    
    @HttpGet
    global static void getLeadById() {
        RestResponse res = RestContext.response;
        res.addHeader('Content-Type', 'application/json');
        
        try {
            String leadId = getLeadIdFromUrl();
            
            if (String.isBlank(leadId)) {
                res.statusCode = 400;
                res.responseBody = Blob.valueOf(JSON.serialize(
                    LeadApiResponse.createError('Lead ID is required', 'MISSING_ID')
                ));
                return;
            }
            
            List<Lead> leads = [
                SELECT Id, FirstName, LastName, Email, Company, Phone, LeadSource, Status, 
                       CreatedDate, LastModifiedDate
                FROM Lead 
                WHERE Id = :leadId 
                LIMIT 1
            ];
            
            if (leads.isEmpty()) {
                res.statusCode = 404;
                res.responseBody = Blob.valueOf(JSON.serialize(
                    LeadApiResponse.createError('Lead not found', 'NOT_FOUND')
                ));
                return;
            }
            
            res.statusCode = 200;
            res.responseBody = Blob.valueOf(JSON.serialize(
                LeadApiResponse.createSuccess(leads[0], 'Lead retrieved successfully')
            ));
            
        } catch (Exception e) {
            res.statusCode = 500;
            res.responseBody = Blob.valueOf(JSON.serialize(
                LeadApiResponse.createError('Internal server error: ' + e.getMessage(), 'INTERNAL_ERROR')
            ));
        }
    }
    
    @HttpPost
    global static void createLead() {
        RestRequest req = RestContext.request;
        RestResponse res = RestContext.response;
        res.addHeader('Content-Type', 'application/json');
        
        try {
            String requestBody = req.requestBody.toString();
            
            if (String.isBlank(requestBody)) {
                res.statusCode = 400;
                res.responseBody = Blob.valueOf(JSON.serialize(
                    LeadApiResponse.createError('Request body is required', 'MISSING_BODY')
                ));
                return;
            }
            
            Map<String, Object> leadData = (Map<String, Object>) JSON.deserializeUntyped(requestBody);
            
            String lastName = (String) leadData.get('LastName');
            String company = (String) leadData.get('Company');
            
            if (String.isBlank(lastName) || String.isBlank(company)) {
                res.statusCode = 400;
                res.responseBody = Blob.valueOf(JSON.serialize(
                    LeadApiResponse.createError('LastName and Company are required fields', 'VALIDATION_ERROR')
                ));
                return;
            }
            
            Lead newLead = new Lead();
            newLead.LastName = lastName;
            newLead.Company = company;
            
            if (leadData.containsKey('FirstName')) {
                newLead.FirstName = (String) leadData.get('FirstName');
            }
            if (leadData.containsKey('Email')) {
                newLead.Email = (String) leadData.get('Email');
            }
            if (leadData.containsKey('Phone')) {
                newLead.Phone = (String) leadData.get('Phone');
            }
            if (leadData.containsKey('LeadSource')) {
                newLead.LeadSource = (String) leadData.get('LeadSource');
            }
            
            insert newLead;
            
            res.statusCode = 201;
            res.responseBody = Blob.valueOf(JSON.serialize(
                LeadApiResponse.createSuccess(
                    new Map<String, String>{'Id' => newLead.Id}, 
                    'Lead created successfully'
                )
            ));
            
        } catch (DmlException e) {
            res.statusCode = 400;
            res.responseBody = Blob.valueOf(JSON.serialize(
                LeadApiResponse.createError('Data validation error: ' + e.getMessage(), 'DML_ERROR')
            ));
        } catch (JSONException e) {
            res.statusCode = 400;
            res.responseBody = Blob.valueOf(JSON.serialize(
                LeadApiResponse.createError('Invalid JSON format: ' + e.getMessage(), 'JSON_ERROR')
            ));
        } catch (Exception e) {
            res.statusCode = 500;
            res.responseBody = Blob.valueOf(JSON.serialize(
                LeadApiResponse.createError('Internal server error: ' + e.getMessage(), 'INTERNAL_ERROR')
            ));
        }
    }
    
    @HttpPatch
    global static void updateLead() {
        RestRequest req = RestContext.request;
        RestResponse res = RestContext.response;
        res.addHeader('Content-Type', 'application/json');
        
        try {
            String leadId = getLeadIdFromUrl();
            
            if (String.isBlank(leadId)) {
                res.statusCode = 400;
                res.responseBody = Blob.valueOf(JSON.serialize(
                    LeadApiResponse.createError('Lead ID is required', 'MISSING_ID')
                ));
                return;
            }
            
            String requestBody = req.requestBody.toString();
            
            if (String.isBlank(requestBody)) {
                res.statusCode = 400;
                res.responseBody = Blob.valueOf(JSON.serialize(
                    LeadApiResponse.createError('Request body is required', 'MISSING_BODY')
                ));
                return;
            }
            
            List<Lead> leads = [SELECT Id FROM Lead WHERE Id = :leadId LIMIT 1];
            
            if (leads.isEmpty()) {
                res.statusCode = 404;
                res.responseBody = Blob.valueOf(JSON.serialize(
                    LeadApiResponse.createError('Lead not found', 'NOT_FOUND')
                ));
                return;
            }
            
            Map<String, Object> leadData = (Map<String, Object>) JSON.deserializeUntyped(requestBody);
            Lead leadToUpdate = leads[0];
            
            if (leadData.containsKey('FirstName')) {
                leadToUpdate.FirstName = (String) leadData.get('FirstName');
            }
            if (leadData.containsKey('LastName')) {
                leadToUpdate.LastName = (String) leadData.get('LastName');
            }
            if (leadData.containsKey('Email')) {
                leadToUpdate.Email = (String) leadData.get('Email');
            }
            if (leadData.containsKey('Company')) {
                leadToUpdate.Company = (String) leadData.get('Company');
            }
            if (leadData.containsKey('Phone')) {
                leadToUpdate.Phone = (String) leadData.get('Phone');
            }
            if (leadData.containsKey('LeadSource')) {
                leadToUpdate.LeadSource = (String) leadData.get('LeadSource');
            }
            
            update leadToUpdate;
            
            res.statusCode = 200;
            res.responseBody = Blob.valueOf(JSON.serialize(
                LeadApiResponse.createSuccess(null, 'Lead updated successfully')
            ));
            
        } catch (DmlException e) {
            res.statusCode = 400;
            res.responseBody = Blob.valueOf(JSON.serialize(
                LeadApiResponse.createError('Data validation error: ' + e.getMessage(), 'DML_ERROR')
            ));
        } catch (JSONException e) {
            res.statusCode = 400;
            res.responseBody = Blob.valueOf(JSON.serialize(
                LeadApiResponse.createError('Invalid JSON format: ' + e.getMessage(), 'JSON_ERROR')
            ));
        } catch (Exception e) {
            res.statusCode = 500;
            res.responseBody = Blob.valueOf(JSON.serialize(
                LeadApiResponse.createError('Internal server error: ' + e.getMessage(), 'INTERNAL_ERROR')
            ));
        }
    }
    
    @HttpDelete
    global static void deleteLead() {
        RestResponse res = RestContext.response;
        res.addHeader('Content-Type', 'application/json');
        
        try {
            String leadId = getLeadIdFromUrl();
            
            if (String.isBlank(leadId)) {
                res.statusCode = 400;
                res.responseBody = Blob.valueOf(JSON.serialize(
                    LeadApiResponse.createError('Lead ID is required', 'MISSING_ID')
                ));
                return;
            }
            
            List<Lead> leads = [SELECT Id FROM Lead WHERE Id = :leadId LIMIT 1];
            
            if (leads.isEmpty()) {
                res.statusCode = 404;
                res.responseBody = Blob.valueOf(JSON.serialize(
                    LeadApiResponse.createError('Lead not found', 'NOT_FOUND')
                ));
                return;
            }
            
            delete leads[0];
            
            res.statusCode = 200;
            res.responseBody = Blob.valueOf(JSON.serialize(
                LeadApiResponse.createSuccess(null, 'Lead deleted successfully')
            ));
            
        } catch (DmlException e) {
            res.statusCode = 500;
            res.responseBody = Blob.valueOf(JSON.serialize(
                LeadApiResponse.createError('Error deleting lead: ' + e.getMessage(), 'DML_ERROR')
            ));
        } catch (Exception e) {
            res.statusCode = 500;
            res.responseBody = Blob.valueOf(JSON.serialize(
                LeadApiResponse.createError('Internal server error: ' + e.getMessage(), 'INTERNAL_ERROR')
            ));
        }
    }
    
    private static String getLeadIdFromUrl() {
        RestRequest req = RestContext.request;
        String requestUri = req.requestURI;
        
        String[] uriParts = requestUri.split('/');
        
        if (uriParts.size() > 0) {
            String lastPart = uriParts[uriParts.size() - 1];
            if (String.isNotBlank(lastPart) && lastPart != 'leads') {
                return lastPart;
            }
        }
        
        return null;
    }
}