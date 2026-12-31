package com.example.backend.modules.accounting.controller;
import com.example.backend.modules.accounting.service.AccountingService; import com.example.backend.modules.accounting.dto.AccountingRequests.*; import com.example.backend.modules.accounting.entity.*;
import org.springframework.http.*; import org.springframework.web.bind.annotation.*; import java.time.LocalDate; import java.util.*;
@RestController @RequestMapping("/api/accounting")
public class AccountingController {
 private final AccountingService service; public AccountingController(AccountingService s){service=s;}
 @GetMapping("/dashboard") public Map<String,Object> dashboard(){return service.dashboard();}
 @GetMapping("/accounts") public List<Account> accounts(){return service.accounts();}
 @PostMapping("/accounts") public ResponseEntity<Account> createAccount(@RequestBody AccountRequest r){return ResponseEntity.status(201).body(service.saveAccount(r,null));}
 @PutMapping("/accounts/{id}") public Account updateAccount(@PathVariable Long id,@RequestBody AccountRequest r){return service.saveAccount(r,id);}
 @GetMapping("/journals") public List<Journal> journals(){return service.journals();}
 @PostMapping("/journals") public ResponseEntity<Journal> createJournal(@RequestBody JournalRequest r){return ResponseEntity.status(201).body(service.saveJournal(r,null));}
 @PutMapping("/journals/{id}") public Journal updateJournal(@PathVariable Long id,@RequestBody JournalRequest r){return service.saveJournal(r,id);}
 @GetMapping("/entries") public List<JournalEntry> entries(){return service.entries();}
 @PostMapping("/entries") public ResponseEntity<JournalEntry> createEntry(@RequestBody EntryRequest r){return ResponseEntity.status(201).body(service.saveDraft(r,null));}
 @PutMapping("/entries/{id}") public JournalEntry updateEntry(@PathVariable Long id,@RequestBody EntryRequest r){return service.saveDraft(r,id);}
 @PostMapping("/entries/{id}/post") public JournalEntry post(@PathVariable Long id){return service.post(id);}
 @PostMapping("/entries/{id}/reverse") public JournalEntry reverse(@PathVariable Long id,@RequestBody(required=false) Map<String,String> b){return service.reverse(id,b==null||b.get("date")==null?LocalDate.now():LocalDate.parse(b.get("date")));}
 @GetMapping("/reports/profit-and-loss") public Map<String,Object> profitAndLoss(@RequestParam(required=false) LocalDate from,@RequestParam(required=false) LocalDate to){return service.profitAndLoss(from,to);}
 @GetMapping("/reports/balance-sheet") public Map<String,Object> balanceSheet(@RequestParam(required=false) LocalDate asOf){return service.balanceSheet(asOf==null?LocalDate.now():asOf);}
 @GetMapping("/reports/general-ledger") public Map<String,Object> generalLedger(@RequestParam(required=false) Long accountId,@RequestParam(required=false) LocalDate from,@RequestParam(required=false) LocalDate to){return service.generalLedger(accountId,from,to);}
 @GetMapping("/reports/trial-balance") public Map<String,Object> trialBalance(){return service.trialBalance();}
}
