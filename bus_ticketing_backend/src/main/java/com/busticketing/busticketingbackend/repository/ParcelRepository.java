package com.busticketing.busticketingbackend.repository;

import com.busticketing.busticketingbackend.model.Parcel;
import org.springframework.data.jpa.repository.JpaRepository;
import org.springframework.stereotype.Repository;
import java.util.List;
import java.util.Optional;

@Repository
public interface ParcelRepository extends JpaRepository<Parcel, Long> {
    List<Parcel> findByUsername(String username);
    Optional<Parcel> findByTrackingNumber(String trackingNumber);
}
