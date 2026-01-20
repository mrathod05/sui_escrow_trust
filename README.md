# A Generic Escrow & Reputation on Sui

A decentralized protocol enabling secure, trustless trading of any digital asset on the Sui Network. It features a decoupled Reputation System that automatically rewards good behavior across different trading contracts.

Unlike traditional EVM or Aptos escrows that are often hardcoded for specific tokens, this utilizes Sui's **Generics** and **Dynamic Object Fields** to handle any object type (`Coin<T>`, `NFT`, `GameItem`) without code changes.

## 🏗 Architecture

The protocol consists of two decoupled modules:

1. **`reputation.move`**: A standalone service that issues `Reputation` objects (Soulbound) to users. It exposes a privileged function `update_score` protected by a `ServiceCap`.

2. **`escrow.move`**: A generic escrow logic (`Escrow<T>`) that holds assets. It possesses the `ServiceCap`, allowing it to communicate with the Reputation module and boost a seller's score upon a successful trade.

### The "Service Cap" Pattern

This project demonstrates the **Object Capability Model**:

- The `Reputation` contract does not know the `Escrow` contract exists.
- The `Reputation` contract trusts anyone holding the `ServiceCap` object.
- By giving the `ServiceCap` to the `Escrow` contract, we authorize it to update scores.
- **Benefit**: We can swap the Escrow contract for a different trading engine later without migrating the Reputation system.

## 🚀 Key Technical Features

### 1. Generic Asset Support (`<T>`)

Aptos often requires specific Token standards (TokenV1/V2). Sui allows us to write functions over any object with the `key + store` abilities:

```move
// Works for SUI Coins, Game Swords, or Domain Names
public fun create_ask<T: key + store>(item: T, ...)
```

### 2. Dynamic Object Fields (DOF)

Instead of defining a specific field for the asset in the struct, we use `dof` to attach the generic asset `T` as a child of the Escrow object. This prevents type mismatches and keeps the parent struct clean.

### 3. Inter-Module Composability

The project shows how to manage dependencies between contracts using Capabilities (`&ServiceCap`) rather than address allow-lists (`assert!(sender == @admin)`).

## ⚔️ Traditional vs. Sui Approach

| Feature       | Traditional (EVM/Aptos)          | Escrow trust(Sui)                 |
| ------------- | -------------------------------- | --------------------------------- |
| Asset Types   | Hardcoded per token standard     | Generic `<T: key + store>`        |
| Storage       | Nested structs or mappings       | Dynamic Object Fields             |
| Authorization | `require(msg.sender == owner)`   | Capability objects (`ServiceCap`) |
| Composability | Tight coupling between contracts | Decoupled modules via caps        |
