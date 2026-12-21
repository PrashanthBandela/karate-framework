Feature: Fruit Shop orders

  Background:
    * url apiURL

  Scenario: Create an order, read its items, purchase and cancel it
    Given path 'customers'
    And param limit = 1
    When method get
    Then status 200
    * def customerId = response.customers[0].id

    Given path 'products'
    And param limit = 1
    When method get
    Then status 200
    * def productId = response.products[0].id

    Given path 'customers', customerId, 'orders'
    And request { items: [{ product: '#(productId)', quantity: 1 }] }
    When method post
    Then status 201
    And match response contains { id: '#number', state: 'CREATED', customer: '#(customerId)' }
    * def orderId = response.id

    Given path 'orders', orderId
    When method get
    Then status 200
    And match response contains { id: '#(orderId)', state: 'CREATED' }

    Given path 'orders', orderId, 'items'
    When method get
    Then status 200
    And match response.items == '#array'
    And match response.items[0].quantity == 1

    Given path 'orders', orderId, 'actions', 'purchase'
    When method put
    Then status 200
    And match response.state == 'ORDERED'

    Given path 'orders', orderId, 'actions', 'cancel'
    When method put
    Then status 200
    And match response.state == 'CANCELED'

  Scenario: List orders
    Given path 'orders'
    And param limit = 2
    When method get
    Then status 200
    And match response.orders == '#array'
    And match response.meta.limit == 2

  Scenario: Reject invalid order pagination
    Given path 'orders'
    And param limit = 0
    When method get
    Then status 400

  Scenario Outline: Reject requests for a missing order
    Given path 'orders', 2147483647, <suffix>
    And request ''
    When method <method>
    Then status 404
    Examples:
      | suffix             | method |
      | ''                 | get    |
      | 'items'            | get    |
      | 'actions/purchase' | put    |
      | 'actions/cancel'   | put    |
