package com.example.backend.modules.workflows.controller;
import com.example.backend.modules.workflows.entity.CrmOpportunity;
import com.example.backend.modules.workflows.repository.CrmOpportunityRepository;
import org.springframework.http.HttpStatus;
import org.springframework.web.bind.annotation.*;
import org.springframework.web.server.ResponseStatusException;
import java.util.List;
@RestController
@RequestMapping("/api/crm/opportunities")
@CrossOrigin(origins="*")
public class CrmController {
 private final CrmOpportunityRepository repository;
 public CrmController(CrmOpportunityRepository repository){this.repository=repository;}
 @GetMapping public List<CrmOpportunity> list(){return repository.findAllByOrderByIdDesc();}
 @GetMapping("/{id}") public CrmOpportunity get(@PathVariable Long id){return repository.findById(id).orElseThrow(()->new ResponseStatusException(HttpStatus.NOT_FOUND));}
 @PostMapping public CrmOpportunity create(@RequestBody CrmOpportunity body){body.setId(null); return repository.save(body);}
 @PutMapping("/{id}") public CrmOpportunity update(@PathVariable Long id,@RequestBody CrmOpportunity body){
  CrmOpportunity old=get(id); body.setId(id); return repository.save(body);
 }
 @PatchMapping("/{id}/state") public CrmOpportunity transition(@PathVariable Long id,@RequestBody java.util.Map<String,String> body){
  String state=body.get("state"); if(state==null || !List.of("NEW","QUALIFIED","PROPOSITION","WON","LOST").contains(state)) throw new ResponseStatusException(HttpStatus.BAD_REQUEST,"Unsupported state transition");
  CrmOpportunity item=get(id); item.setStage(state); return repository.save(item);
 }
}
