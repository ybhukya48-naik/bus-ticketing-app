package com.busticketing.busticketingbackend.controller;

import com.busticketing.busticketingbackend.model.Wallet;
import com.busticketing.busticketingbackend.service.WalletService;
import org.slf4j.Logger;
import org.slf4j.LoggerFactory;
import org.springframework.beans.factory.annotation.Autowired;
import org.springframework.http.ResponseEntity;
import org.springframework.security.core.Authentication;
import org.springframework.security.core.context.SecurityContextHolder;
import org.springframework.web.bind.annotation.*;

import java.util.Map;

@RestController
@RequestMapping("/api/wallet")
@CrossOrigin(origins = "*", maxAge = 3600)
public class WalletController {

    private static final Logger logger = LoggerFactory.getLogger(WalletController.class);

    @Autowired
    private WalletService walletService;

    @GetMapping
    public ResponseEntity<Wallet> getWalletDetails() {
        Authentication authentication = SecurityContextHolder.getContext().getAuthentication();
        String username = authentication.getName();
        logger.info("Fetching wallet details for user: {}", username);
        
        return walletService.getWalletByUsername(username)
                .map(ResponseEntity::ok)
                .orElseGet(() -> ResponseEntity.ok(walletService.createWallet(username)));
    }

    @PostMapping("/add")
    public ResponseEntity<Void> addFunds(@RequestBody Map<String, Double> request) {
        Authentication authentication = SecurityContextHolder.getContext().getAuthentication();
        String username = authentication.getName();
        Double amount = request.get("amount");
        
        if (amount == null || amount <= 0) {
            return ResponseEntity.badRequest().build();
        }
        
        logger.info("Adding {} to wallet for user: {}", amount, username);
        walletService.addFunds(username, amount, "Added to Wallet", "credit");
        return ResponseEntity.ok().build();
    }

    @PostMapping("/cashback")
    public ResponseEntity<Void> addCashback(@RequestBody Map<String, Object> request) {
        Authentication authentication = SecurityContextHolder.getContext().getAuthentication();
        String username = authentication.getName();
        
        Object amountObj = request.get("amount");
        Double amount = null;
        if (amountObj instanceof Number) {
            amount = ((Number) amountObj).doubleValue();
        }
        
        String description = (String) request.get("description");
        
        if (amount == null || amount <= 0 || description == null) {
            return ResponseEntity.badRequest().build();
        }
        
        logger.info("Processing cashback of {} for user: {}", amount, username);
        walletService.addCashback(username, amount, description);
        return ResponseEntity.ok().build();
    }
}
