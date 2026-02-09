package com.busticketing.busticketingbackend.service;

import com.busticketing.busticketingbackend.model.Booking;
import com.busticketing.busticketingbackend.repository.BookingRepository;
import org.springframework.beans.factory.annotation.Autowired;
import org.springframework.stereotype.Service;

import java.util.List;

@Service
public class BookingService {

    @Autowired
    private BookingRepository bookingRepository;

    @Autowired
    private WalletService walletService;

    public Booking createBooking(Booking booking) {
        // Generate a unique QR code data
        String qrCodeData = java.util.UUID.randomUUID().toString();
        booking.setQrCodeData(qrCodeData);
        booking.setStatus("PENDING"); // Set initial status to PENDING
        return bookingRepository.save(booking);
    }

    public List<Booking> getBookingsByUsername(String username) {
        return bookingRepository.findByUsername(username);
    }

    public void updateBookingStatus(String bookingId, String status) {
        bookingRepository.findByQrCodeData(bookingId).ifPresent(booking -> {
            booking.setStatus(status);
            bookingRepository.save(booking);
        });
    }

    public boolean cancelBooking(Long id, String username) {
        if (id == null) return false;
        return bookingRepository.findById(id).map(booking -> {
            if (booking.getUsername().equals(username) && !"CANCELLED".equals(booking.getStatus())) {
                booking.setStatus("CANCELLED");
                bookingRepository.save(booking);
                
                // Process refund to wallet
                String refundTitle = "Refund for Booking " + booking.getBusNumber();
                walletService.addFunds(username, booking.getTotalPrice(), refundTitle, "credit");
                
                return true;
            }
            return false;
        }).orElse(false);
    }
}
