package com.example.backend.modules.apps.service;

import com.example.backend.modules.apps.entity.AppModule;
import com.example.backend.modules.apps.repository.AppModuleRepository;

import org.springframework.stereotype.Service;
import org.springframework.transaction.annotation.Transactional;

import java.util.LinkedHashMap;
import java.util.List;
import java.util.Map;

@Service
public class AppModuleService {

    private final AppModuleRepository repository;

    private static final Map<String, Boolean> DEFAULT_STATES = new LinkedHashMap<>();

    static {
        DEFAULT_STATES.put("contacts", true);
        DEFAULT_STATES.put("employees", true);
        DEFAULT_STATES.put("inventory", true);
        DEFAULT_STATES.put("crm", false);
        DEFAULT_STATES.put("sales", false);
        DEFAULT_STATES.put("purchase", false);
        DEFAULT_STATES.put("invoicing", false);
        DEFAULT_STATES.put("accounting", false);
        DEFAULT_STATES.put("point_of_sale", false);
        DEFAULT_STATES.put("expenses", false);
        DEFAULT_STATES.put("manufacturing", false);
        DEFAULT_STATES.put("quality", false);
        DEFAULT_STATES.put("settings", false);
        DEFAULT_STATES.put("reports", false);
        DEFAULT_STATES.put("users_roles", false);
        DEFAULT_STATES.put("products", true);
        DEFAULT_STATES.put("project", false);
    }

    public AppModuleService(AppModuleRepository repository) {
        this.repository = repository;
    }

    @Transactional
    public Map<String, Boolean> getAllModuleStates() {
        // Seed any missing defaults into the database
        for (Map.Entry<String, Boolean> entry : DEFAULT_STATES.entrySet()) {
            if (!repository.existsById(entry.getKey())) {
                repository.save(new AppModule(entry.getKey(), entry.getValue()));
            }
        }

        List<AppModule> all = repository.findAll();
        Map<String, Boolean> result = new LinkedHashMap<>();
        for (AppModule m : all) {
            result.put(m.getModuleKey(), m.isInstalled());
        }
        return result;
    }

    @Transactional
    public Map<String, Object> setModuleState(String moduleKey, boolean installed) {
        String key = moduleKey.trim().toLowerCase();
        AppModule module = repository.findById(key)
                .orElseGet(() -> new AppModule(key, installed));
        module.setInstalled(installed);
        AppModule saved = repository.save(module);

        return Map.of(
                "moduleKey", saved.getModuleKey(),
                "installed", saved.isInstalled()
        );
    }

    @Transactional
    public Map<String, Object> toggleModule(String moduleKey) {
        String key = moduleKey.trim().toLowerCase();
        AppModule module = repository.findById(key)
                .orElseGet(() -> new AppModule(key, DEFAULT_STATES.getOrDefault(key, false)));
        module.setInstalled(!module.isInstalled());
        AppModule saved = repository.save(module);

        return Map.of(
                "moduleKey", saved.getModuleKey(),
                "installed", saved.isInstalled()
        );
    }
}
