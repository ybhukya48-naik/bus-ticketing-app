package com.busticketing.busticketingbackend.controller;

import com.busticketing.busticketingbackend.model.Parcel;
import com.busticketing.busticketingbackend.service.ParcelService;
import org.springframework.beans.factory.annotation.Autowired;
import org.springframework.http.ResponseEntity;
import org.springframework.security.core.Authentication;
import org.springframework.web.bind.annotation.*;

import java.util.List;

@RestController
@RequestMapping("/api/parcels")
public class ParcelController {

    @Autowired
    private ParcelService parcelService;

    @PostMapping("/book")
    public ResponseEntity<Parcel> bookParcel(@RequestBody Parcel parcel, Authentication authentication) {
        String username = authentication.getName();
        parcel.setUsername(username);
        return ResponseEntity.ok(parcelService.bookParcel(parcel));
    }

    @GetMapping("/history")
    public ResponseEntity<List<Parcel>> getParcelHistory(Authentication authentication) {
        String username = authentication.getName();
        return ResponseEntity.ok(parcelService.getParcelHistory(username));
    }

    @GetMapping("/track/{trackingNumber}")
    public ResponseEntity<Parcel> trackParcel(@PathVariable String trackingNumber) {
        Parcel parcel = parcelService.getParcelByTrackingNumber(trackingNumber);
        if (parcel != null) {
            return ResponseEntity.ok(parcel);
        } else {
            return ResponseEntity.notFound().build();
        }
    }

    @GetMapping("/{id}")
    public ResponseEntity<Parcel> getParcelById(@PathVariable Long id) {
        Parcel parcel = parcelService.getParcelById(id);
        if (parcel != null) {
            return ResponseEntity.ok(parcel);
        }
        return ResponseEntity.notFound().build();
    }
}
