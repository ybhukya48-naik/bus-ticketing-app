package com.busticketing.busticketingbackend.service;

import com.busticketing.busticketingbackend.model.Wallet;
import com.busticketing.busticketingbackend.model.WalletTransaction;
import com.busticketing.busticketingbackend.repository.WalletRepository;
import org.springframework.beans.factory.annotation.Autowired;
import org.springframework.stereotype.Service;
import org.springframework.transaction.annotation.Transactional;

import java.time.LocalDateTime;
import java.util.Optional;

@Service
public class WalletService {

    @Autowired
    private WalletRepository walletRepository;

    public Optional<Wallet> getWalletByUsername(String username) {
        return walletRepository.findByUsername(username);
    }

    @Transactional
    public Wallet createWallet(String username) {
        Wallet wallet = new Wallet();
        wallet.setUsername(username);
        wallet.setBalance(0.0);
        wallet.setSavings(0.0);
        wallet.setCashback(0.0);
        return walletRepository.save(wallet);
    }

    @Transactional
    public void addFunds(String username, double amount, String title, String type) {
        Wallet wallet = walletRepository.findByUsername(username)
                .orElseGet(() -> createWallet(username));
        
        wallet.setBalance(wallet.getBalance() + amount);
        
        WalletTransaction transaction = new WalletTransaction();
        transaction.setTitle(title);
        transaction.setTimestamp(LocalDateTime.now());
        transaction.setAmount(amount);
        transaction.setType(type);
        transaction.setWallet(wallet);
        
        wallet.getTransactions().add(transaction);
        walletRepository.save(wallet);
    }

    @Transactional
    public void addCashback(String username, double amount, String description) {
        Wallet wallet = walletRepository.findByUsername(username)
                .orElseGet(() -> createWallet(username));
        
        wallet.setCashback(wallet.getCashback() + amount);
        wallet.setBalance(wallet.getBalance() + amount);
        
        WalletTransaction transaction = new WalletTransaction();
        transaction.setTitle(description);
        transaction.setTimestamp(LocalDateTime.now());
        transaction.setAmount(amount);
        transaction.setType("reward");
        transaction.setWallet(wallet);
        
        wallet.getTransactions().add(transaction);
        walletRepository.save(wallet);
    }
}
