#!/bin/bash

set -e

APP_NAME="portfolio-app"
PORT=9000

echo "🚀 Creating project structure..."

mkdir -p $APP_NAME/src/main/java/com/example/demo/controller
mkdir -p $APP_NAME/src/main/java/com/example/demo/model
mkdir -p $APP_NAME/src/main/resources/templates
mkdir -p $APP_NAME/src/main/resources/static

cd $APP_NAME

########################################
# 1. pom.xml
########################################
cat <<EOF > pom.xml
<project xmlns="http://maven.apache.org/POM/4.0.0">
  <modelVersion>4.0.0</modelVersion>
  <groupId>com.example</groupId>
  <artifactId>demo</artifactId>
  <version>0.0.1-SNAPSHOT</version>

  <parent>
    <groupId>org.springframework.boot</groupId>
    <artifactId>spring-boot-starter-parent</artifactId>
    <version>3.2.0</version>
  </parent>

  <properties>
    <java.version>17</java.version>
  </properties>

  <dependencies>
    <dependency>
      <groupId>org.springframework.boot</groupId>
      <artifactId>spring-boot-starter-web</artifactId>
    </dependency>

    <dependency>
      <groupId>org.springframework.boot</groupId>
      <artifactId>spring-boot-starter-thymeleaf</artifactId>
    </dependency>
  </dependencies>

  <build>
    <plugins>
      <plugin>
        <groupId>org.springframework.boot</groupId>
        <artifactId>spring-boot-maven-plugin</artifactId>
      </plugin>
    </plugins>
  </build>
</project>
EOF

########################################
# 2. Application.java
########################################
cat <<EOF > src/main/java/com/example/demo/DemoApplication.java
package com.example.demo;

import org.springframework.boot.SpringApplication;
import org.springframework.boot.autoconfigure.SpringBootApplication;

@SpringBootApplication
public class DemoApplication {
    public static void main(String[] args) {
        SpringApplication.run(DemoApplication.class, args);
    }
}
EOF

########################################
# 3. Model
########################################
cat <<EOF > src/main/java/com/example/demo/model/User.java
package com.example.demo.model;

public class User {
    public String firstName;
    public String lastName;
    public String dob;
    public String email;
    public String mobile;
}
EOF

########################################
# 4. Controller
########################################
cat <<EOF > src/main/java/com/example/demo/controller/PortfolioController.java
package com.example.demo.controller;

import com.example.demo.model.User;
import org.springframework.stereotype.Controller;
import org.springframework.ui.Model;
import org.springframework.web.bind.annotation.*;

@Controller
public class PortfolioController {

    @GetMapping("/")
    public String home() {
        return "index";
    }

    @PostMapping("/submit")
    public String submit(@ModelAttribute User user, Model model) {
        model.addAttribute("user", user);
        model.addAttribute("message", "Your information is successfully registered!");
        return "result";
    }
}
EOF

########################################
# 5. HTML UI
########################################
cat <<EOF > src/main/resources/templates/index.html
<!DOCTYPE html>
<html>
<head>
<title>Portfolio</title>
<link rel="stylesheet" href="/style.css">
</head>
<body>
<div class="container">
<h1>User Portfolio</h1>
<form method="post" action="/submit">
<input name="firstName" placeholder="First Name" required><br>
<input name="lastName" placeholder="Last Name" required><br>
<input type="date" name="dob" required><br>
<input name="email" placeholder="Email" required><br>
<input name="mobile" placeholder="Mobile" required><br>
<button type="submit">Submit</button>
</form>
</div>
</body>
</html>
EOF

########################################
# 6. Result Page
########################################
cat <<EOF > src/main/resources/templates/result.html
<!DOCTYPE html>
<html>
<body>
<h2>[[\${message}]]</h2>
<p>Name: [[\${user.firstName}]] [[\${user.lastName}]]</p>
<p>DOB: [[\${user.dob}]]</p>
<p>Email: [[\${user.email}]]</p>
<p>Mobile: [[\${user.mobile}]]</p>
<a href="/">Back</a>
</body>
</html>
EOF

