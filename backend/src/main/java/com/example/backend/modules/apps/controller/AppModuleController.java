package com.example.backend.modules.apps.controller;

import com.example.backend.modules.apps.service.AppModuleService;

import org.springframework.http.ResponseEntity;
import org.springframework.web.bind.annotation.*;

import java.util.Map;

@RestController
@RequestMapping("/api/apps")
public class AppModuleController {

    private final AppModuleService service;

    public AppModuleController(AppModuleService service) {
        this.service = service;
    }

    @GetMapping
    public ResponseEntity<Map<String, Boolean>> getAll() {
        return ResponseEntity.ok(service.getAllModuleStates());
    }

    @PutMapping("/{key}")
    public ResponseEntity<Map<String, Object>> setState(
            @PathVariable String key,
            @RequestBody Map<String, Object> body) {
        Object val = body.get("installed");
        boolean installed = val instanceof Boolean ? (Boolean) val : Boolean.parseBoolean(String.valueOf(val));
        return ResponseEntity.ok(service.setModuleState(key, installed));
    }

    @PutMapping("/{key}/toggle")
    public ResponseEntity<Map<String, Object>> toggle(@PathVariable String key) {
        return ResponseEntity.ok(service.toggleModule(key));
    }
}
