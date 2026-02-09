package com.busticketing.busticketingbackend;

import org.springframework.boot.SpringApplication;
import org.springframework.boot.autoconfigure.SpringBootApplication;
import org.springframework.boot.context.properties.EnableConfigurationProperties;
import com.busticketing.busticketingbackend.config.AppProperties;
import com.busticketing.busticketingbackend.config.StripeProperties;
import com.busticketing.busticketingbackend.config.RazorpayProperties;

import com.busticketing.busticketingbackend.model.Bus;
import com.busticketing.busticketingbackend.service.BusService;
import org.springframework.boot.CommandLineRunner;
import org.springframework.context.annotation.Bean;
import org.springframework.scheduling.annotation.EnableScheduling;

@SpringBootApplication
@EnableScheduling
@EnableConfigurationProperties({AppProperties.class, StripeProperties.class, RazorpayProperties.class})
public class BusTicketingBackendApplication {

    public static void main(String[] args) {
		System.out.println("Starting Bus Ticketing Backend Application...");
		String port = System.getenv("PORT");
		if (port != null && !port.isEmpty()) {
			System.out.println("Detected PORT environment variable: " + port + ". Setting server.port property.");
			System.setProperty("server.port", port);
		} else {
			System.out.println("No PORT environment variable detected, defaulting to 10000 via application.properties");
		}
		SpringApplication.run(BusTicketingBackendApplication.class, args);
		System.out.println("Application started successfully!");
	}

    @Bean
    public CommandLineRunner commandLineRunner(BusService busService) {
        return args -> {
            System.out.println("CommandLineRunner: App is fully up and running!");
            
            if (busService.getAllBuses().isEmpty()) {
                System.out.println("No buses found, creating dummy bus for testing...");
                Bus bus = new Bus();
                bus.setBusNumber("TS09UB1234");
                bus.setRoute("10H");
                bus.setCapacity(40);
                bus.setAvailableSeats(25);
                bus.setCurrentLocation("Secunderabad");
                bus.setRating(4.5);
                bus.setPrice(25.0);
                bus.setLatitude(17.4483);
                bus.setLongitude(78.5123);
                bus.setHealthScore(92);
                bus.setDelayProbability(5);
                bus.setCrowdLevel("LOW");
                busService.saveBus(bus);
                System.out.println("Dummy bus created: TS09UB1234");
            }
        };
    }
}