########################################
# 7. CSS
########################################
cat <<EOF > src/main/resources/static/style.css
body {
  font-family: Arial;
  background: linear-gradient(135deg, #667eea, #764ba2);
  text-align: center;
}
.container {
  background: white;
  margin-top: 100px;
  padding: 20px;
  display: inline-block;
}
input, button {
  margin: 5px;
  padding: 10px;
}
EOF

########################################
# 8. application.yml
########################################
cat <<EOF > src/main/resources/application.yml
server:
  port: 9000
EOF

########################################
# 9. Build JAR
########################################
echo "🔨 Building project..."
mvn clean package -q

########################################
# 10. Dockerfile
########################################
cat <<EOF > Dockerfile
FROM eclipse-temurin:17-jdk-jammy
WORKDIR /app
COPY target/demo-0.0.1-SNAPSHOT.jar app.jar
EXPOSE 9000
CMD ["java","-jar","app.jar"]
EOF

########################################
# 11. Build Docker Image
########################################
echo "🐳 Building Docker image..."
docker build -t portfolio-ui .

########################################
# 12. Run Container
########################################
echo "🚀 Running container..."
docker run -d -p 9000:9000 portfolio-ui

########################################
# 13. Open Browserroot@kalyan-lap:/home/kalyan/PycharmProjects/pythonProject/version-1-eks-readines/user-portfolio/ui/single-shell-sping-run-local# ./run.sh
🚀 Creating project structure...
🔨 Building project...
🐳 Building Docker image...
DEPRECATED: The legacy builder is deprecated and will be removed in a future release.
            Install the buildx component to build images with BuildKit:
            https://docs.docker.com/go/buildx/

Sending build context to Docker daemon  21.22MB
Step 1/5 : FROM eclipse-temurin:17-jdk-jammy
 ---> d2fc35df04a8
Step 2/5 : WORKDIR /app
 ---> Using cache
 ---> 2aad17d7b3fb
Step 3/5 : COPY target/demo-0.0.1-SNAPSHOT.jar app.jar
 ---> 41610397876d
Step 4/5 : EXPOSE 9000
 ---> Running in d80ae7d832b3
 ---> Removed intermediate container d80ae7d832b3
 ---> a8185c0a4e69
Step 5/5 : CMD ["java","-jar","app.jar"]
 ---> Running in 2b96f9ed6098
 ---> Removed intermediate container 2b96f9ed6098
 ---> 9eb43e114bbb
Successfully built 9eb43e114bbbroot@kalyan-lap:/home/kalyan/PycharmProjects/pythonProject/version-1-eks-readines/user-portfolio/ui/single-shell-sping-run-local# ./run.sh
🚀 Creating project structure...
🔨 Building project...
🐳 Building Docker image...
DEPRECATED: The legacy builder is deprecated and will be removed in a future release.
            Install the buildx component to build images with BuildKit:
            https://docs.docker.com/go/buildx/

Sending build context to Docker daemon  21.22MB
Step 1/5 : FROM eclipse-temurin:17-jdk-jammy
 ---> d2fc35df04a8
Step 2/5 : WORKDIR /app
 ---> Using cache
 ---> 2aad17d7b3fb
Step 3/5 : COPY target/demo-0.0.1-SNAPSHOT.jar app.jar
 ---> 41610397876d
Step 4/5 : EXPOSE 9000
 ---> Running in d80ae7d832b3
 ---> Removed intermediate container d80ae7d832b3
 ---> a8185c0a4e69
Step 5/5 : CMD ["java","-jar","app.jar"]
 ---> Running in 2b96f9ed6098
 ---> Removed intermediate container 2b96f9ed6098
 ---> 9eb43e114bbb
Successfully built 9eb43e114bbb
Successfully tagged portfolio-ui:latest
🚀 Running container...
22ea1c94bd189033b27f1c19bf507a3822c292ebbf7ece3115639021e8e95e74
🌐 Opening browser...
mkdir: cannot create directory ‘/run/user/0’: Permission denied
Authorization required, but no authorization protocol specified
Error: cannot open display: :0
mkdir: cannot create directory ‘/run/user/0’: Permission denied
Authorization required, but no authorization protocol specified
Error: cannot open display: :0
Successfully tagged portfolio-ui:latest
🚀 Running container...
22ea1c94bd189033b27f1c19bf507a3822c292ebbf7ece3115639021e8e95e74
🌐 Opening browser...
mkdir: cannot create directory ‘/run/user/0’: Permission denied
Authorization required, but no authorization protocol specified
Error: cannot open display: :0
mkdir: cannot create directory ‘/run/user/0’: Permission denied
Authorization required, but no authorization protocol specified
Error: cannot open display: :0
########################################
echo "🌐 Opening browser..."
xdg-open http://localhost:9000 || open http://localhost:9000

echo "✅ DONE! App running on http://localhost:9000"