# inventProof

A Clarity smart contract for the Stacks blockchain that enables inventors to establish irrefutable prior art by logging cryptographically secured hashes of invention disclosure documents on-chain with immutable timestamps.

## Overview

inventProof provides a decentralized, transparent, and tamper-proof system for recording invention disclosures. By storing SHA-256 hashes of invention documents on the Stacks blockchain, inventors can prove the existence of their invention at a specific point in time, creating verifiable prior art that can be referenced in future patent filings or intellectual property disputes.

## Features

- **Immutable Proof Registration**: Register SHA-256 hashes of invention disclosure documents on the blockchain with automatic timestamping
- **Prior Art Establishment**: Create verifiable, timestamped records that serve as prior art for patent applications
- **Ownership Verification**: Each proof is permanently associated with the inventor's principal address
- **Metadata Support**: Optional IPFS or other URI references for additional documentation
- **Multi-Invention Tracking**: Inventors can register multiple inventions with indexed retrieval
- **Duplicate Prevention**: Prevents re-registration of identical document hashes
- **Query Functions**: Comprehensive read-only functions for verification and proof lookup
- **Updatable Metadata**: Original inventors can update metadata URIs while preserving immutable proof data

## Technical Specifications

### Blockchain
- **Network**: Stacks Blockchain
- **Language**: Clarity 3
- **Contract Version**: 1.0.0

### Data Structures

**Invention Proofs Map**
```clarity
{
  inventor: principal,           // Address of the inventor
  timestamp: uint,               // Bitcoin block height at registration
  block-height: uint,            // Stacks block height at registration
  title: (string-ascii 256),     // Invention title/description
  metadata-uri: (optional ...)   // Optional URI for additional metadata
}
```

**Storage Limits**
- Document hash: 32 bytes (SHA-256)
- Title: Maximum 256 ASCII characters
- Metadata URI: Maximum 256 ASCII characters (optional)

### Error Codes

| Code | Constant | Description |
|------|----------|-------------|
| u100 | ERR_ALREADY_REGISTERED | Document hash already exists on-chain |
| u101 | ERR_NOT_FOUND | Proof not found for given hash |
| u102 | ERR_UNAUTHORIZED | Caller is not the original inventor |
| u103 | ERR_INVALID_HASH | Hash is invalid (all zeros) |

## Installation

### Prerequisites

