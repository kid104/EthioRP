package com.example.backend.modules.workflows.controller;
import com.example.backend.modules.workflows.entity.ManufacturingOrder;
import com.example.backend.modules.workflows.repository.ManufacturingOrderRepository;
import org.springframework.http.HttpStatus;
import org.springframework.web.bind.annotation.*;
import org.springframework.web.server.ResponseStatusException;
import java.util.*;
@RestController
@RequestMapping("/api/manufacturing/orders")
@CrossOrigin(origins="*")
public class ManufacturingController {
 private final ManufacturingOrderRepository repository;
 public ManufacturingController(ManufacturingOrderRepository repository){this.repository=repository;}
 @GetMapping public List<ManufacturingOrder> list(){return repository.findAllByOrderByIdDesc();}
 @GetMapping("/{id}") public ManufacturingOrder get(@PathVariable Long id){return repository.findById(id).orElseThrow(()->new ResponseStatusException(HttpStatus.NOT_FOUND));}
 @PostMapping public ManufacturingOrder create(@RequestBody ManufacturingOrder body){body.setId(null); return repository.save(body);}
 @PutMapping("/{id}") public ManufacturingOrder update(@PathVariable Long id,@RequestBody ManufacturingOrder body){
  ManufacturingOrder old=get(id); body.setId(id); return repository.save(body);
 }
 @PatchMapping("/{id}/state") public ManufacturingOrder transition(@PathVariable Long id,@RequestBody Map<String,String> body){
  String state=body.get("state"); if(state==null) throw new ResponseStatusException(HttpStatus.BAD_REQUEST,"State is required");
  ManufacturingOrder item=get(id);
  boolean allowed=switch(item.getState()){ case "DRAFT" -> Set.of("CONFIRMED", "CANCELLED").contains(state); case "CONFIRMED" -> Set.of("PROGRESS", "CANCELLED").contains(state); case "PROGRESS" -> Set.of("TO_CLOSE", "CANCELLED").contains(state); case "TO_CLOSE" -> Set.of("DONE").contains(state); case "DONE" -> Set.of().contains(state); case "CANCELLED" -> Set.of().contains(state); default -> false; };
  if(!allowed) throw new ResponseStatusException(HttpStatus.CONFLICT,"Invalid transition from "+item.getState()+" to "+state);
  item.setState(state); return repository.save(item);
 }
}
