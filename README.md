# QuantumSec

A Clarity smart contract for managing post-quantum cryptographic security on the Stacks blockchain. QuantumSec provides a comprehensive framework for tracking quantum-resistant algorithms, managing cryptographic transitions, and monitoring cyber defense metrics.

## Overview

QuantumSec addresses the emerging need for post-quantum cryptography by providing a decentralized registry and management system for quantum-resistant algorithms. The contract enables organizations to track algorithm certifications, manage cryptographic transitions, and log cyber defense metrics in a transparent and immutable manner.

## Features

- **Quantum-Resistant Algorithm Registry**: Register and manage quantum-resistant cryptographic algorithms with security level classifications
- **Cryptographic Transition Tracking**: Monitor and record transitions between cryptographic algorithms with success metrics
- **Cyber Defense Metrics**: Log and track threat detection and mitigation using various algorithms
- **Algorithm Certification System**: Certify algorithms with expiry-based validation
- **Security Token**: Built-in fungible token (quantum-sec-token) for governance and access control
- **Operator Authorization**: Granular permission system for authorized operators
- **Contract Pause Mechanism**: Emergency pause functionality for security purposes
- **Multi-level Security Classification**: Four-tier security level system from low to quantum-resistant

## Technical Specifications

- **Blockchain**: Stacks
- **Language**: Clarity v3
- **Contract Version**: 1.0.0
- **Token**: quantum-sec-token (Fungible Token)

### Security Levels

1. **Low** (u1): Basic security level
2. **Medium** (u2): Standard security level
3. **High** (u3): Advanced security level
4. **Quantum-Resistant** (u4): Post-quantum cryptographic security

### Transition Status Types

- **Pending** (u1): Transition not yet started
- **In Progress** (u2): Transition currently underway
- **Completed** (u3): Transition successfully completed (success rate >= 80%)
- **Failed** (u4): Transition failed (success rate < 80%)

## Installation

### Prerequisites

