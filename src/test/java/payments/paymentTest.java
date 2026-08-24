//package payments;
//
//import io.karatelabs.core.Runner;
//import io.karatelabs.core.SuiteResult;
//import org.junit.jupiter.api.Test;
//
//import static org.junit.jupiter.api.Assertions.assertTrue;
//
//class PaymentTest {
//
//    @Test
//    void testPayments() {
//
//        SuiteResult result = Runner
//                .path("classpath:payments/payment.feature")
//                .outputHtmlReport(true)
//                .parallel(1);
//
//        assertTrue(result.isPassed());
//    }
//}