# Karate

# Tests for the API Marketplace project

**Prerequisites**

2) Open Java (jdk) 11: https://adoptopenjdk.net/
3) Maven 3.8.1 or higher: https://maven.apache.org/download.cgi
4) IntelliJ (or any other IDE) : https://www.jetbrains.com/idea/download/


**Install Karate Plugin:**

1) Help > Find Action >Search for "Plugins"
2) Search for "Karate" in the plugins popup
3) Click search in repository(In case it is not listed)
4) Search and select "Karate Plugin" in the results
5) Click Install and click accept in the popup
6) Click Restart IntelliJ and click OK

**Getting started:**

1) Clone the project from https://git.diconium.com/diconium/testmgmt/karate-framework
2) Open the project in IntelliJ editor


**Create maven run configuration:**

1) Click run -> Edit configuration
2) Create/add configuration
3) Name the configuration
4) For executing tests on your local machine, Enter 'clean test'
5) Click apply and save it
6) Repeat above steps to create another maven configuration with command line as 'clean test'

**Configurations**

command to run test

**mvn clean test -Denv=dev**

**mvn clean test -Denv=qa**