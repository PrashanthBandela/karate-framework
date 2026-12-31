<div align="center">

# Karate API Test Framework

**Readable API tests. Reusable building blocks. Actionable reports.**

A Java and Maven starter framework for testing the [Predic8 Fruit Shop API](https://api.predic8.de/api-docs/ui/fruit-shop-api-v2-2-0) with [Karate](https://github.com/karatelabs/karate).

![Java](https://img.shields.io/badge/Java-21-ED8B00?logo=openjdk&logoColor=white)
![Karate](https://img.shields.io/badge/Karate-2.1.5-FF6B35)
![Maven](https://img.shields.io/badge/Build-Maven-C71A36?logo=apachemaven&logoColor=white)
![JUnit](https://img.shields.io/badge/Runner-JUnit%206-25A162?logo=junit5&logoColor=white)
[![Karate tests](https://github.com/PrashanthBandela/karate-framework/actions/workflows/karate-tests.yml/badge.svg)](https://github.com/PrashanthBandela/karate-framework/actions/workflows/karate-tests.yml)
[![GitHub Pages report](https://img.shields.io/badge/GitHub%20Pages-Report-222?logo=github)](https://prashanthbandela.github.io/karate-framework/)

### [VIEW THE LIVE KARATE REPORT](https://prashanthbandela.github.io/karate-framework/)

[![View Karate report](https://img.shields.io/badge/VIEW_LIVE-KARATE_REPORT-FF6B35?style=for-the-badge&logo=githubpages&logoColor=white)](https://prashanthbandela.github.io/karate-framework/)

</div>

## Prerequisites

- Network access to Maven repositories and `https://api.predic8.de`.

## Software used and installation

| Software | What it does here | Install |
| --- | --- | --- |
| Java 21 JDK | Compiles and runs the test framework. | Download a JDK from [Eclipse Temurin](https://adoptium.net/temurin/releases/), set `JAVA_HOME`, and add its `bin` folder to `PATH`. |
| Apache Maven 3.8.1+ | Builds the project, downloads dependencies, and starts the test runner. | Follow the [Maven installation guide](https://maven.apache.org/install.html), add Maven's `bin` folder to `PATH`, and verify with `mvn -version`. |
| Karate | Reads the feature files, sends API requests, and checks responses. | Karate is declared in `pom.xml` and Maven installs it automatically; no separate download is required. |
| JUnit 6 | Discovers and runs the Karate test suites. | JUnit is also managed by `pom.xml`; no separate install is required. |

Install Java and Maven, open a new terminal, and verify `java -version` and
`mvn -version` before running the test command below.

The tests call a **live, shared third-party demo API**. They create, update and delete products, create and update vendors, and create, purchase and cancel orders for existing demo customers. Predic8 states that its demo data resets automatically; vendor and order records may remain until reset because the API does not expose a delete operation for them. Do not send sensitive data.

## Run

From the project directory:

```powershell
mvn clean test
```

Run only the main Fruit Shop suite with `mvn test "-Dtest=KarateRunnerTest"`. The default `dev` and `-Denv=qa` configurations both use `https://api.predic8.de/shop/v2`.

To target a compatible test server instead, set the `apiURL` system property, for example `mvn test "-DapiURL=http://localhost:8080/shop/v2"`. Only use a server where these write operations are permitted.

### Authenticated image upload

The positive image-upload test is skipped unless `FRUIT_SHOP_AUTHORIZATION` is set to a valid Authorization header value for the demo API. Obtain credentials from the API provider; do not commit them. For example, set the environment variable securely in your shell and run:

```powershell
mvn test "-Dtest=AuthenticatedUploadTest"
```

The test creates its own product, uploads an image, reads the image and deletes the product on success. A failure before deletion can leave that product until the demo resets. The main suite independently checks that an upload without Authorization is rejected.

The existing optional `AccessToken.otp()` TOTP utility reads the `TOTP_SECRET` Java system property. `DecodeJWT.decodeJWT(token, index)` decodes a JWT segment; it does not verify its signature or authenticity. Neither utility is required by the Fruit Shop scenarios.

## Architecture

```mermaid
flowchart TD
    A["mvn test"] --> B["JUnit 6 / Maven Surefire"]
    B --> C["KarateRunnerTest"]
    B --> D["AuthenticatedUploadTest<br/>only with credentials"]
    C --> E["Karate feature suites"]
    E --> F["Overview / Products / Vendors"]
    E --> G["Customers / Orders"]
    D --> H["Authenticated image upload"]
    E --> I["karate-config.js<br/>API URL and environment"]
    H --> I
    F --> J["Predic8 Fruit Shop API<br/>live HTTPS service"]
    G --> J
    H --> J
    C --> K["Karate, Cucumber and merged JSON reports"]
    D --> L["Authenticated upload report"]
    M["OpenAPI YAML snapshot"] -. "documents" .-> J
```

## API specification and coverage

- [Swagger UI supplied by Predic8](https://api.predic8.de/api-docs/ui/fruit-shop-api-v2-2-0)
- [OpenAPI YAML supplied by Predic8](https://api.predic8.de/api-docs/fruit-shop-api-v2-2-0)
- [OpenAPI YAML snapshot in this project](src/test/resources/openapi/fruit-shop-api-v2-2-0.yaml)

| Feature | Positive coverage | Negative coverage |
|---|---|---|
| `overview.feature` | Overview, API documentation, Swagger UI redirect | Unknown route |
| `products.feature` | List/filter, create, get, update, patch, delete and image retrieval | Invalid product/pagination, missing products and images, upload without Authorization |
| `vendors.feature` | List, create, get, update, associate and list products | Invalid input and missing vendor operations |
| `customers.feature` | List/get customers and customer orders | Invalid pagination and missing customers |
| `orders.feature` | List/get orders, create order, order items, purchase and cancel | Invalid pagination and missing orders |
| `authenticated/image-upload.feature` | Authenticated image upload and retrieval | Requires credentials and is skipped when absent |

The public API may change independently of this project. At the time of implementation, a nonexistent customer's orders endpoint returned an empty list with HTTP 200; the test records that observed behavior. The API's `/swagger-ui` endpoint returns a redirect whose target was unavailable; use the Predic8 Swagger UI link above instead.

## Project layout

- `pom.xml`: dependencies, Java version and Maven plugins.
- `src/test/resources/feature/`: Fruit Shop scenarios.
- `src/test/resources/authenticated/`: credential-gated image upload scenario.
- `src/test/resources/openapi/`: checked-in OpenAPI snapshot.
- `src/test/resources/karate-config.js`: environment and API URL.
- `src/test/resources/helperFeatures/common.feature`: shared JavaScript helpers.
- `src/main/java/javaFiles/`: optional TOTP and JWT utilities.

## Reports and troubleshooting

The runner executes feature scenarios in parallel and generates:

| Output | Location |
|---|---|
| Karate HTML | `target/karate-reports/karate-summary.html` |
| Cucumber HTML | `target/cucumber-html-reports/overview-features.html` |
| Merged Cucumber JSON | `target/karateMergedReport.json` |
| Authenticated upload Karate HTML | `target/karate-upload-reports/karate-summary.html` |
| Test log | `target/karate.log` |
| Maven results | `target/surefire-reports/` |

Reports may contain request and response data; handle them appropriately. If tests fail, check API availability, connectivity, demo resets and `mvn -version`. For the authenticated test, check the supplied credentials and whether JUnit reported it as skipped.

### GitHub Actions workflow

[`karate-tests.yml`](.github/workflows/karate-tests.yml) runs via **Actions →
Karate tests → Run workflow** because the suite modifies the shared demo API.
The `karate-tests-and-report` job runs Maven in the `integration` environment
without image-upload credentials and uploads available reports as the
`karate-test-results` artifact, even after test failure. Approve the environment
if required. The `deploy-karate-report` job publishes a generated native
report from default-branch manual runs, including after failed tests. Enable
**Settings → Pages → Source: GitHub Actions** before the first deployment.
Karate's report preserves scenario steps and HTTP details; Pages can be public,
so use only non-sensitive test data.
