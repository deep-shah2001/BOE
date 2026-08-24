package ui;

import org.junit.jupiter.api.Test;
import org.openqa.selenium.WebDriver;
import org.openqa.selenium.chrome.ChromeDriver;

import static org.junit.jupiter.api.Assertions.assertTrue;

public class PaymentUITest {

    @Test
    void testPaymentForm() {

        WebDriver driver = new ChromeDriver();

        try {

            driver.get("https://www.selenium.dev/selenium/web/web-form.html");

            GooglePage googlePage =
                    new GooglePage(driver);

            googlePage.acceptCookiesIfPresent();

//            googlePage.search("Selenium Test");
        } finally {

            driver.quit();
        }
    }
}