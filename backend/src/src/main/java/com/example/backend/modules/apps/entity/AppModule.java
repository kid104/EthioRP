package com.example.backend.modules.apps.entity;

import jakarta.persistence.*;

@Entity
@Table(name = "app_modules")
public class AppModule {

    @Id
    @Column(name = "module_key", nullable = false, length = 60)
    private String moduleKey;

    @Column(name = "is_installed", nullable = false)
    private boolean installed;

    public AppModule() {
    }

    public AppModule(String moduleKey, boolean installed) {
        this.moduleKey = moduleKey;
        this.installed = installed;
    }

    public String getModuleKey() {
        return moduleKey;
    }

    public void setModuleKey(String moduleKey) {
        this.moduleKey = moduleKey;
    }

    public boolean isInstalled() {
        return installed;
    }

    public void setInstalled(boolean installed) {
        this.installed = installed;
    }
}
