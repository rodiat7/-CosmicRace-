# CosmicRace 🚀

A decentralized galactic racing system built on the Stacks blockchain. Race through the cosmos, compete for prizes, and become the ultimate space champion!

## 🌟 Overview

CosmicRace is a smart contract that enables decentralized space racing competitions where pilots register with STX tokens, compete in races, and winners receive prize pools. The contract manages race cycles, participant registration, prize distribution, and maintains galactic racing records.

## 🎮 How It Works

1. **Race Launch**: The Space Commander launches a new race cycle
2. **Pilot Registration**: Pilots pay fuel costs (1 STX) to join the race
3. **Race Completion**: Race automatically completes when max pilots join, or can be manually finished
4. **Champion Selection**: A quantum randomization algorithm determines the winner
5. **Prize Distribution**: Champion receives the prize pool minus station fees
6. **Galactic Records**: Race results are permanently recorded on-chain

## 📋 Contract Details

### Constants
- **FUEL-COST**: 1,000,000 micro-STX (1 STX per race entry)
- **MIN-PILOTS**: 2 pilots minimum to finish a race
- **MAX-PILOTS**: 100 pilots maximum per race
- **STATION-FEE-PERCENT**: 5% fee for the space station operator

### Key Features
- **Decentralized Racing**: No centralized authority controls race outcomes
- **Transparent Randomization**: Champion selection uses block data for fairness
- **Prize Pool Management**: Automatic collection and distribution of entry fees
- **Race History**: Permanent on-chain record of all races and champions
- **Emergency Controls**: Safety mechanisms for contract management

## 🎯 Public Functions

### Race Management
- `launch-new-race()` - Start a new race cycle (Commander only)
- `register-for-race()` - Join the current race (costs 1 STX)
- `finish-race()` - Complete the race and select champion
- `force-finish-race()` - Manually finish race (Commander only)

### Emergency Functions
- `emergency-dock()` - Stop active race (Commander only)
- `emergency-credits-recovery()` - Recover contract balance when no active race

### Read-Only Functions
- `get-race-dashboard()` - Current race status and statistics
- `get-current-racers()` - List of registered pilots
- `has-pilot-registered(pilot)` - Check if pilot is registered
- `get-galactic-record(cycle)` - Historical race data
- `get-fuel-cost()` - Current entry fee

## 💰 Economics

### Entry Fee
Each pilot must pay **1 STX** to register for a race.

### Prize Distribution
- **95%** goes to the race champion
- **5%** goes to the space station (contract operator)

### Example Prize Calculation
- 20 pilots × 1 STX = 20 STX total pool
- Champion receives: 19 STX (95%)
- Station fee: 1 STX (5%)

## 🎲 Champion Selection Algorithm

The champion is selected using a deterministic but unpredictable algorithm:
```clarity
quantum-seed = cosmic-time + warp-speed + total-prize-credits
champion-position = quantum-seed % pilot-count
```

This ensures:
- **Fairness**: Every pilot has equal chance based on registration order
- **Transparency**: Algorithm is visible and auditable
- **Unpredictability**: Uses block data unknown at registration time

## 🚦 Race States

### Active Race
- Pilots can register
- Entry fees are collected
- Race can be completed when minimum pilots reached

### Inactive Race
- No registrations accepted
- Prize distribution completed
- New race can be launched

## 📊 Data Structures

### Race Dashboard
```clarity
{
  race-cycle: uint,      // Current race number
  race-live: bool,       // Is race accepting registrations
  prize-credits: uint,   // Current prize pool
  pilot-count: uint,     // Number of registered pilots
  fuel-cost: uint,       // Entry fee amount
  max-pilots: uint       // Maximum pilots per race
}
```

### Galactic Records
```clarity
{
  champion-pilot: principal,  // Winner's address
  credit-prize: uint,         // Prize amount received
  racers: uint,              // Number of participants
  finish-time: uint          // Block timestamp
}
```

## ⚠️ Error Codes

- `u100` - ERR-NOT-COMMANDER: Only space commander can perform this action
- `u101` - ERR-ALREADY-RACING: Pilot already registered for current race
- `u102` - ERR-RACE-FULL: Maximum pilots reached
- `u103` - ERR-INSUFFICIENT-CREDITS: Not enough STX for entry fee
- `u104` - ERR-NOT-ENOUGH-PILOTS: Minimum 2 pilots required to finish
- `u105` - ERR-RACE-NOT-LIVE: No active race available
- `u106` - ERR-CREDIT-TRANSFER-FAILED: STX transfer failed

## 🔒 Security Features

### Access Control
- Space Commander role for race management and emergencies
- Pilot registration restrictions (one per race, sufficient balance)

### Financial Safety
- Automatic prize distribution prevents funds being stuck
- Emergency recovery function for edge cases
- Station fees ensure sustainable operation

### Race Integrity
- Deterministic but unpredictable winner selection
- Transparent algorithms and on-chain verification
- Immutable race records

## 🛠️ Usage Examples

### For Pilots
```clarity
;; Check race status
(contract-call? .cosmic-race get-race-dashboard)

;; Register for race (requires 1 STX)
(contract-call? .cosmic-race register-for-race)

;; Check if registered
(contract-call? .cosmic-race has-pilot-registered tx-sender)
```

### For Space Commander
```clarity
;; Start new race
(contract-call? .cosmic-race launch-new-race)

;; Force finish race
(contract-call? .cosmic-race force-finish-race)

;; Emergency stop
(contract-call? .cosmic-race emergency-dock)
```

## 🎯 Race Completion Triggers

Races automatically complete when:
1. **Maximum pilots reached** (100 pilots)
2. **Manual completion** by any user (minimum 2 pilots required)
3. **Force completion** by Space Commander
