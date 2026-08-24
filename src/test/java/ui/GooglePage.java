package ui;

import org.openqa.selenium.By;
import org.openqa.selenium.WebDriver;
import org.openqa.selenium.WebElement;

import java.util.List;

public class GooglePage extends BasePage {

    private By searchBox = By.id("APjFqb");
    private By acceptAllButton =
            By.xpath("//div[text()='Accept all']");
    private By textBox = By.name("my-text");
    private By submitButton = By.cssSelector("button");
    private By confirmationMessage = By.id("message");

    public GooglePage(WebDriver driver) {
        super(driver);
    }

    public void acceptCookiesIfPresent() {

        List<WebElement> buttons =
                driver.findElements(acceptAllButton);

        if (!buttons.isEmpty() && buttons.getFirst().isDisplayed()) {
            buttons.getFirst().click();
        }
    }

    public void search(String searchText) {

        type(searchBox, searchText);

        waitForElement(searchBox).submit();
    }

    public void enterReference(String reference) {
        type(textBox, reference);
    }

    public void submit() {
        click(submitButton);
    }

    public String getConfirmationMessage() {
        return waitForElement(confirmationMessage).getText();
    }


}