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
