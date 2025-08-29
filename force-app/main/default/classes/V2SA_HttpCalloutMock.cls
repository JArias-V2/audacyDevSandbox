/**
 * Mock class to be use in unit test, for the simulation of HTTP responses from an external source.
 */
global class V2SA_HttpCalloutMock implements HttpCalloutMock {
    private Integer statusCode;
    private String body;

    /**
     * Constructor
     * @param statusCode the status code for the response message.
     * @param body The body of the response message.
     * @return null
     */
    global V2SA_HttpCalloutMock(Integer statusCode, String body){
        this.statusCode = statusCode;
        this.body = body;
    }
    
    /**
     * Returns an HTTP response message built with the status code and body received in the constructor.
     * @param statusCode the status code for the response message.
     * @param body The body of the response message.
     * @return HTTPResponse
     */
    public HttpResponse respond(HttpRequest request) {
        HttpResponse response = new HTTPResponse();
        response.setStatusCode(statusCode);
        response.setBody(body);
        
        return response;
    }
}