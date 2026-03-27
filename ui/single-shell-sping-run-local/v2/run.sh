#!/bin/bash
set -e

APP=portfolio-app
NETWORK=portfolio-net

DB_NAME=portfolio
DB_USER=user
DB_PASS=password
DB_ROOT_PASS=rootpass

APP_PORT=9001
DB_HOST_PORT=3307

echo "🚀 Starting Full Stack Setup..."

############################################
# CLEANUP
############################################
docker rm -f mysql-db spring-app 2>/dev/null || true
docker network rm $NETWORK 2>/dev/null || true

############################################
# CREATE NETWORK
############################################
docker network create $NETWORK

############################################
# CREATE PROJECT STRUCTURE
############################################
mkdir -p $APP/src/main/java/com/example/demo/{controller,model,repo}
mkdir -p $APP/src/main/resources/templates
cd $APP

############################################
# pom.xml
############################################
cat <<EOF > pom.xml
<project xmlns="http://maven.apache.org/POM/4.0.0">
<modelVersion>4.0.0</modelVersion>

<parent>
<groupId>org.springframework.boot</groupId>
<artifactId>spring-boot-starter-parent</artifactId>
<version>3.2.0</version>
</parent>

<groupId>com.example</groupId>
<artifactId>demo</artifactId>
<version>0.0.1</version>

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

<dependency>
<groupId>org.springframework.boot</groupId>
<artifactId>spring-boot-starter-data-jpa</artifactId>
</dependency>

<dependency>
<groupId>com.mysql</groupId>
<artifactId>mysql-connector-j</artifactId>
</dependency>
</dependencies>
</project>
EOF

############################################
# MAIN CLASS
############################################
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

############################################
# ENTITY
############################################
cat <<EOF > src/main/java/com/example/demo/model/User.java
package com.example.demo.model;

import jakarta.persistence.*;

@Entity
@Table(name="portfolio")
public class User {

@Id
@GeneratedValue(strategy = GenerationType.IDENTITY)
private Long id;

private String firstName;
private String lastName;
private String mobile;
private String dob;
private String email;
private String password;

public String getEmail(){return email;}
public void setEmail(String e){this.email=e;}
public String getPassword(){return password;}
public void setPassword(String p){this.password=p;}
public String getFirstName(){return firstName;}
public void setFirstName(String f){this.firstName=f;}
public String getLastName(){return lastName;}
public void setLastName(String l){this.lastName=l;}
public String getMobile(){return mobile;}
public void setMobile(String m){this.mobile=m;}
public String getDob(){return dob;}
public void setDob(String d){this.dob=d;}
}
EOF

############################################
# REPOSITORY
############################################
cat <<EOF > src/main/java/com/example/demo/repo/UserRepo.java
package com.example.demo.repo;

import com.example.demo.model.User;
import org.springframework.data.jpa.repository.JpaRepository;

public interface UserRepo extends JpaRepository<User, Long> {
 User findByEmailAndPassword(String email, String password);
}
EOF

############################################
# CONTROLLER
############################################
cat <<EOF > src/main/java/com/example/demo/controller/AuthController.java
package com.example.demo.controller;

import com.example.demo.model.User;
import com.example.demo.repo.UserRepo;
import org.springframework.stereotype.Controller;
import org.springframework.ui.Model;
import org.springframework.web.bind.annotation.*;

@Controller
public class AuthController {

private final UserRepo repo;

public AuthController(UserRepo repo){
 this.repo = repo;
}

@GetMapping("/")
public String loginPage(){
 return "login";
}

@GetMapping("/register")
public String registerPage(){
 return "register";
}

@PostMapping("/register")
public String register(User user, Model model){
 repo.save(user);
 model.addAttribute("msg","Registration Successful");
 return "login";
}

@PostMapping("/login")
public String login(@RequestParam String email,
                    @RequestParam String password,
                    Model model){

 User user = repo.findByEmailAndPassword(email,password);

 if(user!=null){
   model.addAttribute("msg","Login Success");
   return "success";
 }else{
   model.addAttribute("msg","Invalid Credentials");
   return "login";
 }
}
}
EOF

############################################
# HTML FILES
############################################
cat <<EOF > src/main/resources/templates/login.html
<html><body>
<h2>Login</h2>
<form method="post" action="/login">
Email: <input name="email"><br>
Password: <input type="password" name="password"><br>
<button>Login</button>
</form>
<a href="/register">New User?</a>
<h3>\${msg}</h3>
</body></html>
EOF

cat <<EOF > src/main/resources/templates/register.html
<html><body>
<h2>Register</h2>
<form method="post" action="/register">
First Name: <input name="firstName"><br>
Last Name: <input name="lastName"><br>
Mobile: <input name="mobile"><br>
DOB: <input type="date" name="dob"><br>
Email: <input name="email"><br>
Password: <input type="password" name="password"><br>
<button>Register</button>
</form>
</body></html>
EOF

cat <<EOF > src/main/resources/templates/success.html
<html><body><h2>Login Successful ✅</h2></body></html>
EOF

############################################
# APPLICATION PROPERTIES
############################################
cat <<EOF > src/main/resources/application.properties
spring.datasource.url=jdbc:mysql://\${DB_HOST}:\${DB_PORT}/\${DB_NAME}
spring.datasource.username=\${DB_USER}
spring.datasource.password=\${DB_PASS}
spring.jpa.hibernate.ddl-auto=update
server.port=9001
EOF

############################################
# BUILD JAR
############################################
echo "🔨 Building App..."
mvn clean package -q

############################################
# DOCKERFILE
############################################
cat <<EOF > Dockerfile
FROM eclipse-temurin:17-jdk-jammy
WORKDIR /app
COPY target/demo-0.0.1.jar app.jar
EXPOSE 9001
CMD ["java","-jar","app.jar"]
EOF

docker build -t springboot-ui .

############################################
# MYSQL INIT SCRIPT
############################################
mkdir -p db

cat <<EOF > db/init.sql
CREATE DATABASE IF NOT EXISTS portfolio;
USE portfolio;

CREATE TABLE portfolio (
 id INT AUTO_INCREMENT PRIMARY KEY,
 first_name VARCHAR(50),
 last_name VARCHAR(50),
 mobile VARCHAR(20),
 dob VARCHAR(20),
 email VARCHAR(100),
 password VARCHAR(100)
);
EOF

############################################
# RUN MYSQL
############################################
echo "🐬 Starting MySQL..."
docker run -d --name mysql-db \
--network $NETWORK \
-e MYSQL_ROOT_PASSWORD=$DB_ROOT_PASS \
-e MYSQL_DATABASE=$DB_NAME \
-e MYSQL_USER=$DB_USER \
-e MYSQL_PASSWORD=$DB_PASS \
-p $DB_HOST_PORT:3306 \
-v $(pwd)/db/init.sql:/docker-entrypoint-initdb.d/init.sql \
mysql:8

echo "⏳ Waiting for MySQL..."
sleep 20

############################################
# RUN SPRING BOOT
############################################
echo "🚀 Starting Spring Boot..."
docker run -d --name spring-app \
--network $NETWORK \
-p $APP_PORT:9001 \
-e DB_HOST=mysql-db \
-e DB_PORT=3306 \
-e DB_NAME=$DB_NAME \
-e DB_USER=$DB_USER \
-e DB_PASS=$DB_PASS \
springboot-ui

############################################
# DONE
############################################
echo "🎉 SUCCESS!"
echo "👉 Application: http://localhost:9001"
echo "👉 MySQL: localhost:3307"