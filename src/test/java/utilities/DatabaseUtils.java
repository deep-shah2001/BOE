package utilities;

import java.math.BigDecimal;
import java.sql.*;
import java.util.HashMap;
import java.util.Map;

public class DatabaseUtils {

    private static final String URL =
            "jdbc:h2:mem:payments;DB_CLOSE_DELAY=-1";
    private static final String USER = "sa";
    private static final String PASSWORD = "";

    public static void setupDatabase() throws SQLException {

        try (Connection connection =
                     DriverManager.getConnection(URL, USER, PASSWORD);

             Statement statement = connection.createStatement()) {

            statement.execute("""
                    CREATE TABLE IF NOT EXISTS payments (
                        payment_reference VARCHAR(100) PRIMARY KEY,
                        amount DECIMAL(18,2),
                        currency VARCHAR(3),
                        status VARCHAR(20)
                    )
                    """);
        }
    }

    public static void insertPayment(
            String reference,
            double amount,
            String currency,
            String status) throws SQLException {

        String sql = """
                INSERT INTO payments
                (payment_reference, amount, currency, status)
                VALUES (?, ?, ?, ?)
                """;

        try (Connection connection =
                     DriverManager.getConnection(URL, USER, PASSWORD);

             PreparedStatement statement =
                     connection.prepareStatement(sql)) {

            statement.setString(1, reference);
            statement.setBigDecimal(2, BigDecimal.valueOf(amount));
            statement.setString(3, currency);
            statement.setString(4, status);

            statement.executeUpdate();
        }
    }

    public static Map<String, Object> getPayment(
            String reference) throws SQLException {

        String sql = """
                SELECT *
                FROM payments
                WHERE payment_reference = ?
                """;

        try (Connection connection =
                     DriverManager.getConnection(URL, USER, PASSWORD);

             PreparedStatement statement =
                     connection.prepareStatement(sql)) {

            statement.setString(1, reference);

            ResultSet result = statement.executeQuery();

            if (result.next()) {

                Map<String, Object> payment = new HashMap<>();

                payment.put(
                        "paymentReference",
                        result.getString("payment_reference"));

                payment.put(
                        "amount",
                        result.getBigDecimal("amount").toPlainString());

                payment.put(
                        "currency",
                        result.getString("currency"));

                payment.put(
                        "status",
                        result.getString("status"));

                return payment;
            }

            return null;
        }
    }

    public static void updatePaymentStatus(
            String reference,
            String newStatus) throws SQLException {

        String sql = """
            UPDATE payments
            SET status = ?
            WHERE payment_reference = ?
            """;

        try (Connection connection =
                     DriverManager.getConnection(URL, USER, PASSWORD);

             PreparedStatement statement =
                     connection.prepareStatement(sql)) {

            statement.setString(1, newStatus);
            statement.setString(2, reference);

            statement.executeUpdate();
        }
    }
}