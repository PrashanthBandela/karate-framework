import com.intuit.karate.Results;
import com.intuit.karate.Runner;
import com.intuit.karate.junit5.Karate;
import net.masterthought.cucumber.Configuration;
import net.masterthought.cucumber.ReportBuilder;
import org.apache.commons.io.FileUtils;
import org.apache.commons.io.IOUtils;
import org.junit.jupiter.api.Test;

import java.io.*;
import java.nio.charset.StandardCharsets;
import java.util.ArrayList;
import java.util.Collection;
import java.util.List;

import static org.junit.jupiter.api.Assertions.assertEquals;


public class KarateRunnerTest {
    @Test
    public void testParallel() throws IOException {
        Results results = Runner.path("classpath:feature/")
                // enable tags here if needed
                //.tags("@debug")
                .outputCucumberJson(true)
                .parallel(16);
        KarateRunnerTest.generateReport(results.getReportDir());
        KarateRunnerTest.mergedJsonReport();
        assertEquals(0, results.getFailCount(), results.getErrorMessages());
    }

    public static void generateReport(String karateOutputPath) {
        Collection<File> jsonFiles = FileUtils.listFiles(new File(karateOutputPath), new String[]{"json"}, true);
        List<String> jsonPaths = new ArrayList<String>(jsonFiles.size());
        jsonFiles.forEach(file -> jsonPaths.add(file.getAbsolutePath()));
        Configuration config = new Configuration(new File("target"), "DataHub Backend Tests");
        ReportBuilder reportBuilder = new ReportBuilder(jsonPaths, config);
        reportBuilder.generateReports();
    }

    public static void writeToFile(String path, String content) throws IOException {
        BufferedWriter writer = new BufferedWriter(new FileWriter(path));
        writer.write(content);
        writer.close();
    }

    public static String[] services() {
        // Add feature files to merge to one Json report
        return new String[]{"testAPI"};
    }

    public static void mergedJsonReport() throws IOException {
        StringBuilder mergedJson = new StringBuilder("{}");
        for (int servicesCount = 0; servicesCount < KarateRunnerTest.services().length; servicesCount++) {
            try {
                InputStream is = new FileInputStream("target/karate-reports/feature." + KarateRunnerTest.services()[servicesCount] + ".json");
                String jsonToString = IOUtils.toString(is, StandardCharsets.UTF_8);
                jsonToString = jsonToString.substring(jsonToString.indexOf("[") + 1, jsonToString.lastIndexOf("]"));
                mergedJson.append(",").append(jsonToString);
            } catch (Exception e) {
                System.out.println(e.getClass() + " - " + KarateRunnerTest.services()[servicesCount] + " json report not found");
            }
        }
        KarateRunnerTest.writeToFile("target/karateMergedReport.json", "[" + mergedJson + "]");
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