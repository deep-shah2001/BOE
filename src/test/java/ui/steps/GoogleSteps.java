package ui.steps;

import io.cucumber.java.After;
import io.cucumber.java.en.Given;
import io.cucumber.java.en.Then;
import io.cucumber.java.en.When;
import org.openqa.selenium.WebDriver;
import org.openqa.selenium.chrome.ChromeDriver;
import ui.GooglePage;

import java.util.Objects;

import static org.junit.jupiter.api.Assertions.assertTrue;

public class GoogleSteps {

//    private WebDriver driver;
    private GooglePage googlePage;

    @Given("I am on the Selenium homepage")
    public void iAmOnTheGoogleHomepage() {

        Hooks.driver.get("https://www.selenium.dev/selenium/web/web-form.html");

        googlePage = new GooglePage(Hooks.driver);

        googlePage.acceptCookiesIfPresent();
    }

//    @When("I search for {string}")
//    public void iSearchFor(String searchText) {
//
//        googlePage.search(searchText);
//    }

    @Then("the page title should contain {string}")
    public void thePageTitleShouldContain(String expectedText) {

        assertTrue(
                Objects.requireNonNull(Hooks.driver.getTitle()).contains(expectedText)
        );

    }

//    @After
////    public void closeBrowser() {
////
////        if (driver != null) {
////            driver.quit();
////        }
//    }
}