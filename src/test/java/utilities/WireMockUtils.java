package utilities;

import com.github.tomakehurst.wiremock.WireMockServer;

import static com.github.tomakehurst.wiremock.client.WireMock.*;

public class WireMockUtils {

    private static WireMockServer wireMockServer;

    public static void startServer() {

        wireMockServer = new WireMockServer(8089);
        wireMockServer.start();

        configureFor("localhost", 8089);
    }

    public static void mockAcceptedPayment() {

        wireMockServer.stubFor(
                post(urlEqualTo("/payments"))
                        .willReturn(
                                aResponse()
                                        .withStatus(200)
                                        .withHeader("Content-Type", "application/json")
                                        .withBody("""
                                                {
                                                  "status": "ACCEPTED",
                                                  "message": "Payment processed"
                                                }
                                                """)
                        )
        );
    }

    public static void mockRejectedPayment() {

        wireMockServer.stubFor(
                post(urlEqualTo("/payments"))
                        .willReturn(
                                aResponse()
                                        .withStatus(400)
                                        .withHeader("Content-Type", "application/json")
                                        .withBody("""
                                                {
                                                  "status": "RJCT",
                                                  "reasonCode": "AC01",
                                                  "message": "Invalid account number"
                                                }
                                                """)
                        )
        );
    }

    public static void mockServerError() {

        wireMockServer.stubFor(
                post(urlEqualTo("/payments"))
                        .willReturn(
                                aResponse()
                                        .withStatus(500)
                                        .withHeader("Content-Type", "application/json")
                                        .withBody("""
                                                {
                                                  "status": "ERROR",
                                                  "message": "Downstream service unavailable"
                                                }
                                                """)
                        )
        );
    }

    public static void stopServer() {

        if (wireMockServer != null) {
            wireMockServer.stop();
        }
    }
}