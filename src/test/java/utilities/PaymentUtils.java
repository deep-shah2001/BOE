package utilities;

import java.util.UUID;

public class PaymentUtils {

    public static String generatePaymentReference() {
        return "PAY-" + UUID.randomUUID();
    }
}