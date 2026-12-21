Feature: Fruit Shop vendors

  Background:
    * url apiURL
    * call read('classpath:helperFeatures/common.feature')

  Scenario: Create a vendor, update it and associate a product
    * def name = 'karate-' + random_string(10)
    Given path 'vendors'
    And request { name: '#(name)' }
    When method post
    Then status 201
    And match response contains { id: '#number', name: '#(name)' }
    * def vendorId = response.id

    Given path 'vendors', vendorId
    When method get
    Then status 200
    And match response contains { id: '#(vendorId)', name: '#(name)' }

    * def updated = name + '-updated'
    Given path 'vendors', vendorId
    And request { name: '#(updated)' }
    When method put
    Then status 200
    And match response contains { id: '#(vendorId)', name: '#(updated)' }

    Given path 'products'
    And param limit = 1
    When method get
    Then status 200
    And match response.products[0].id == '#number'
    * def productId = response.products[0].id

    Given path 'vendors', vendorId, 'products', productId
    When method put
    Then status 200

    Given path 'vendors', vendorId, 'products'
    When method get
    Then status 200
    And match response.products == '#array'
    And match response.products[*].id contains productId

  Scenario: List vendors
    Given path 'vendors'
    And param limit = 2
    When method get
    Then status 200
    And match response.vendors == '#array'
    And match response.meta.limit == 2

  Scenario: Reject invalid vendor input
    Given path 'vendors'
    And request {}
    When method post
    Then status 400

  Scenario: Reject invalid vendor pagination
    Given path 'vendors'
    And param limit = 0
    When method get
    Then status 400

  Scenario Outline: Reject requests for a missing vendor
    Given path 'vendors', 2147483647, <suffix>
    And request <body>
    When method <method>
    Then status 404
    Examples:
      | method | suffix         | body                |
      | get    | ''             | ''                  |
      | put    | ''             | { name: 'missing' } |
      | get    | 'products'     | ''                  |
      | put    | 'products/1'   | ''                  |
