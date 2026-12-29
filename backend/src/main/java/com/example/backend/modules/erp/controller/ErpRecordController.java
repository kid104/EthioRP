package com.example.backend.modules.erp.controller;
import com.example.backend.modules.erp.dto.ErpRecordRequest;
import com.example.backend.modules.erp.entity.ErpRecord;
import com.example.backend.modules.erp.service.ErpRecordService;
import jakarta.validation.Valid;
import org.springframework.http.*;
import org.springframework.web.bind.annotation.*;
import org.springframework.web.server.ResponseStatusException;
import static org.springframework.http.HttpStatus.BAD_REQUEST;
import java.util.*;
@RestController @RequestMapping("/api/erp/{module}")
public class ErpRecordController {
 private final ErpRecordService service; public ErpRecordController(ErpRecordService service){this.service=service;}
 @GetMapping public List<ErpRecord> list(@PathVariable String module,@RequestParam(required=false) String q){return service.list(module,q);}
 @GetMapping("/summary") public Map<String,Object> summary(@PathVariable String module){return service.summary(module);}
 @GetMapping("/{id}") public ResponseEntity<ErpRecord> get(@PathVariable String module,@PathVariable Long id){return service.get(module,id).map(ResponseEntity::ok).orElseGet(()->ResponseEntity.notFound().build());}
 @PostMapping public ResponseEntity<ErpRecord> create(@PathVariable String module,@Valid @RequestBody ErpRecordRequest req){return ResponseEntity.status(HttpStatus.CREATED).body(service.create(module,req));}
 @PutMapping("/{id}") public ResponseEntity<ErpRecord> update(@PathVariable String module,@PathVariable Long id,@Valid @RequestBody ErpRecordRequest req){return service.update(module,id,req).map(ResponseEntity::ok).orElseGet(()->ResponseEntity.notFound().build());}
 @PatchMapping("/{id}/status") public ResponseEntity<ErpRecord> status(@PathVariable String module,@PathVariable Long id,@RequestBody Map<String,String> body){return service.changeStatus(module,id,body.get("status")).map(ResponseEntity::ok).orElseGet(()->ResponseEntity.notFound().build());}
 @DeleteMapping("/{id}") public ResponseEntity<Void> delete(@PathVariable String module,@PathVariable Long id){return service.delete(module,id)?ResponseEntity.noContent().build():ResponseEntity.notFound().build();}
}
