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
