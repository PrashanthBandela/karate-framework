Feature: Test User API

  Background:
    * karate.log('Feature: Test User API')
    * url apiURL
    * call read('classpath:helperFeatures/common.feature')
    * def name = 'hardwareandro-'+random_string(10)


  Scenario: Get all employee data
    Given url apiURL
    And path 'employees'
    When method GET
    Then status 200
    And match $.status == 'success'

  Scenario: Create new record in database
    Given url apiURL
    And path 'create'
    And request {"name":"#(name)","salary":"123","age":"24"}
    When method post
    Then status 200
    And match $.status == 'success'


  Scenario: Get a single employee data
    Given url apiURL
    And path 'employee/24'
    When method get
    Then status 200
    And match $.status == 'success'
    * print response


  Scenario: Create new record in database and get the employee data

    * def requestBody = read('classpath:testData/data.json')

    Given url apiURL
    And path 'create'
    And request requestBody
    When method post
    Then status 200
    And match $.status == 'success'
    * def empId = $.data.id
    * print response

    Given url apiURL
    And path 'employee/' + empId
    When method get
    Then status 200
    And match $.status == 'success'
