package com.example.backend.modules.apps.repository;

import com.example.backend.modules.apps.entity.AppModule;

import org.springframework.data.jpa.repository.JpaRepository;

public interface AppModuleRepository extends JpaRepository<AppModule, String> {
}
