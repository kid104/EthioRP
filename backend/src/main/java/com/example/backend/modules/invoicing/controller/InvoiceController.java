package com.example.backend.modules.invoicing.controller;
import com.example.backend.modules.invoicing.service.InvoiceService; import com.example.backend.modules.invoicing.entity.Invoice; import com.example.backend.modules.invoicing.dto.InvoiceRequest;
import org.springframework.http.*; import org.springframework.web.bind.annotation.*; import java.util.*;
@RestController @RequestMapping("/api/invoicing")
public class InvoiceController {
 private final InvoiceService service; public InvoiceController(InvoiceService s){service=s;}
 @GetMapping("/dashboard") public Map<String,Object> dashboard(){return service.dashboard();}
 @GetMapping("/invoices") public List<Invoice> list(){return service.list();}
 @GetMapping("/invoices/{id}") public Invoice get(@PathVariable Long id){return service.get(id);}
 @PostMapping("/invoices") public ResponseEntity<Invoice> create(@RequestBody InvoiceRequest r){return ResponseEntity.status(201).body(service.create(r));}
 @PutMapping("/invoices/{id}") public Invoice update(@PathVariable Long id,@RequestBody InvoiceRequest r){return service.update(id,r);}
 @PostMapping("/invoices/{id}/post") public Invoice post(@PathVariable Long id){return service.post(id);}
 @GetMapping("/bills") public List<Invoice> bills(){return service.list().stream().filter(x->x.getType().startsWith("VENDOR")).toList();}
}
