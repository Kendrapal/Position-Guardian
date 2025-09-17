# DeFi Position Guardian - Liquidation Protection Protocol

A comprehensive decentralized finance risk management system that provides automated liquidation protection through intelligent position monitoring, dynamic collateral management, and community-backed emergency interventions.

## Overview

The DeFi Position Guardian is a smart contract built on Stacks blockchain that helps users protect their leveraged positions from liquidation events in volatile market conditions. The protocol offers customizable risk profiles, predictive liquidation alerts, and autonomous position stabilization mechanisms.

## Key Features

- **Continuous Position Health Monitoring**: Real-time tracking with predictive risk analytics
- **Automated Collateral Reinforcement**: Emergency intervention system to prevent liquidations
- **User-Configurable Protection**: Customizable risk tolerance and protection parameters
- **Decentralized Emergency Fund**: Community-backed rescue operations with transparent governance
- **Comprehensive Analytics**: Liquidation prevention metrics and historical data tracking
- **Community Governance**: Equitable fee distribution and decentralized decision making

## Contract Constants

### Risk Management Parameters
- **Minimum Safe Collateral Ratio**: 150% (1500 basis points)
- **Critical Liquidation Threshold**: 120% (1200 basis points)
- **Protection Service Fee Rate**: 1% (100 basis points)
- **Maximum Emergency Assistance**: 1,000,000 STX

### Error Codes
- `ERR-UNAUTHORIZED-ACCESS (u1001)`: Transaction sender lacks required permissions
- `ERR-INSUFFICIENT-BALANCE (u1002)`: Insufficient funds for requested operation
- `ERR-POSITION-NOT-FOUND (u1003)`: User position does not exist
- `ERR-INVALID-AMOUNT (u1004)`: Invalid amount specified
- `ERR-UNSAFE-COLLATERAL-RATIO (u1005)`: Operation would create unsafe position
- `ERR-PROTECTION-ALREADY-ENABLED (u1006)`: Protection service already active
- `ERR-PROTECTION-NOT-ACTIVE (u1007)`: Protection service not enabled
- `ERR-RISK-THRESHOLD-INVALID (u1008)`: Risk threshold outside valid range
- `ERR-EMERGENCY-FUND-INSUFFICIENT (u1009)`: Emergency fund lacks sufficient balance
- `ERR-PROTOCOL-PAUSED (u1010)`: Protocol operations are currently paused
- `ERR-INVALID-PRINCIPAL-ADDRESS (u1011)`: Invalid principal address provided
- `ERR-INVALID-EMERGENCY-CONTACT (u1012)`: Invalid emergency contact address

## Core Functions

### Position Management

#### `deposit-additional-collateral`
```clarity
(deposit-additional-collateral (new-collateral-amount uint))
```
Allows users to deposit additional STX as collateral to strengthen their position.

**Parameters:**
- `new-collateral-amount`: Amount of STX to deposit

**Returns:** Updated total collateral amount

#### `withdraw-collateral-safely`
```clarity
(withdraw-collateral-safely (requested-withdrawal-amount uint))
```
Enables safe withdrawal of collateral while maintaining minimum safety requirements.

**Parameters:**
- `requested-withdrawal-amount`: Amount of STX to withdraw

**Returns:** Remaining collateral amount after withdrawal

### Protection Services

#### `activate-liquidation-protection`
```clarity
(activate-liquidation-protection)
```
Enables liquidation protection service for the user's position. Requires payment of protection service fee.

**Returns:** Protection activation status

#### `deactivate-liquidation-protection`
```clarity
(deactivate-liquidation-protection)
```
Disables liquidation protection service for the user's position.

**Returns:** Protection deactivation status

#### `configure-protection-preferences`
```clarity
(configure-protection-preferences 
  (enable-automatic-topup bool)
  (emergency-contact-wallet (optional principal))
  (maximum-emergency-assistance uint)
  (custom-risk-alert-level uint))
```
Configures personalized protection parameters and emergency contact settings.

