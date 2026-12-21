import io.karatelabs.core.Runner;
import io.karatelabs.core.SuiteResult;
import net.masterthought.cucumber.Configuration;
import net.masterthought.cucumber.ReportBuilder;
import org.apache.commons.io.FileUtils;
import org.junit.jupiter.api.Test;

import java.io.*;
import java.nio.charset.StandardCharsets;
import java.nio.file.Files;
import java.nio.file.Path;
import java.util.ArrayList;
import java.util.Collection;
import java.util.Comparator;
import java.util.List;

import static org.junit.jupiter.api.Assertions.assertEquals;


public class KarateRunnerTest {
    @Test
    public void testParallel() throws IOException {
        SuiteResult results = Runner.path("classpath:feature/")
                // enable tags here if needed
                //.tags("@debug")
                .outputCucumberJson(true)
                .parallel(16);
        KarateRunnerTest.generateReport(results.getReportDir().toString());
        KarateRunnerTest.mergedJsonReport(results.getReportDir());
        assertEquals(0, results.getScenarioFailedCount(), String.join("\n", results.getErrors()));
    }

    public static void generateReport(String karateOutputPath) {
        Collection<File> jsonFiles = FileUtils.listFiles(new File(karateOutputPath), new String[]{"json"}, true);
        List<String> jsonPaths = new ArrayList<String>(jsonFiles.size());
        jsonFiles.forEach(file -> jsonPaths.add(file.getAbsolutePath()));
        Configuration config = new Configuration(new File("target"), "Karate API Tests");
        ReportBuilder reportBuilder = new ReportBuilder(jsonPaths, config);
        reportBuilder.generateReports();
    }

    public static void mergedJsonReport(Path reportDir) throws IOException {
        Collection<File> files = FileUtils.listFiles(reportDir.resolve("cucumber-json").toFile(), new String[]{"json"}, true);
        if (files.isEmpty()) {
            throw new IOException("No Cucumber JSON reports found in " + reportDir);
        }
        List<File> sortedFiles = new ArrayList<>(files);
        sortedFiles.sort(Comparator.comparing(File::getName));
        List<String> features = new ArrayList<>();
        for (File file : sortedFiles) {
            String json = Files.readString(file.toPath(), StandardCharsets.UTF_8).trim();
            if (!json.startsWith("[") || !json.endsWith("]")) {
                throw new IOException("Expected a JSON array in " + file);
            }
            String content = json.substring(1, json.length() - 1).trim();
            if (!content.isEmpty()) {
                features.add(content);
            }
        }
        Files.writeString(Path.of("target", "karateMergedReport.json"),
                "[" + String.join(",", features) + "]", StandardCharsets.UTF_8);
    }

   /* @Karate.Test
    Karate testFullPath() {
        *//*
     * this is like after test Ideally for the cleaning up the test data
     *
     * please do not change the class name 'testFullPath'
     * Reason: if name is changed then Karate is running this test first. Goal is to run this test after class testParallel
     * Some reasons the after class annotation is not required
     *//*
        return Karate.run("classpath:helperFeatures/cleanUpTestdata.feature")
                .reportDir("target/cleanUpFeature-karate-reports/");
    }*/
}