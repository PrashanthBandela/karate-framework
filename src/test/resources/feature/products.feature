Feature: Fruit Shop products

  Background:
    * url apiURL
    * call read('classpath:helperFeatures/common.feature')

  Scenario: List, paginate and filter products
    Given path 'products'
    And param limit = 2
    And param sort = 'name'
    And param order = 'asc'
    When method get
    Then status 200
    And match response.meta.limit == 2
    And match response.products == '#array'
    And assert response.products.length <= 2

    Given path 'products'
    And param name = 'Banana'
    When method get
    Then status 200
    And match response.products == '#array'
    And match each response.products contains { name: '#string', self_link: '#string' }

  Scenario: Create, retrieve, update, patch and delete a product
    * def name = 'karate-' + random_string(10)
    Given path 'products'
    And request { name: '#(name)', price: 2.79 }
    When method post
    Then status 201
    And match response contains { id: '#number', name: '#(name)', price: 2.79 }
    * def productId = response.id

    Given path 'products', productId
    When method get
    Then status 200
    And match response contains { id: '#(productId)', name: '#(name)', price: 2.79 }

    Given path 'products', productId
    And request { name: '#(name)', price: 3.49 }
    When method put
    Then status 200
    And match response contains { id: '#(productId)', price: 3.49 }

    Given path 'products', productId
    And request { price: 4.25 }
    When method patch
    Then status 200
    And match response contains { id: '#(productId)', price: 4.25 }

    Given path 'products', productId
    When method delete
    Then status 200

    Given path 'products', productId
    When method get
    Then status 404

  Scenario: Get a product image
    Given path 'products', 1, 'image'
    When method get
    Then status 200
    And match header Content-Type contains 'image/'

  Scenario: Reject invalid product input and pagination
    Given path 'products'
    And request { name: 'invalid', price: -1 }
    When method post
    Then status 400

    Given path 'products'
    And param limit = 0
    When method get
    Then status 400

  Scenario Outline: Unknown product is rejected for each operation
    Given path 'products', 2147483647
    And request <body>
    When method <method>
    Then status 404
    Examples:
      | method | body                              |
      | put    | { name: 'missing', price: 1.99 } |
      | patch  | { price: 1.99 }                  |
      | delete | ''                               |

  Scenario: Missing product image is rejected
    Given path 'products', 2147483647, 'image'
    When method get
    Then status 404

  Scenario: Image upload requires an Authorization header
    Given path 'products', 1, 'image'
    And multipart file file = { read: 'classpath:testData/images.png', filename: 'images.png', contentType: 'image/png' }
    When method put
    Then status 400
    And match response.status == 400
