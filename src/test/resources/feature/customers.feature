Feature: Fruit Shop customers

  Background:
    * url apiURL

  Scenario: List customers and retrieve a customer's details and orders
    Given path 'customers'
    And param limit = 1
    When method get
    Then status 200
    And match response.customers[0].id == '#number'
    * def customerId = response.customers[0].id

    Given path 'customers', customerId
    When method get
    Then status 200
    And match response contains { firstname: '#string', lastname: '#string' }

    Given path 'customers', customerId, 'orders'
    When method get
    Then status 200
    And match response.orders == '#array'

  Scenario: A missing customer has no orders
    Given path 'customers', 2147483647, 'orders'
    When method get
    Then status 200
    And match response.orders == []
    And match response.meta.count == 0

  Scenario: Reject invalid customer pagination
    Given path 'customers'
    And param limit = 0
    When method get
    Then status 400

  Scenario Outline: Reject requests for a missing customer
    Given path 'customers', 2147483647, <suffix>
    And request <body>
    When method <method>
    Then status 404
    Examples:
      | suffix   | method | body                                     |
      | ''       | get    | ''                                       |
      | 'orders' | post   | { items: [{ product: 1, quantity: 1 }] } |
