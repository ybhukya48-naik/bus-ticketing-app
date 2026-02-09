package com.busticketing.busticketingbackend.service;

import com.busticketing.busticketingbackend.model.Bus;
import com.busticketing.busticketingbackend.repository.BusRepository;
import org.springframework.beans.factory.annotation.Autowired;
import org.springframework.scheduling.annotation.Scheduled;
import org.springframework.stereotype.Service;

import java.time.LocalTime;
import java.util.List;
import java.util.Random;

@Service
public class BusAIService {

    @Autowired
    private BusRepository busRepository;

    private final Random random = new Random();

    /**
     * Periodically update bus metrics every 30 seconds to simulate dynamic AI-driven data.
     */
    @Scheduled(fixedRate = 30000)
    public void updateBusMetrics() {
        List<Bus> buses = busRepository.findAll();
        LocalTime now = LocalTime.now();
        boolean isPeakHour = isPeakHour(now);

        for (Bus bus : buses) {
            // 1. Update Delay Probability
            int baseDelay = isPeakHour ? 40 : 5;
            // Add randomness and factor in health score (lower health -> higher delay risk)
            int healthFactor = (100 - bus.getHealthScore()) / 2;
            int delayProb = baseDelay + random.nextInt(20) + healthFactor;
            bus.setDelayProbability(Math.min(delayProb, 100));

            // 2. Update Crowd Level based on available seats
            double fillRatio = 1.0 - ((double) bus.getAvailableSeats() / bus.getCapacity());
            if (fillRatio < 0.3) {
                bus.setCrowdLevel("LOW");
            } else if (fillRatio < 0.7) {
                bus.setCrowdLevel("MEDIUM");
            } else {
                bus.setCrowdLevel("HIGH");
            }

            // 3. Dynamic Pricing (Surge Pricing)
            // Base price is kept, but we add a surge factor if crowd is high or it's peak hour
            double surgeFactor = 1.0;
            if (isPeakHour) surgeFactor += 0.2;
            if ("HIGH".equals(bus.getCrowdLevel())) surgeFactor += 0.15;
            
            // Assuming we don't want to permanently overwrite the base price in this simple simulation,
            // but for MVP, we'll just fluctuate it slightly.
            // In a real app, price would be calculated on the fly.
            double basePrice = 25.0; // Default base
            bus.setPrice(basePrice * surgeFactor);

            // 4. Health Score fluctuation (simulating vehicle wear/telemetry)
            int health = bus.getHealthScore();
            health += random.nextInt(3) - 1; // +/- 1%
            bus.setHealthScore(Math.max(50, Math.min(100, health)));

            busRepository.save(bus);
        }
        System.out.println("AI Service: Updated metrics for " + buses.size() + " buses.");
    }

    private boolean isPeakHour(LocalTime time) {
        int hour = time.getHour();
        return (hour >= 8 && hour <= 10) || (hour >= 17 && hour <= 20);
    }
}