- [Clarinet](https://github.com/hirosystems/clarinet) v1.0 or higher
- [Node.js](https://nodejs.org/) v14 or higher (for testing)

### Setup

1. Clone the repository:
```bash
git clone <repository-url>
cd QuantumSec
```

2. Navigate to the contract directory:
```bash
cd QuantumSec_contract
```

3. Install dependencies:
```bash
npm install
```

4. Verify the contract:
```bash
clarinet check
```

5. Run tests:
```bash
clarinet test
```

## Usage Examples

### Initializing the Contract

```clarity
;; Initialize with 1,000,000 tokens
(contract-call? .QuantumSec initialize u1000000)
```

### Registering a Quantum-Resistant Algorithm

```clarity
(contract-call? .QuantumSec register-algorithm
  "CRYSTALS-Kyber"
  "Key-Encapsulation"
  u4  ;; quantum-resistant security level
  u95 ;; threat resistance score (0-100)
)
```

### Initiating a Cryptographic Transition

```clarity
;; Transition from algorithm #1 to algorithm #2
(contract-call? .QuantumSec initiate-transition u1 u2)
```

### Completing a Transition

```clarity
;; Complete transition #1 with 90% success rate
(contract-call? .QuantumSec complete-transition u1 u90)
```

### Logging a Cyber Defense Metric

```clarity
(contract-call? .QuantumSec log-defense-metric
  u1                    ;; metric-id
  "Quantum-Attack"      ;; threat-type
  u8                    ;; severity (1-10)
  u1                    ;; algorithm-used
)
```

### Certifying an Algorithm

```clarity
;; Certify algorithm #1 with NIST certification, valid for 52,560 blocks (~1 year)
(contract-call? .QuantumSec certify-algorithm
  u1
  "NIST-PQC"
  u52560
)
```

### Querying Algorithm Information

```clarity
;; Get algorithm details
(contract-call? .QuantumSec get-algorithm u1)

;; Check if certification is valid
(contract-call? .QuantumSec is-certification-valid u1 "NIST-PQC")

;; Get total registered algorithms
(contract-call? .QuantumSec get-total-algorithms)
```

## Contract Functions Documentation

### Public Functions

#### Administrative Functions

**`initialize (initial-supply uint)`**
- Mints initial token supply to contract owner
- Can only be called by contract owner
- Returns: `(ok true)` on success

**`pause-contract ()`**
- Pauses contract operations (prevents algorithm registration, transitions, and metric logging)
- Can only be called by contract owner
- Returns: `(ok true)` on success

**`unpause-contract ()`**
- Resumes contract operations
- Can only be called by contract owner
- Returns: `(ok true)` on success

**`authorize-operator (operator principal)`**
- Grants operator authorization to a principal
- Can only be called by contract owner
- Returns: `(ok true)` on success

**`revoke-operator (operator principal)`**
- Revokes operator authorization from a principal
- Can only be called by contract owner
- Returns: `(ok true)` on success

#### Algorithm Management

**`register-algorithm (name (string-ascii 64)) (algorithm-type (string-ascii 32)) (security-level uint) (threat-resistance-score uint)`**
- Registers a new quantum-resistant algorithm
- Security level must be between 1-4
- Threat resistance score must be 0-100
- Returns: `(ok algorithm-id)` on success
- Errors:
  - `err-unauthorized (u103)`: Contract is paused
  - `err-invalid-algorithm (u104)`: Invalid security level or threat score

**`deactivate-algorithm (algorithm-id uint)`**
- Deactivates an algorithm (prevents it from being used in new transitions)
- Can only be called by contract owner
- Returns: `(ok true)` on success
- Errors:
  - `err-owner-only (u100)`: Not called by owner
  - `err-not-found (u101)`: Algorithm not found

**`certify-algorithm (algorithm-id uint) (certification-type (string-ascii 32)) (expiry-blocks uint)`**
- Certifies an algorithm with an expiry period
- Can only be called by contract owner
- Returns: `(ok true)` on success
- Errors:
  - `err-owner-only (u100)`: Not called by owner
  - `err-not-found (u101)`: Algorithm not found

#### Transition Management

**`initiate-transition (from-algorithm-id uint) (to-algorithm-id uint)`**
- Initiates a cryptographic transition between two algorithms
- Target algorithm must be active
- Returns: `(ok transition-id)` on success
- Errors:
  - `err-unauthorized (u103)`: Contract is paused
  - `err-not-found (u101)`: Algorithm not found
  - `err-invalid-algorithm (u104)`: Target algorithm is inactive

**`complete-transition (transition-id uint) (success-rate uint)`**
- Completes a cryptographic transition with a success rate
- Can only be called by the principal who initiated the transition
- Success rate must be 0-100
- Transition marked as completed if success rate >= 80%, otherwise failed
- Returns: `(ok true)` on success
- Errors:
  - `err-unauthorized (u103)`: Not called by initiator
  - `err-not-found (u101)`: Transition not found
  - `err-invalid-status (u105)`: Transition not in progress or invalid success rate

#### Defense Metrics

**`log-defense-metric (metric-id uint) (threat-type (string-ascii 32)) (severity uint) (algorithm-used uint)`**
- Logs a cyber defense metric for threat detection
- Severity must be 1-10
- Algorithm must exist
- Returns: `(ok true)` on success
- Errors:
  - `err-unauthorized (u103)`: Contract is paused
  - `err-not-found (u101)`: Algorithm not found
  - `err-invalid-status (u105)`: Invalid severity level

**`mitigate-threat (metric-id uint)`**
- Marks a previously logged threat as mitigated
- Can only mark own threats as mitigated
- Returns: `(ok true)` on success
- Errors:
  - `err-not-found (u101)`: Metric not found

#### Token Functions

**`transfer (amount uint) (sender principal) (recipient principal)`**
- Transfers quantum-sec-tokens between principals
- Sender must be tx-sender
- Returns: `(ok true)` on success
- Errors:
  - `err-unauthorized (u103)`: Sender is not tx-sender
  - `err-insufficient-balance (u106)`: Insufficient token balance

### Read-Only Functions

**`get-algorithm (algorithm-id uint)`**
- Returns algorithm details or none
- Response: `(optional { name, algorithm-type, security-level, registered-by, registered-at, is-active, threat-resistance-score })`

**`get-transition (transition-id uint)`**
- Returns transition details or none
- Response: `(optional { from-algorithm, to-algorithm, initiated-by, initiated-at, completed-at, status, success-rate })`

**`get-defense-metric (entity principal) (metric-id uint)`**
- Returns defense metric details or none
- Response: `(optional { threat-type, severity, detected-at, mitigated, algorithm-used })`

**`get-certification (algorithm-id uint) (certification-type (string-ascii 32))`**
- Returns certification details or none
- Response: `(optional { certified, certified-at, expiry })`

**`is-certification-valid (algorithm-id uint) (certification-type (string-ascii 32))`**
- Checks if certification is currently valid (certified and not expired)
- Response: `bool`

**`get-total-algorithms ()`**
- Returns total number of registered algorithms
- Response: `uint`

**`get-total-transitions ()`**
- Returns total number of cryptographic transitions
- Response: `uint`

**`get-total-threats ()`**
- Returns total number of detected threats
- Response: `uint`

**`is-paused ()`**
- Returns whether contract is currently paused
- Response: `bool`

**`is-operator-authorized (operator principal)`**
- Checks if a principal is an authorized operator
- Response: `bool`

**`get-balance (account principal)`**
- Returns token balance for an account
- Response: `(ok uint)`

**`get-total-supply ()`**
- Returns total token supply
- Response: `(ok uint)`

**`get-contract-owner ()`**
- Returns the contract owner principal
- Response: `principal`

## Deployment Guide

### Deploy to Devnet

1. Configure devnet settings in `settings/Devnet.toml`

2. Start Clarinet console:
```bash
clarinet console
```

3. Deploy and initialize:
```clarity
(contract-call? .QuantumSec initialize u1000000)
```

### Deploy to Testnet

1. Configure testnet settings in `settings/Testnet.toml`

2. Deploy using Clarinet:
```bash
clarinet deploy --testnet
```

3. Initialize the contract with desired token supply

### Deploy to Mainnet

1. Review and update `settings/Mainnet.toml`

2. Ensure thorough testing and security audits are complete

3. Deploy using Clarinet:
```bash
clarinet deploy --mainnet
```

4. Initialize contract and configure initial operators

## Security Notes

### Access Control

- **Contract Owner**: Has exclusive rights to pause/unpause contract, authorize operators, certify algorithms, and deactivate algorithms
- **Authorized Operators**: Can be granted specific permissions through the authorization system
- **General Users**: Can register algorithms, initiate transitions, and log defense metrics (when contract is not paused)

### Security Considerations

1. **Immutability**: Algorithm registrations are permanent and cannot be deleted, only deactivated
2. **Transition Authorization**: Only the principal who initiated a transition can complete it
3. **Metric Privacy**: Defense metrics are stored per-principal, ensuring isolation
4. **Certification Expiry**: Algorithm certifications include expiry blocks to ensure regular re-certification
5. **Contract Pause**: Emergency pause mechanism prevents operations during security incidents
6. **Input Validation**: All inputs are validated for range and format constraints

### Best Practices

- Regularly monitor and update algorithm certifications before expiry
- Maintain success rates >= 80% for cryptographic transitions
- Use appropriate security levels based on threat assessment
- Implement multi-signature control for contract owner operations in production
- Conduct security audits before deploying to mainnet
- Monitor threat resistance scores and deactivate compromised algorithms
- Keep the contract paused during maintenance or security incidents

### Error Codes

- `u100`: Owner-only operation attempted by non-owner
- `u101`: Requested resource not found
- `u102`: Resource already exists
- `u103`: Unauthorized operation
- `u104`: Invalid algorithm parameters
- `u105`: Invalid status or state
- `u106`: Insufficient token balance

## Contributing

Contributions are welcome. Please ensure all tests pass and follow Clarity best practices.

## License

This project is provided as-is for educational and development purposes.

## Support

For issues, questions, or contributions, please refer to the project repository.
