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
