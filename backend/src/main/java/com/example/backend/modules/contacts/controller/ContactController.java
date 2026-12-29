package com.example.backend.modules.contacts.controller;

import com.example.backend.modules.contacts.entity.Contact;
import com.example.backend.modules.contacts.service.ContactService;

import org.springframework.http.HttpStatus;
import org.springframework.http.ResponseEntity;
import org.springframework.web.bind.annotation.*;

import java.util.List;
import java.util.Map;

@RestController
@RequestMapping("/api/contacts")
public class ContactController {

    private final ContactService contactService;

    public ContactController(ContactService contactService) {
        this.contactService = contactService;
    }

    @GetMapping
    public List<Contact> list(
            @RequestParam(required = false) String q,
            @RequestParam(required = false) String type) {
        return contactService.listContacts(q, type);
    }

    @GetMapping("/{id}")
    public ResponseEntity<Contact> getById(@PathVariable Long id) {
        return contactService.getById(id)
                .map(ResponseEntity::ok)
                .orElse(ResponseEntity.notFound().build());
    }

    @PostMapping
    public ResponseEntity<Contact> create(@RequestBody Contact contact) {
        return ResponseEntity.status(HttpStatus.CREATED)
                .body(contactService.create(contact));
    }

    @PutMapping("/{id}")
    public ResponseEntity<Contact> update(@PathVariable Long id, @RequestBody Contact incoming) {
        return contactService.update(id, incoming)
                .map(ResponseEntity::ok)
                .orElse(ResponseEntity.notFound().build());
    }

    @DeleteMapping("/{id}")
    public ResponseEntity<?> archive(@PathVariable Long id) {
        if (contactService.archive(id)) {
            return ResponseEntity.ok(Map.of("message", "Contact archived."));
        }
        return ResponseEntity.notFound().build();
    }


    @GetMapping("/{id}/children")
    public List<Contact> listChildren(@PathVariable Long id) {
        return contactService.listChildren(id);
    }

    @PostMapping("/{id}/children")
    public ResponseEntity<Contact> createChild(@PathVariable Long id, @RequestBody Contact child) {
        return contactService.createChild(id, child)
                .map(saved -> ResponseEntity.status(HttpStatus.CREATED).body(saved))
                .orElse(ResponseEntity.notFound().build());
    }

    @DeleteMapping("/{id}/permanent")
    public ResponseEntity<?> deletePermanently(@PathVariable Long id) {
        if (contactService.deletePermanently(id)) {
            return ResponseEntity.ok(Map.of("message", "Contact deleted permanently."));
        }
        return ResponseEntity.notFound().build();
    }

    @PutMapping("/{id}/unarchive")
    public ResponseEntity<?> unarchive(@PathVariable Long id) {
        if (contactService.unarchive(id)) {
            return ResponseEntity.ok(Map.of("message", "Contact restored."));
        }
        return ResponseEntity.notFound().build();
    }
}
