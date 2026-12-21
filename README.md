<div align="center">

# Karate API Test Framework

**Readable API tests. Reusable building blocks. Actionable reports.**

A Java and Maven starter framework for testing REST APIs with [Karate](https://github.com/karatelabs/karate).

![Java](https://img.shields.io/badge/Java-17-ED8B00?logo=openjdk&logoColor=white)
![Karate](https://img.shields.io/badge/Karate-1.4.1-FF6B35)
![Maven](https://img.shields.io/badge/Build-Maven-C71A36?logo=apachemaven&logoColor=white)
![JUnit](https://img.shields.io/badge/Runner-JUnit%205-25A162?logo=junit5&logoColor=white)

[Quick start](#quick-start) &nbsp;|&nbsp; [Architecture](#architecture) &nbsp;|&nbsp; [Test catalog](#test-catalog) &nbsp;|&nbsp; [Reports](#reports--logs) &nbsp;|&nbsp; [Troubleshooting](#troubleshooting)

</div>

---

## At a glance

This project exercises the [Dummy REST API Example](https://dummy.restapiexample.com/) employee endpoints using Karate feature files. Maven runs a JUnit 5 entry point, which executes the features in parallel and produces Karate and Cucumber reports.

> **Before you run:** This is a live, third-party demo API, not a local mock. Internet access and API availability are required. The suite sends real HTTP requests, including POST requests, and uses an unencrypted `http://` URL. Do not send sensitive data to it.

## Quick start

### 1. Prerequisites

- **JDK 17** configured as `JAVA_HOME`; the Maven compiler targets Java 17.
- **Maven 3.8.1 or later** available on `PATH`. There is no Maven wrapper in this repository.
- Network access to Maven repositories for dependencies and to the demo API for tests.
- An IDE such as IntelliJ IDEA is optional; a Karate plugin can help with feature-file editing.

Confirm your tools:

```shell
java -version
mvn -version
```

### 2. Clone and run

```shell
git clone https://github.com/PrashanthBandela/karate-framework.git
cd karate-framework
mvn clean test
```

The default environment is `dev`. Maven downloads dependencies on the first run. A nonzero exit indicates a build or test failure; see [Troubleshooting](#troubleshooting) for known limitations of this example suite.

### 3. Explore the results

Open `target/karate-reports/karate-summary.html` for the Karate report or `target/cucumber-html-reports/overview-features.html` for the Cucumber report. Reports are generated during the test run and are not committed.

## Architecture

```mermaid
flowchart TD
    A["mvn test"] --> B["JUnit 5: KarateRunnerTest"]
    B --> C["Karate runner<br/>classpath:feature/ · 16 threads"]
    C --> D["karate-config.js<br/>environment and API URL"]
    C --> E["testAPI.feature<br/>employee API scenarios"]
    E --> F["common.feature<br/>shared JavaScript helpers"]
    E --> G["testData/data.Json<br/>request fixture"]
    E --> H["Public employee API<br/>GET and POST over HTTP"]
    B --> I["target/<br/>Karate + Cucumber reports"]
    J["Java utilities<br/>AccessToken · DecodeJWT"] -. "available for feature files" .-> E
```

The Java utilities are available to features, but the current employee scenarios do not call them. The fixture is referenced with different capitalization in the feature; see the [case-sensitivity note](#troubleshooting).

### Project layout

```text
karate-framework/
├── pom.xml                                 # Dependencies, Java version and Maven plugins
├── src/
│   ├── main/java/javaFiles/
│   │   ├── AccessToken.java                 # Optional TOTP generator
│   │   └── DecodeJWT.java                  # Optional JWT segment decoder
│   └── test/
│       ├── java/KarateRunnerTest.java       # Parallel runner and report generation
│       └── resources/
│           ├── karate-config.js            # Environment and base URL
│           ├── logback-test.xml            # Console and file logging
│           ├── feature/testAPI.feature     # Employee API scenarios
│           ├── helperFeatures/common.feature # Reusable Karate helpers
│           └── testData/
│               ├── data.Json               # Employee request body
│               └── images.png              # Generic image fixture; not used by current tests
└── target/                                 # Generated build output; created when run
```

### How a run flows

1. Maven Surefire discovers `KarateRunnerTest`.
2. The runner executes features under `classpath:feature/` with up to **16 threads** and enables Cucumber JSON output.
3. Each scenario loads `karate-config.js`, then its feature background calls `common.feature` and creates a randomized name.
4. The scenarios send requests and assert responses. The runner generates reports and fails the JUnit test if Karate reports failures.

## Test catalog

All four scenarios live in [`testAPI.feature`](src/test/resources/feature/testAPI.feature). Each checks HTTP **200** and response `status == 'success'`; they do not validate the full response schema or compare returned employee fields.

| Scenario | Requests | What it exercises |
|---|---|---|
| **Get all employee data** | `GET employees` | Retrieves the employee collection and checks the success status. |
| **Create new record in database** | `POST create` | Sends a generated name with salary `123` and age `24`; checks the success status. |
| **Get a single employee data** | `GET employee/24` | Requests employee ID `24`, checks the success status, and prints the response. |
| **Create new record in database and get the employee data** | `POST create` → `GET employee/{id}` | Reads a JSON request fixture, extracts `data.id` from the create response, then requests that ID and checks both success statuses. |

The last scenario depends on both the fixture path and the API's behavior after creation. The suite has **no active cleanup**, and a successful POST response does not itself prove that the public demo API persists a record for the subsequent GET.

## Run commands

Run these from the repository root:

| Purpose | Command |
|---|---|
| Clean build and run the complete suite | `mvn clean test` |
| Run without cleaning previous output | `mvn test` |
| Select the JUnit runner explicitly | `mvn test "-Dtest=KarateRunnerTest"` |
| Run with the dev configuration | `mvn clean test "-Denv=dev"` |
| Run with the QA configuration | `mvn clean test "-Denv=qa"` |

In an IDE, import the project as Maven and run `KarateRunnerTest`, or create a Maven run configuration with `clean test` as the command line.

The runner currently selects the entire `feature/` directory; it does not expose a documented command-line selector for individual scenarios. To experiment with tags, add tags to scenarios and enable/configure the commented `.tags(...)` call in `KarateRunnerTest`. The merged-report helper also has a fixed list of feature names, so keep `services()` in sync when adding or renaming features.

## Configuration

[`karate-config.js`](src/test/resources/karate-config.js) reads the Java system property **`env`**, not `karate.env`. If omitted, it selects `dev`.

| `-Denv` | Current `apiURL` |
|---|---|
| omitted or `dev` | `http://dummy.restapiexample.com/api/v1/` |
| `qa` | `http://dummy.restapiexample.com/api/v1/` |

Both named environments currently point to the same API. To target a different service, edit the appropriate `apiURL` in `karate-config.js`; there is no separate base-URL command-line override implemented. Other environment names are not configured. Authentication setup in that file is commented out and references a feature that is not present.

## Shared helpers and test data

[`common.feature`](src/test/resources/helperFeatures/common.feature) is marked `@ignore` so it is used as a called helper rather than a standalone test. It defines `random_string`, `dateGenerator` (epoch milliseconds offset by days), `timestamp`, `b64encode_str` (URL-safe Base64 without padding), `randomUUID`, and `sleep`. The employee feature currently uses `random_string` in its background.

The sample request fixture [`data.Json`](src/test/resources/testData/data.Json) contains a name, salary and age. The fourth scenario reads it through the classpath; correct the capitalization described below before running on a case-sensitive filesystem.

Optional Java utilities in `src/main/java/javaFiles/`:

- **`AccessToken.otp()`** generates a TOTP using the `TOTP_SECRET` Java system property. No current scenario calls it; supply a secret securely if you integrate it, and do not commit secrets.
- **`DecodeJWT.decodeJWT(token, index)`** Base64-decodes the selected JWT segment (`0` header, `1` payload, `2` signature). Decoding does **not** verify the token's signature or authenticity. No current scenario calls it.

## Reports & logs

| Output | Location | Details |
|---|---|---|
| Karate HTML | `target/karate-reports/karate-summary.html` | Feature and scenario results, including request/response details. |
| Cucumber HTML | `target/cucumber-html-reports/overview-features.html` | Report generated from Karate's Cucumber JSON output. |
| Merged JSON | `target/karateMergedReport.json` | Custom merge of the feature reports listed in `services()`; starts with an empty object and is not a standard unmodified Cucumber export. |
| Test log | `target/karate.log` | File logging configured by `logback-test.xml`; logs also appear in the console. |
| Maven test results | `target/surefire-reports/` | JUnit/Surefire results for the runner. |

The custom merge logs missing feature JSON files and continues, so inspect its contents and console output before relying on it. Reports and logs can contain request and response data; handle them appropriately.

## Troubleshooting

| Symptom | What to check |
|---|---|
| Fixture cannot be found | The feature reads `classpath:testData/data.json`, but the tracked file is named `data.Json`. These names match on typical Windows filesystems but **not** on case-sensitive filesystems. Make the feature reference and filename match exactly before running there. |
| HTTP errors, unexpected status, or create-then-get failure | Check connectivity and the public API's availability, rate limits and data behavior. The service is outside this project's control and may not persist created records. |
| Wrong environment or missing configuration | Use `-Denv=dev` or `-Denv=qa`; `-Dkarate.env` is not what this project's configuration reads. Both configured environments currently use the same URL. |
| `mvn` or Java not found / compilation fails | Install Maven and a JDK, check `PATH` and `JAVA_HOME`, and confirm Maven is using JDK 17 with `mvn -version`. |
| Reports missing or incomplete | Check the console for an earlier build failure and for missing JSON report messages. The runner's hard-coded `services()` list must match feature filenames for the custom merge. |

## Extending the suite

Add a `.feature` file under `src/test/resources/feature/`, use `apiURL` from the configuration, and put reusable behavior in `helperFeatures/` or request fixtures in `testData/`. Add meaningful status and response assertions. If the feature should appear in the custom merged JSON, add its filename without `.feature` to `services()` in `KarateRunnerTest`.
