package com.example.backend.modules.contacts.repository;

import com.example.backend.modules.contacts.entity.Contact;
import com.example.backend.modules.contacts.entity.ContactType;

import org.springframework.data.jpa.repository.JpaRepository;
import java.util.List;

public interface ContactRepository extends JpaRepository<Contact, Long> {
    List<Contact> findByActiveTrueOrderByNameAsc();

    List<Contact> findByActiveFalseOrderByNameAsc();

    List<Contact> findByIsCustomerTrueAndActiveTrueOrderByNameAsc();

    List<Contact> findByIsSupplierTrueAndActiveTrueOrderByNameAsc();

    List<Contact> findByContactTypeAndActiveTrueOrderByNameAsc(ContactType contactType);

    List<Contact> findByNameContainingIgnoreCaseAndActiveTrueOrderByNameAsc(String query);

    List<Contact> findByNameContainingIgnoreCaseAndActiveFalseOrderByNameAsc(String query);

    List<Contact> findByParentIdAndActiveTrueOrderByNameAsc(Long parentId);
}
