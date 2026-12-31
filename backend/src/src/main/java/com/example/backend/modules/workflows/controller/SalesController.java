package com.example.backend.modules.workflows.controller;
import com.example.backend.modules.workflows.entity.SalesOrder;
import com.example.backend.modules.workflows.repository.SalesOrderRepository;
import org.springframework.http.HttpStatus;
import org.springframework.web.bind.annotation.*;
import org.springframework.web.server.ResponseStatusException;
import java.util.*;
@RestController
@RequestMapping("/api/sales/orders")
@CrossOrigin(origins="*")
public class SalesController {
 private final SalesOrderRepository repository;
 public SalesController(SalesOrderRepository repository){this.repository=repository;}
 @GetMapping public List<SalesOrder> list(){return repository.findAllByOrderByIdDesc();}
 @GetMapping("/{id}") public SalesOrder get(@PathVariable Long id){return repository.findById(id).orElseThrow(()->new ResponseStatusException(HttpStatus.NOT_FOUND));}
 @PostMapping public SalesOrder create(@RequestBody SalesOrder body){body.setId(null); return repository.save(body);}
 @PutMapping("/{id}") public SalesOrder update(@PathVariable Long id,@RequestBody SalesOrder body){
  SalesOrder old=get(id); body.setId(id); return repository.save(body);
 }
 @PatchMapping("/{id}/state") public SalesOrder transition(@PathVariable Long id,@RequestBody Map<String,String> body){
  String state=body.get("state"); if(state==null) throw new ResponseStatusException(HttpStatus.BAD_REQUEST,"State is required");
  SalesOrder item=get(id);
  boolean allowed=switch(item.getState()){ case "DRAFT" -> Set.of("SENT", "CANCELLED").contains(state); case "SENT" -> Set.of("SALE", "CANCELLED").contains(state); case "SALE" -> Set.of("DONE", "CANCELLED").contains(state); case "DONE" -> Set.of().contains(state); case "CANCELLED" -> Set.of().contains(state); default -> false; };
  if(!allowed) throw new ResponseStatusException(HttpStatus.CONFLICT,"Invalid transition from "+item.getState()+" to "+state);
  item.setState(state); return repository.save(item);
 }
}
