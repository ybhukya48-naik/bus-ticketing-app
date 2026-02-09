package com.busticketing.busticketingbackend.repository;

import com.busticketing.busticketingbackend.model.SeatLock;
import org.springframework.data.jpa.repository.JpaRepository;
import org.springframework.data.jpa.repository.Modifying;
import org.springframework.data.jpa.repository.Query;
import org.springframework.stereotype.Repository;
import org.springframework.transaction.annotation.Transactional;

import java.time.LocalDateTime;
import java.util.List;
import java.util.Optional;

@Repository
public interface SeatLockRepository extends JpaRepository<SeatLock, Long> {
    List<SeatLock> findByBusIdAndTravelDateAndExpiryTimeAfter(Long busId, String travelDate, LocalDateTime now);
    
    Optional<SeatLock> findByBusIdAndSeatNumberAndTravelDateAndExpiryTimeAfter(Long busId, Integer seatNumber, String travelDate, LocalDateTime now);
    
    @Transactional
    @Modifying
    @Query("DELETE FROM SeatLock s WHERE s.expiryTime < :now")
    void deleteExpiredLocks(LocalDateTime now);

    @Transactional
    @Modifying
    void deleteByBusIdAndUsername(Long busId, String username);

    @Transactional
    @Modifying
    @Query("DELETE FROM SeatLock s WHERE s.busId = :busId AND s.seatNumber IN :seatNumbers AND s.username = :username")
    void deleteByBusIdAndSeatNumbersAndUsername(Long busId, List<Integer> seatNumbers, String username);
}
