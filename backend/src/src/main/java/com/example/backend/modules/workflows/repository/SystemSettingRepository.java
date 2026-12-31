package com.example.backend.modules.workflows.repository;
import com.example.backend.modules.workflows.entity.SystemSetting;
import org.springframework.data.jpa.repository.JpaRepository;
import java.util.List;
public interface SystemSettingRepository extends JpaRepository<SystemSetting,Long> { java.util.Optional<SystemSetting> findBySettingKey(String key); }
