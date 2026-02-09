package com.busticketing.busticketingbackend.service;

import com.busticketing.busticketingbackend.model.Parcel;
import com.busticketing.busticketingbackend.repository.ParcelRepository;
import org.springframework.beans.factory.annotation.Autowired;
import org.springframework.stereotype.Service;
import java.util.List;

@Service
public class ParcelService {
    @Autowired
    private ParcelRepository parcelRepository;

    public Parcel bookParcel(Parcel parcel) {
        parcel.setStatus("BOOKED");
        // Simple price calculation logic: 50 base + 20 per kg
        double calculatedPrice = 50.0 + (parcel.getWeight() * 20.0);
        parcel.setPrice(calculatedPrice);
        
        // Generate a tracking number
        String trackingNumber = "PRL" + System.currentTimeMillis();
        parcel.setTrackingNumber(trackingNumber);
        
        return parcelRepository.save(parcel);
    }

    public List<Parcel> getParcelHistory(String username) {
        return parcelRepository.findByUsername(username);
    }

    public Parcel getParcelById(Long id) {
        if (id == null) return null;
        return parcelRepository.findById(id).orElse(null);
    }

    public Parcel getParcelByTrackingNumber(String trackingNumber) {
        return parcelRepository.findByTrackingNumber(trackingNumber).orElse(null);
    }
}
