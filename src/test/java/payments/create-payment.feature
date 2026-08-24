@ignore
Feature: Reusable payment creation

  Scenario: Create a payment

    Given url baseUrl
    And path 'posts'

    And request payment

    When method post

    Then status 201

    * def createdPayment = response