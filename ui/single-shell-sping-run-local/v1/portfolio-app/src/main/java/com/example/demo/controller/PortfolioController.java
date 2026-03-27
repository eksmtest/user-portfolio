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
