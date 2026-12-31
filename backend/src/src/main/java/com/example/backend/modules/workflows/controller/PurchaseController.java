package com.example.backend.modules.workflows.controller;
import com.example.backend.modules.workflows.entity.PurchaseOrder;
import com.example.backend.modules.workflows.repository.PurchaseOrderRepository;
import org.springframework.http.HttpStatus;
import org.springframework.web.bind.annotation.*;
import org.springframework.web.server.ResponseStatusException;
import java.util.*;
@RestController
@RequestMapping("/api/purchase/orders")
@CrossOrigin(origins="*")
public class PurchaseController {
 private final PurchaseOrderRepository repository;
 public PurchaseController(PurchaseOrderRepository repository){this.repository=repository;}
 @GetMapping public List<PurchaseOrder> list(){return repository.findAllByOrderByIdDesc();}
 @GetMapping("/{id}") public PurchaseOrder get(@PathVariable Long id){return repository.findById(id).orElseThrow(()->new ResponseStatusException(HttpStatus.NOT_FOUND));}
 @PostMapping public PurchaseOrder create(@RequestBody PurchaseOrder body){body.setId(null); return repository.save(body);}
 @PutMapping("/{id}") public PurchaseOrder update(@PathVariable Long id,@RequestBody PurchaseOrder body){
  PurchaseOrder old=get(id); body.setId(id); return repository.save(body);
 }
 @PatchMapping("/{id}/state") public PurchaseOrder transition(@PathVariable Long id,@RequestBody Map<String,String> body){
  String state=body.get("state"); if(state==null) throw new ResponseStatusException(HttpStatus.BAD_REQUEST,"State is required");
  PurchaseOrder item=get(id);
  boolean allowed=switch(item.getState()){ case "DRAFT" -> Set.of("SENT", "CANCELLED").contains(state); case "SENT" -> Set.of("PURCHASE", "CANCELLED").contains(state); case "PURCHASE" -> Set.of("DONE", "CANCELLED").contains(state); case "DONE" -> Set.of().contains(state); case "CANCELLED" -> Set.of().contains(state); default -> false; };
  if(!allowed) throw new ResponseStatusException(HttpStatus.CONFLICT,"Invalid transition from "+item.getState()+" to "+state);
  item.setState(state); return repository.save(item);
 }
}
