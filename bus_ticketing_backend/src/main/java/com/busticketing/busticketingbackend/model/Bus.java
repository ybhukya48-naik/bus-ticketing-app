package com.busticketing.busticketingbackend.model;

import jakarta.persistence.Column;
import jakarta.persistence.Entity;
import jakarta.persistence.GeneratedValue;
import jakarta.persistence.GenerationType;
import jakarta.persistence.Id;
import jakarta.persistence.Table;

@Entity
@Table(name = "buses")
public class Bus {
    @Id
    @GeneratedValue(strategy = GenerationType.IDENTITY)
    private Long id;

    @Column(name = "bus_number")
    private String busNumber;

    @Column(name = "route")
    private String route;

    @Column(name = "capacity")
    private int capacity;

    @Column(name = "available_seats")
    private int availableSeats;

    @Column(name = "current_location")
    private String currentLocation;

    @Column(name = "latitude")
    private Double latitude;

    @Column(name = "longitude")
    private Double longitude;

    @Column(name = "rating")
    private double rating;

    @Column(name = "price")
    private double price;

    @Column(name = "health_score")
    private int healthScore;

    @Column(name = "delay_probability")
    private int delayProbability;

    @Column(name = "crowd_level")
    private String crowdLevel; // LOW, MEDIUM, HIGH

    @Column(name = "route_stops_order", columnDefinition = "TEXT")
    private String routeStopsOrder; // Field for real-time bus data from GitHub

    public Bus() {
    }

    public Bus(Long id, String busNumber, String route, int capacity, int availableSeats, String currentLocation, Double latitude, Double longitude, double rating, double price, int healthScore, int delayProbability, String crowdLevel, String routeStopsOrder) {
        this.id = id;
        this.busNumber = busNumber;
        this.route = route;
        this.capacity = capacity;
        this.availableSeats = availableSeats;
        this.currentLocation = currentLocation;
        this.latitude = latitude;
        this.longitude = longitude;
        this.rating = rating;
        this.price = price;
        this.healthScore = healthScore;
        this.delayProbability = delayProbability;
        this.crowdLevel = crowdLevel;
        this.routeStopsOrder = routeStopsOrder;
    }

    // Getters and Setters
    public int getHealthScore() {
        return healthScore;
    }

    public void setHealthScore(int healthScore) {
        this.healthScore = healthScore;
    }

    public int getDelayProbability() {
        return delayProbability;
    }

    public void setDelayProbability(int delayProbability) {
        this.delayProbability = delayProbability;
    }

    public String getCrowdLevel() {
        return crowdLevel;
    }

    public void setCrowdLevel(String crowdLevel) {
        this.crowdLevel = crowdLevel;
    }

    public String getRouteStopsOrder() {
        return routeStopsOrder;
    }

    public void setRouteStopsOrder(String routeStopsOrder) {
        this.routeStopsOrder = routeStopsOrder;
    }

    public Long getId() {
        return id;
    }

    public void setId(Long id) {
        this.id = id;
    }

    public String getBusNumber() {
        return busNumber;
    }

    public void setBusNumber(String busNumber) {
        this.busNumber = busNumber;
    }

    public String getRoute() {
        return route;
    }

    public void setRoute(String route) {
        this.route = route;
    }

    public int getCapacity() {
        return capacity;
    }

    public void setCapacity(int capacity) {
        this.capacity = capacity;
    }

    public int getAvailableSeats() {
        return availableSeats;
    }

    public void setAvailableSeats(int availableSeats) {
        this.availableSeats = availableSeats;
    }

    public String getCurrentLocation() {
        return currentLocation;
    }

    public void setCurrentLocation(String currentLocation) {
        this.currentLocation = currentLocation;
    }

    public Double getLatitude() {
        return latitude;
    }

    public void setLatitude(Double latitude) {
        this.latitude = latitude;
    }

    public Double getLongitude() {
        return longitude;
    }

    public void setLongitude(Double longitude) {
        this.longitude = longitude;
    }

    public double getRating() {
        return rating;
    }

    public void setRating(double rating) {
        this.rating = rating;
    }

    public double getPrice() {
        return price;
    }

    public void setPrice(double price) {
        this.price = price;
    }
}