- [Clarinet](https://github.com/hirosystems/clarinet) v1.0.0 or higher
- [Node.js](https://nodejs.org/) v16 or higher (for testing)
- [Stacks CLI](https://docs.stacks.co/docs/stacks-cli) (for deployment)

### Setup

1. Clone the repository:
```bash
git clone <repository-url>
cd inventProof
```

2. Navigate to the contract directory:
```bash
cd inventProof_contract
```

3. Install dependencies:
```bash
npm install
```

4. Verify contract syntax:
```bash
clarinet check
```

5. Run tests:
```bash
clarinet test
```

## Usage Examples

### Registering an Invention Proof

```clarity
;; Generate SHA-256 hash of your invention disclosure document
;; Example hash: 0x1234567890abcdef1234567890abcdef1234567890abcdef1234567890abcdef

(contract-call? .inventProof register-invention
  0x1234567890abcdef1234567890abcdef1234567890abcdef1234567890abcdef
  "Revolutionary Widget Design"
  (some "ipfs://QmXyz123...")
)

;; Returns: (ok 0x1234567890abcdef1234567890abcdef1234567890abcdef1234567890abcdef)
```

### Verifying a Proof

```clarity
;; Check if a document hash is registered
(contract-call? .inventProof is-registered
  0x1234567890abcdef1234567890abcdef1234567890abcdef1234567890abcdef
)

;; Returns: true
```

### Retrieving Proof Details

```clarity
;; Get complete proof information
(contract-call? .inventProof get-proof
  0x1234567890abcdef1234567890abcdef1234567890abcdef1234567890abcdef
)

;; Returns:
;; (some {
;;   inventor: ST1PQHQKV0RJXZFY1DGX8MNSNYVE3VGZJSRTPGZGM,
;;   timestamp: u750000,
;;   block-height: u12345,
;;   title: "Revolutionary Widget Design",
;;   metadata-uri: (some "ipfs://QmXyz123...")
;; })
```

### Verifying Invention Ownership

```clarity
;; Verify that a principal is the inventor of a proof
(contract-call? .inventProof verify-inventor
  0x1234567890abcdef1234567890abcdef1234567890abcdef1234567890abcdef
  'ST1PQHQKV0RJXZFY1DGX8MNSNYVE3VGZJSRTPGZGM
)

;; Returns: true
```

### Updating Metadata URI

```clarity
;; Only the original inventor can update metadata
(contract-call? .inventProof update-metadata-uri
  0x1234567890abcdef1234567890abcdef1234567890abcdef1234567890abcdef
  "ipfs://QmNewHash456..."
)

;; Returns: (ok true)
```

### Querying Inventor's Proofs

```clarity
;; Get number of proofs registered by an inventor
(contract-call? .inventProof get-inventor-proof-count
  'ST1PQHQKV0RJXZFY1DGX8MNSNYVE3VGZJSRTPGZGM
)

;; Returns: u5

;; Get a specific proof by inventor and index
(contract-call? .inventProof get-inventor-proof
  'ST1PQHQKV0RJXZFY1DGX8MNSNYVE3VGZJSRTPGZGM
  u0
)

;; Returns: (some 0x1234567890abcdef...)
```

## Contract Functions Documentation

### Public Functions

#### register-invention
Registers a new invention proof on the blockchain.

**Parameters:**
- `document-hash` (buff 32): SHA-256 hash of the invention disclosure document
- `title` (string-ascii 256): Short title or description of the invention
- `metadata-uri` (optional string-ascii 256): Optional URI pointing to additional metadata (IPFS, Arweave, etc.)

**Returns:** `(response (buff 32) uint)` - The document hash on success

**Errors:**
- `ERR_ALREADY_REGISTERED`: Hash already exists in the system
- `ERR_INVALID_HASH`: Hash is invalid (all zeros)

**Effects:**
- Creates immutable proof record with timestamp and block height
- Increments inventor's proof count
- Updates global proof counter

#### update-metadata-uri
Updates the metadata URI for an existing proof. Only callable by the original inventor.

**Parameters:**
- `document-hash` (buff 32): The hash of the registered invention
- `new-metadata-uri` (string-ascii 256): New metadata URI

**Returns:** `(response bool uint)` - True on success

**Errors:**
- `ERR_NOT_FOUND`: Proof doesn't exist
- `ERR_UNAUTHORIZED`: Caller is not the original inventor

### Read-Only Functions

#### get-proof
Retrieves complete proof details for a document hash.

**Parameters:**
- `document-hash` (buff 32): The hash to lookup

**Returns:** Optional tuple containing all proof data

#### is-registered
Checks if a document hash has been registered.

**Parameters:**
- `document-hash` (buff 32): The hash to verify

**Returns:** `bool` - True if registered, false otherwise

#### get-inventor-proof
Retrieves a specific proof hash by inventor and proof index.

**Parameters:**
- `inventor` (principal): The inventor's principal address
- `proof-id` (uint): The index of the proof for this inventor (0-based)

**Returns:** Optional document hash

#### get-inventor-proof-count
Returns the total number of proofs registered by an inventor.

**Parameters:**
- `inventor` (principal): The inventor's principal address

**Returns:** `uint` - Number of proofs registered

#### get-total-proofs
Returns the total number of proofs registered in the system.

**Returns:** `uint` - Total proof count

#### verify-inventor
Verifies if a principal is the inventor of a specific proof.

**Parameters:**
- `document-hash` (buff 32): The hash to check
- `claimed-inventor` (principal): The principal claiming to be the inventor

**Returns:** `bool` - True if the claimed inventor matches the registered inventor

#### get-proof-timestamp
Retrieves timestamp information for a proof.

**Parameters:**
- `document-hash` (buff 32): The hash to lookup

**Returns:** Optional tuple with `timestamp` and `block-height`

## Deployment Guide

### Local Deployment (Devnet)

1. Start a local devnet:
```bash
clarinet integrate
```

2. Deploy the contract in the console:
```clarity
::deploy_contract inventProof contracts/inventProof.clar
```

### Testnet Deployment

1. Configure your Stacks wallet credentials:
```bash
stacks make_keychain -t > keychain.json
```

2. Get testnet STX from the [faucet](https://explorer.stacks.co/sandbox/faucet?chain=testnet)

3. Deploy using Clarinet:
```bash
clarinet deployments apply --network testnet
```

### Mainnet Deployment

1. Ensure you have sufficient STX for deployment fees

2. Update `settings/Mainnet.toml` with your configuration

3. Deploy to mainnet:
```bash
clarinet deployments apply --network mainnet
```

4. Verify deployment on [Stacks Explorer](https://explorer.stacks.co/)

## Security Notes

### Best Practices

1. **Hash Generation**: Always generate SHA-256 hashes client-side before submitting to the contract. Never submit raw document data to the blockchain.

2. **Document Preservation**: The blockchain only stores hashes. Store your original invention disclosure documents securely off-chain (recommended: encrypted IPFS or private storage).

3. **Metadata URIs**: If using IPFS or similar decentralized storage for metadata, ensure content is pinned to prevent loss.

4. **Private Key Security**: The inventor's principal address serves as proof of ownership. Secure your private keys appropriately.

5. **Hash Uniqueness**: Each document hash can only be registered once. Ensure you're hashing the final version of your disclosure.

### Known Limitations

1. **No Deletion**: Registered proofs are permanent and cannot be deleted or transferred

2. **Metadata Updates Only**: Only the metadata URI can be updated; inventor, timestamp, title, and hash are immutable

3. **No Access Control**: All registered proofs are publicly readable on the blockchain

4. **Off-Chain Dependencies**: The actual invention documents must be stored and maintained separately

### Audit Status

This contract has not undergone a formal security audit. Use at your own risk in production environments. Community audits and contributions are welcome.

## Use Cases

- **Patent Applications**: Establish prior art dates before filing patent applications
- **Trade Secret Documentation**: Create timestamped records of trade secrets for legal protection
- **Research Publications**: Prove discovery dates for academic research
- **Open Source Prior Art**: Document innovations to prevent patent trolling
- **Corporate IP Management**: Track internal invention disclosures with verifiable timestamps
- **Collaborative Inventions**: Create shared, timestamped records for joint inventions

## License

This project is released under the MIT License.

## Contributing

Contributions are welcome! Please submit pull requests or open issues for bugs, feature requests, or documentation improvements.

## Support

For questions, issues, or discussions:
- Open an issue on GitHub
- Review the Clarity documentation at [docs.stacks.co](https://docs.stacks.co/)
- Join the Stacks community on Discord

## Acknowledgments

Built on the Stacks blockchain using Clarity smart contract language.
