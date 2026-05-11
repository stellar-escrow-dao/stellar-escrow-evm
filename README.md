# stellar-escrow-evm

Minimal, auditable Solidity escrow library for EVM chains. Ported from the Stellar/Soroban escrow pattern.

## Features
- Create trade with buyer, seller, arbitrator
- Buyer funds with ETH
- Buyer releases to seller on completion
- Either party can raise a dispute; arbitrator refunds buyer

## Usage

```solidity
Escrow escrow = new Escrow();
uint256 id = escrow.create(seller, arbitrator);
escrow.fund{value: 1 ether}(id);
escrow.release(id); // or dispute → refund
```

## Test

```bash
forge test
```

## Drips

This library is claimable on [Drips Network](https://drips.network). Projects that depend on it can stream funding directly to this repo.