**Parameters:**
- `enable-automatic-topup`: Enable automatic collateral top-up
- `emergency-contact-wallet`: Optional trusted emergency responder address
- `maximum-emergency-assistance`: Maximum emergency intervention limit
- `custom-risk-alert-level`: Custom risk warning threshold

### Emergency Operations

#### `execute-position-rescue-operation`
```clarity
(execute-position-rescue-operation (endangered-user-address principal) (rescue-collateral-amount uint))
```
Executes emergency intervention to rescue at-risk positions using community emergency funds.

**Parameters:**
- `endangered-user-address`: Address of the user whose position needs rescue
- `rescue-collateral-amount`: Amount of collateral to inject

**Returns:** Amount of rescue collateral provided

### Administrative Functions

#### `synchronize-external-debt-data`
```clarity
(synchronize-external-debt-data (target-user-address principal) (updated-debt-amount uint))
```
Updates user debt information from external lending protocols. (Admin only)

#### `document-liquidation-occurrence`
```clarity
(document-liquidation-occurrence 
  (liquidated-user-address principal)
  (liquidated-debt-value uint)
  (confiscated-collateral-value uint))
```
Records liquidation events for tracking and analysis. (Admin only)

#### `toggle-protocol-operational-state`
```clarity
(toggle-protocol-operational-state)
```
Enables or disables protocol operations. (Admin only)

#### `withdraw-emergency-fund-reserves`
```clarity
(withdraw-emergency-fund-reserves (withdrawal-amount uint))
```
Withdraws funds from the emergency response fund. (Admin only)

## Read-Only Functions

### `get-user-position-details`
Returns comprehensive position information for a user including collateral, debt, protection status, and fee history.

### `calculate-position-health-ratio`
Calculates the current collateralization ratio for risk assessment.

### `evaluate-liquidation-danger-level`
Assesses whether a position is at risk of liquidation based on current health ratio.

### `get-user-protection-settings`
Retrieves user's protection configuration preferences.

### `compute-protection-service-cost`
Calculates the required protection service fee based on collateral amount.

### `get-protocol-status-overview`
Provides comprehensive protocol statistics and metrics.

### `get-liquidation-event-details`
Retrieves details of specific liquidation events by event ID.

## Data Structures

### User Position Registry
```clarity
{
  total-collateral-deposited: uint,
  current-debt-obligation: uint,
  protection-service-active: bool,
  last-position-modification-block: uint,
  total-protection-fees-contributed: uint
}
```

### Protection Preference Settings
```clarity
{
  auto-collateral-topup-enabled: bool,
  trusted-emergency-responder: (optional principal),
  maximum-emergency-intervention-limit: uint,
  personalized-risk-warning-threshold: uint
}
```

### Liquidation Event Archive
```clarity
{
  affected-user-address: principal,
  liquidated-debt-amount: uint,
  confiscated-collateral-amount: uint,
  liquidation-occurrence-block: uint,
  protection-was-active: bool
}
```

## Usage Example

### Basic Position Setup
1. Deploy collateral: `(deposit-additional-collateral u1000000)`
2. Activate protection: `(activate-liquidation-protection)`
3. Configure preferences: `(configure-protection-preferences true none u500000 u1300)`

### Emergency Response
If a position becomes endangered, authorized responders can execute rescue operations using community funds to prevent liquidation.

## Security Considerations

- Only the contract deployer has administrative privileges
- All user operations require protocol to be in active state
- Collateral withdrawals enforce minimum safety ratios
- Emergency interventions are limited by user-configured maximums
- Protection services require upfront fee payment

## Fee Structure

- Protection service fee: 1% of collateral amount
- Fees are collected into the community emergency response fund
- Emergency interventions utilize pooled community funds

## Governance

The protocol implements community-driven governance through:
- Transparent emergency fund management
- Equitable fee distribution mechanisms
- Decentralized emergency response operations
- Historical event tracking for accountability