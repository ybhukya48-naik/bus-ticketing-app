package com.busticketing.busticketingbackend.controller;

import com.busticketing.busticketingbackend.service.SeatLockService;
import org.springframework.beans.factory.annotation.Autowired;
import org.springframework.http.ResponseEntity;
import org.springframework.security.core.Authentication;
import org.springframework.web.bind.annotation.*;

import java.util.List;
import java.util.Map;

@RestController
@RequestMapping("/api/seats")
@CrossOrigin(origins = "*", maxAge = 3600)
public class SeatLockController {

    @Autowired
    private SeatLockService seatLockService;

    @GetMapping("/status/{busId}")
    public ResponseEntity<List<Integer>> getLockedSeats(
            @PathVariable Long busId,
            @RequestParam(required = false) String date) {
        return ResponseEntity.ok(seatLockService.getLockedSeats(busId, date != null ? date : ""));
    }

    @PostMapping("/lock")
    public ResponseEntity<?> lockSeats(@RequestBody Map<String, Object> request, Authentication authentication) {
        try {
            Long busId = Long.valueOf(request.get("busId").toString());
            Object seatsObj = request.get("seats");
            List<Integer> seatNumbers = new java.util.ArrayList<>();
            if (seatsObj instanceof List) {
                for (Object o : (List<?>) seatsObj) {
                    seatNumbers.add(Integer.valueOf(o.toString()));
                }
            }
            String travelDate = request.getOrDefault("date", "").toString();
            String username = authentication.getName();

            boolean success = seatLockService.lockSeats(busId, seatNumbers, username, travelDate);
            if (success) {
                return ResponseEntity.ok().build();
            } else {
                return ResponseEntity.status(409).body("One or more seats are already locked.");
            }
        } catch (Exception e) {
            return ResponseEntity.status(500).body("Error locking seats: " + e.getMessage());
        }
    }

    @PostMapping("/unlock")
    public ResponseEntity<?> unlockSeats(@RequestBody Map<String, Object> request, Authentication authentication) {
        try {
            Long busId = Long.valueOf(request.get("busId").toString());
            Object seatsObj = request.get("seats");
            List<Integer> seatNumbers = new java.util.ArrayList<>();
            if (seatsObj instanceof List) {
                for (Object o : (List<?>) seatsObj) {
                    seatNumbers.add(Integer.valueOf(o.toString()));
                }
            }
            String username = authentication.getName();

            seatLockService.unlockSeats(busId, seatNumbers, username);
            return ResponseEntity.ok().build();
        } catch (Exception e) {
            return ResponseEntity.status(500).body("Error unlocking seats: " + e.getMessage());
        }
    }
}
