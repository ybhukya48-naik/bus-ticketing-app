package com.busticketing.busticketingbackend.model;

import jakarta.persistence.*;
import java.time.LocalDateTime;

@Entity
@Table(name = "seat_locks")
public class SeatLock {
    @Id
    @GeneratedValue(strategy = GenerationType.IDENTITY)
    private Long id;

    @Column(nullable = false)
    private Long busId;

    @Column(nullable = false)
    private Integer seatNumber;

    @Column(nullable = false)
    private String username;

    @Column(nullable = false)
    private String travelDate;

    @Column(nullable = false)
    private LocalDateTime lockTime;

    @Column(nullable = false)
    private LocalDateTime expiryTime;

    public SeatLock() {
    }

    public SeatLock(Long busId, Integer seatNumber, String username, String travelDate, LocalDateTime lockTime, LocalDateTime expiryTime) {
        this.busId = busId;
        this.seatNumber = seatNumber;
        this.username = username;
        this.travelDate = travelDate;
        this.lockTime = lockTime;
        this.expiryTime = expiryTime;
    }

    // Getters and Setters
    public Long getId() { return id; }
    public void setId(Long id) { this.id = id; }

    public Long getBusId() { return busId; }
    public void setBusId(Long busId) { this.busId = busId; }

    public Integer getSeatNumber() { return seatNumber; }
    public void setSeatNumber(Integer seatNumber) { this.seatNumber = seatNumber; }

    public String getUsername() { return username; }
    public void setUsername(String username) { this.username = username; }

    public String getTravelDate() { return travelDate; }
    public void setTravelDate(String travelDate) { this.travelDate = travelDate; }

    public LocalDateTime getLockTime() { return lockTime; }
    public void setLockTime(LocalDateTime lockTime) { this.lockTime = lockTime; }

    public LocalDateTime getExpiryTime() { return expiryTime; }
    public void setExpiryTime(LocalDateTime expiryTime) { this.expiryTime = expiryTime; }

    public boolean isExpired() {
        return LocalDateTime.now().isAfter(expiryTime);
    }
}
