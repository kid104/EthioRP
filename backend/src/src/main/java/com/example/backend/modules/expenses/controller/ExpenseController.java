package com.example.backend.modules.expenses.controller;
import com.example.backend.modules.expenses.service.ExpenseService; import com.example.backend.modules.expenses.entity.*; import com.example.backend.modules.expenses.dto.ExpenseRequest;
import org.springframework.http.*; import org.springframework.web.bind.annotation.*; import java.util.*; import java.math.BigDecimal;
@RestController @RequestMapping("/api/expenses")
public class ExpenseController {
 private final ExpenseService service; public ExpenseController(ExpenseService s){service=s;}
 @GetMapping("/dashboard") public Map<String,Object> dashboard(){return service.dashboard();}
 @GetMapping public List<EmployeeExpense> list(){return service.list();}
 @GetMapping("/{id}") public EmployeeExpense get(@PathVariable Long id){return service.get(id);}
 @PostMapping public ResponseEntity<EmployeeExpense> create(@RequestBody ExpenseRequest r){return ResponseEntity.status(201).body(service.create(r));}
 @PutMapping("/{id}") public EmployeeExpense update(@PathVariable Long id,@RequestBody ExpenseRequest r){return service.update(id,r);}
 @PostMapping("/{id}/submit") public EmployeeExpense submit(@PathVariable Long id){return service.submit(id);}
 @PostMapping("/{id}/approve") public EmployeeExpense approve(@PathVariable Long id,@RequestBody Map<String,Object> b){return service.approve(id,Long.valueOf(b.get("approverId").toString()),Objects.toString(b.get("comment"),""));}
 @PostMapping("/{id}/reject") public EmployeeExpense reject(@PathVariable Long id,@RequestBody Map<String,Object> b){return service.reject(id,Long.valueOf(b.get("approverId").toString()),Objects.toString(b.get("reason"),""));}
 @PostMapping("/{id}/post") public EmployeeExpense post(@PathVariable Long id){return service.post(id);}
 @PostMapping("/{id}/reimburse") public EmployeeExpense reimburse(@PathVariable Long id,@RequestBody Map<String,Object> b){return service.reimburse(id,new BigDecimal(b.get("amount").toString()),Long.valueOf(b.get("journalId").toString()),Long.valueOf(b.get("payableAccountId").toString()),Long.valueOf(b.get("paymentAccountId").toString()));}
 @GetMapping("/categories") public List<ExpenseCategory> categories(){return service.categories();}
 @PostMapping("/categories") public ResponseEntity<ExpenseCategory> saveCategory(@RequestBody ExpenseCategory c){return ResponseEntity.status(201).body(service.saveCategory(c));}
}
