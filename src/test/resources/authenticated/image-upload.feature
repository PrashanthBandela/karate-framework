Feature: Authenticated product image upload

  Background:
    * url apiURL
    * call read('classpath:helperFeatures/common.feature')

  Scenario: Upload an image to a new product
    * def name = 'karate-' + random_string(10)
    Given path 'products'
    And request { name: '#(name)', price: 2.79 }
    When method post
    Then status 201
    * def productId = response.id

    Given path 'products', productId, 'image'
    And header Authorization = java.lang.System.getenv('FRUIT_SHOP_AUTHORIZATION')
    And multipart file file = { read: 'classpath:testData/images.png', filename: 'images.png', contentType: 'image/png' }
    When method put
    Then status 200

    Given path 'products', productId, 'image'
    When method get
    Then status 200
    And match header Content-Type contains 'image/'

    Given path 'products', productId
    When method delete
    Then status 200
