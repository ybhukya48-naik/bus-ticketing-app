package com.busticketing.busticketingbackend.service;

import com.busticketing.busticketingbackend.model.SeatLock;
import com.busticketing.busticketingbackend.repository.SeatLockRepository;
import org.springframework.beans.factory.annotation.Autowired;
import org.springframework.scheduling.annotation.Scheduled;
import org.springframework.stereotype.Service;
import org.springframework.transaction.annotation.Transactional;

import java.time.LocalDateTime;
import java.util.List;
import java.util.stream.Collectors;

@Service
public class SeatLockService {

    @Autowired
    private SeatLockRepository seatLockRepository;

    @Autowired
    private com.busticketing.busticketingbackend.repository.BookingRepository bookingRepository;

    private static final int LOCK_DURATION_MINUTES = 10;

    public List<Integer> getLockedSeats(Long busId, String travelDate) {
        String dateToQuery = (travelDate == null || travelDate.isEmpty()) ? "" : travelDate;
        if (dateToQuery.length() > 10) {
            dateToQuery = dateToQuery.substring(0, 10);
        }
        
        List<Integer> lockedSeats = seatLockRepository.findByBusIdAndTravelDateAndExpiryTimeAfter(busId, dateToQuery, LocalDateTime.now())
                .stream()
                .map(SeatLock::getSeatNumber)
                .collect(Collectors.toList());

        // Also add seats from successful bookings for the specific travel date
        List<com.busticketing.busticketingbackend.model.Booking> bookings;
        if (dateToQuery.isEmpty()) {
            bookings = bookingRepository.findByBusId(busId);
        } else {
            // Use the new travelDate field for accurate filtering
            bookings = bookingRepository.findByBusIdAndTravelDate(busId, dateToQuery);
        }
        
        for (com.busticketing.busticketingbackend.model.Booking booking : bookings) {
            if (booking.getSeats() != null && !booking.getSeats().isEmpty()) {
                String[] seatArray = booking.getSeats().split(",");
                for (String s : seatArray) {
                    try {
                        lockedSeats.add(Integer.parseInt(s.trim()));
                    } catch (NumberFormatException e) {
                        // Ignore invalid seat numbers
                    }
                }
            }
        }

        return lockedSeats.stream().distinct().collect(Collectors.toList());
    }

    @Transactional
    public boolean lockSeats(Long busId, List<Integer> seatNumbers, String username, String travelDate) {
        LocalDateTime now = LocalDateTime.now();
        LocalDateTime expiry = now.plusMinutes(LOCK_DURATION_MINUTES);
        
        String formattedDate = (travelDate == null || travelDate.isEmpty()) ? "" : travelDate;
        if (formattedDate.length() > 10) {
            formattedDate = formattedDate.substring(0, 10);
        }

        // Check if any of the seats are already locked or booked for this date
        List<Integer> currentlyLockedOrBooked = getLockedSeats(busId, formattedDate);
        for (Integer seatNumber : seatNumbers) {
            if (currentlyLockedOrBooked.contains(seatNumber)) {
                return false; // Already locked or booked
            }
        }

        // Create new locks
        for (Integer seatNumber : seatNumbers) {
            SeatLock lock = new SeatLock(busId, seatNumber, username, formattedDate, now, expiry);
            seatLockRepository.save(lock);
        }

        return true;
    }

    @Transactional
    public void unlockSeats(Long busId, List<Integer> seatNumbers, String username) {
        seatLockRepository.deleteByBusIdAndSeatNumbersAndUsername(busId, seatNumbers, username);
    }

    @Scheduled(fixedRate = 60000) // Every minute
    public void cleanupExpiredLocks() {
        seatLockRepository.deleteExpiredLocks(LocalDateTime.now());
    }
}
