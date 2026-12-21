import io.karatelabs.core.Runner;
import io.karatelabs.core.SuiteResult;
import org.junit.jupiter.api.Test;
import org.junit.jupiter.api.condition.EnabledIfEnvironmentVariable;

import static org.junit.jupiter.api.Assertions.assertEquals;

public class AuthenticatedUploadTest {
    @Test
    @EnabledIfEnvironmentVariable(named = "FRUIT_SHOP_AUTHORIZATION", matches = ".+")
    void uploadImage() {
        SuiteResult result = Runner.path("classpath:authenticated/image-upload.feature")
                .outputDir("target/karate-upload-reports")
                .parallel(1);
        assertEquals(0, result.getScenarioFailedCount(), String.join("\n", result.getErrors()));
    }
}
