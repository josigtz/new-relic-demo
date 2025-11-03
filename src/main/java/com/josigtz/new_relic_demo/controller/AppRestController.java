package com.josigtz.new_relic_demo.controller;

import org.springframework.web.bind.annotation.GetMapping;
import org.springframework.web.bind.annotation.RestController;

@RestController
public class AppRestController {
    @GetMapping(value = "/version")
    String version(){
        return "Hello World";
    }
}
