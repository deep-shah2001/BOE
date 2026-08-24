package ui;

import org.openqa.selenium.By;
import org.openqa.selenium.WebDriver;

public class PaymentPage extends BasePage {

    private By referenceField = By.name("my-text");
    private By submitButton = By.cssSelector("button");
    private By confirmationMessage = By.id("message");

    public PaymentPage(WebDriver driver) {
        super(driver);
    }

    public void enterPaymentReference(String reference) {
        type(referenceField, reference);
    }

    public void submitForm() {
        click(submitButton);
    }

    public String getConfirmationMessage() {
        return waitForElement(confirmationMessage).getText();
    }
}