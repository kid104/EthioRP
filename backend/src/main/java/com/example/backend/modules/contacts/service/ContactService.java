package com.example.backend.modules.contacts.service;

import com.example.backend.modules.contacts.entity.Contact;
import com.example.backend.modules.contacts.entity.ContactType;
import com.example.backend.modules.contacts.repository.ContactRepository;

import org.springframework.stereotype.Service;
import org.springframework.transaction.annotation.Transactional;

import java.util.List;
import java.util.Optional;

@Service
public class ContactService {

    private final ContactRepository contactRepository;

    public ContactService(ContactRepository contactRepository) {
        this.contactRepository = contactRepository;
    }

    @Transactional(readOnly = true)
    public List<Contact> listContacts(String query, String type) {
        boolean isArchived = "archived".equalsIgnoreCase(type);
        if (query != null && !query.isBlank()) {
            String trimmed = query.trim();
            return isArchived
                    ? contactRepository.findByNameContainingIgnoreCaseAndActiveFalseOrderByNameAsc(trimmed)
                    : contactRepository.findByNameContainingIgnoreCaseAndActiveTrueOrderByNameAsc(trimmed);
        }
        if (isArchived) {
            return contactRepository.findByActiveFalseOrderByNameAsc();
        }
        if ("customer".equalsIgnoreCase(type)) {
            return contactRepository.findByIsCustomerTrueAndActiveTrueOrderByNameAsc();
        }
        if ("supplier".equalsIgnoreCase(type)) {
            return contactRepository.findByIsSupplierTrueAndActiveTrueOrderByNameAsc();
        }
        if ("company".equalsIgnoreCase(type)) {
            return contactRepository.findByContactTypeAndActiveTrueOrderByNameAsc(ContactType.COMPANY);
        }
        if ("person".equalsIgnoreCase(type)) {
            return contactRepository.findByContactTypeAndActiveTrueOrderByNameAsc(ContactType.PERSON);
        }
        return contactRepository.findByActiveTrueOrderByNameAsc();
    }

    @Transactional(readOnly = true)
    public Optional<Contact> getById(Long id) {
        return contactRepository.findById(id);
    }

    @Transactional
    public Contact create(Contact contact) {
        contact.setId(null);
        contact.setActive(true);
        return contactRepository.save(contact);
    }

    @Transactional
    public Optional<Contact> update(Long id, Contact incoming) {
        return contactRepository.findById(id).map(existing -> {
            existing.setName(incoming.getName());
            existing.setContactType(incoming.getContactType());
            existing.setEmail(incoming.getEmail());
            existing.setPhone(incoming.getPhone());
            existing.setMobile(incoming.getMobile());
            existing.setWebsite(incoming.getWebsite());
            existing.setJobTitle(incoming.getJobTitle());
            existing.setTinNumber(incoming.getTinNumber());
            existing.setInternalRef(incoming.getInternalRef());
            existing.setImageUrl(incoming.getImageUrl());
            existing.setStreet(incoming.getStreet());
            existing.setCity(incoming.getCity());
            existing.setRegion(incoming.getRegion());
            existing.setCountry(incoming.getCountry());
            existing.setCustomer(incoming.isCustomer());
            existing.setSupplier(incoming.isSupplier());
            existing.setNotes(incoming.getNotes());
            return contactRepository.save(existing);
        });
    }

    @Transactional
    public boolean archive(Long id) {
        return contactRepository.findById(id).map(existing -> {
            existing.setActive(false);
            contactRepository.save(existing);
            return true;
        }).orElse(false);
    }


    @Transactional(readOnly = true)
    public List<Contact> listChildren(Long parentId) {
        return contactRepository.findByParentIdAndActiveTrueOrderByNameAsc(parentId);
    }

    @Transactional
    public Optional<Contact> createChild(Long parentId, Contact child) {
        return contactRepository.findById(parentId).map(parent -> {
            child.setId(null);
            child.setParent(parent);
            child.setContactType(ContactType.PERSON);
            child.setActive(true);
            return contactRepository.save(child);
        });
    }

    @Transactional
    public boolean deletePermanently(Long id) {
        if (!contactRepository.existsById(id)) {
            return false;
        }
        contactRepository.deleteById(id);
        return true;
    }

    @Transactional
    public boolean unarchive(Long id) {
        return contactRepository.findById(id).map(existing -> {
            existing.setActive(true);
            contactRepository.save(existing);
            return true;
        }).orElse(false);
    }
}
