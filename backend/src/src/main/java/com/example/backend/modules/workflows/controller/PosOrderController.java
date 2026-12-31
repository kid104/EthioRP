package com.example.backend.modules.workflows.controller;
import com.example.backend.modules.workflows.entity.PosOrder;
import com.example.backend.modules.workflows.repository.PosOrderRepository;
import org.springframework.http.HttpStatus;
import org.springframework.web.bind.annotation.*;
import org.springframework.web.server.ResponseStatusException;
import java.util.*;
@RestController
@RequestMapping("/api/pos/orders")
@CrossOrigin(origins="*")
public class PosOrderController {
 private final PosOrderRepository repository;
 public PosOrderController(PosOrderRepository repository){this.repository=repository;}
 @GetMapping public List<PosOrder> list(){return repository.findAllByOrderByIdDesc();}
 @GetMapping("/{id}") public PosOrder get(@PathVariable Long id){return repository.findById(id).orElseThrow(()->new ResponseStatusException(HttpStatus.NOT_FOUND));}
 @PostMapping public PosOrder create(@RequestBody PosOrder body){body.setId(null); return repository.save(body);}
 @PutMapping("/{id}") public PosOrder update(@PathVariable Long id,@RequestBody PosOrder body){
  PosOrder old=get(id); body.setId(id); return repository.save(body);
 }
 @PatchMapping("/{id}/state") public PosOrder transition(@PathVariable Long id,@RequestBody Map<String,String> body){
  String state=body.get("state"); if(state==null) throw new ResponseStatusException(HttpStatus.BAD_REQUEST,"State is required");
  PosOrder item=get(id);
  boolean allowed=switch(item.getState()){ case "DRAFT" -> Set.of("PAID", "CANCELLED").contains(state); case "PAID" -> Set.of("INVOICED").contains(state); case "INVOICED" -> Set.of().contains(state); case "CANCELLED" -> Set.of().contains(state); default -> false; };
  if(!allowed) throw new ResponseStatusException(HttpStatus.CONFLICT,"Invalid transition from "+item.getState()+" to "+state);
  item.setState(state); if("PAID".equals(state)) item.setPaidAt(java.time.LocalDateTime.now()); return repository.save(item);
 }
}
