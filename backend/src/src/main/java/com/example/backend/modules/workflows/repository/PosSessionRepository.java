package com.example.backend.modules.workflows.repository;
import com.example.backend.modules.workflows.entity.PosSession;
import org.springframework.data.jpa.repository.JpaRepository;
import java.util.List;
public interface PosSessionRepository extends JpaRepository<PosSession,Long> { List<PosSession> findAllByOrderByIdDesc(); }
