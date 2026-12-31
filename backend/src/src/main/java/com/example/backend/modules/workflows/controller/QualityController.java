package com.example.backend.modules.workflows.controller;
import com.example.backend.modules.workflows.entity.QualityCheck;
import com.example.backend.modules.workflows.repository.QualityCheckRepository;
import org.springframework.http.HttpStatus;
import org.springframework.web.bind.annotation.*;
import org.springframework.web.server.ResponseStatusException;
import java.util.*;
@RestController
@RequestMapping("/api/quality/checks")
@CrossOrigin(origins="*")
public class QualityController {
 private final QualityCheckRepository repository;
 public QualityController(QualityCheckRepository repository){this.repository=repository;}
 @GetMapping public List<QualityCheck> list(){return repository.findAllByOrderByIdDesc();}
 @GetMapping("/{id}") public QualityCheck get(@PathVariable Long id){return repository.findById(id).orElseThrow(()->new ResponseStatusException(HttpStatus.NOT_FOUND));}
 @PostMapping public QualityCheck create(@RequestBody QualityCheck body){body.setId(null); return repository.save(body);}
 @PutMapping("/{id}") public QualityCheck update(@PathVariable Long id,@RequestBody QualityCheck body){
  QualityCheck old=get(id); body.setId(id); return repository.save(body);
 }
 @PatchMapping("/{id}/state") public QualityCheck transition(@PathVariable Long id,@RequestBody Map<String,String> body){
  String state=body.get("state"); if(state==null) throw new ResponseStatusException(HttpStatus.BAD_REQUEST,"State is required");
  QualityCheck item=get(id);
  boolean allowed=switch(item.getState()){ case "READY" -> Set.of("IN_PROGRESS", "CANCELLED").contains(state); case "IN_PROGRESS" -> Set.of("PASS", "FAIL", "CANCELLED").contains(state); case "PASS" -> Set.of().contains(state); case "FAIL" -> Set.of("READY").contains(state); case "CANCELLED" -> Set.of().contains(state); default -> false; };
  if(!allowed) throw new ResponseStatusException(HttpStatus.CONFLICT,"Invalid transition from "+item.getState()+" to "+state);
  item.setState(state); if("PASS".equals(state)||"FAIL".equals(state)) item.setResult(state); return repository.save(item);
 }
}
