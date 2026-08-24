Feature: Payment form

  Scenario: Submit a payment reference
    Given I am on the payment form
    When I enter payment reference "PAY-10001"
    And I submit the form
    Then I should see "Received!"

  @ui @payment
  Scenario Outline: Submit different payment references

    Given I am on the payment form
    When I enter payment reference "<reference>"
    And I submit the form
    Then I should see "Received!"

    Examples:
      | reference   |
      | PAY-10001   |
      | PAY-20002   |
      | PAY-30003   |