package ui.steps;

import io.cucumber.java.en.Given;
import io.cucumber.java.en.Then;
import io.cucumber.java.en.When;
import ui.PaymentPage;

import static org.junit.jupiter.api.Assertions.assertEquals;

public class PaymentSteps {

    private PaymentPage paymentPage;

    @Given("I am on the payment form")
    public void iAmOnThePaymentForm() {

        Hooks.driver.get(
                "https://www.selenium.dev/selenium/web/web-form.html"
        );

        paymentPage = new PaymentPage(Hooks.driver);
    }

    @When("I enter payment reference {string}")
    public void iEnterPaymentReference(String reference) {

        paymentPage.enterPaymentReference(reference);
    }

    @When("I submit the form")
    public void iSubmitTheForm() {

        paymentPage.submitForm();
    }

    @Then("I should see {string}")
    public void iShouldSee(String expectedMessage) {

        assertEquals(
                expectedMessage,
                paymentPage.getConfirmationMessage()
        );
    }
}

