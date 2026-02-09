package com.busticketing.busticketingbackend.model;

import jakarta.persistence.*;

@Entity
@Table(name = "parcels")
public class Parcel {
    @Id
    @GeneratedValue(strategy = GenerationType.IDENTITY)
    private Long id;

    @Column(nullable = false)
    private String senderName;

    @Column(nullable = false)
    private String senderPhone;

    @Column(nullable = false)
    private String receiverName;

    @Column(nullable = false)
    private String receiverPhone;

    @Column(nullable = false)
    private String origin;

    @Column(nullable = false)
    private String destination;

    private double weight;
    private String parcelType; // e.g., Documents, Electronics, Fragile, Others
    private String status; // BOOKED, IN_TRANSIT, DELIVERED, CANCELLED
    private String bookingDate;
    private double price;
    private String username; // User who booked the service
    private String trackingNumber;

    public Parcel() {
    }

    public Parcel(String senderName, String senderPhone, String receiverName, String receiverPhone, String origin, String destination, double weight, String parcelType, String status, String bookingDate, double price, String username, String trackingNumber) {
        this.senderName = senderName;
        this.senderPhone = senderPhone;
        this.receiverName = receiverName;
        this.receiverPhone = receiverPhone;
        this.origin = origin;
        this.destination = destination;
        this.weight = weight;
        this.parcelType = parcelType;
        this.status = status;
        this.bookingDate = bookingDate;
        this.price = price;
        this.username = username;
        this.trackingNumber = trackingNumber;
    }

    // Getters and Setters
    public Long getId() { return id; }
    public void setId(Long id) { this.id = id; }

    public String getSenderName() { return senderName; }
    public void setSenderName(String senderName) { this.senderName = senderName; }

    public String getSenderPhone() { return senderPhone; }
    public void setSenderPhone(String senderPhone) { this.senderPhone = senderPhone; }

    public String getReceiverName() { return receiverName; }
    public void setReceiverName(String receiverName) { this.receiverName = receiverName; }

    public String getReceiverPhone() { return receiverPhone; }
    public void setReceiverPhone(String receiverPhone) { this.receiverPhone = receiverPhone; }

    public String getOrigin() { return origin; }
    public void setOrigin(String origin) { this.origin = origin; }

    public String getDestination() { return destination; }
    public void setDestination(String destination) { this.destination = destination; }

    public double getWeight() { return weight; }
    public void setWeight(double weight) { this.weight = weight; }

    public String getParcelType() { return parcelType; }
    public void setParcelType(String parcelType) { this.parcelType = parcelType; }

    public String getStatus() { return status; }
    public void setStatus(String status) { this.status = status; }

    public String getBookingDate() { return bookingDate; }
    public void setBookingDate(String bookingDate) { this.bookingDate = bookingDate; }

    public double getPrice() { return price; }
    public void setPrice(double price) { this.price = price; }

    public String getUsername() { return username; }
    public void setUsername(String username) { this.username = username; }

    public String getTrackingNumber() { return trackingNumber; }
    public void setTrackingNumber(String trackingNumber) { this.trackingNumber = trackingNumber; }
}
