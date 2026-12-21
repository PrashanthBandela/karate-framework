Feature: Fruit Shop overview and documentation

  Background:
    * url apiURL

  Scenario: API overview links to each collection and the documentation
    Given path '/'
    When method get
    Then status 200
    And match response.links contains { products_link: '#string', vendors_link: '#string', orders_link: '#string', customer_link: '#string' }
    And match response.description contains { openapi: '#string', swagger_ui: '#string' }

  Scenario: Retrieve the OpenAPI definition
    Given path 'api-docs'
    When method get
    Then status 200
    And match response contains 'Fruit Shop API'

  Scenario: Swagger UI redirects to its index
    * configure followRedirects = false
    Given path 'swagger-ui'
    When method get
    Then status 301
    And match header Location contains '/swagger-ui/index.html'

  Scenario: An unknown endpoint is rejected
    Given path 'not-a-real-resource'
    When method get
    Then status 404
