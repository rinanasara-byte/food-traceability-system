
A blockchain-based solution for tracking food products from farm to table, providing transparency, authenticity verification, and fraud prevention across the entire supply chain.

## Overview

The Food Traceability System enables participants across the food supply chain to record, verify, and access critical information about food products. From farmers and processors to distributors and retailers, every stakeholder can contribute to an immutable record of a product's journey.

## Core Features

### Product Registration
Register food products with comprehensive details including origin, production date, certifications, and initial quality metrics.

### Supply Chain Tracking
Record each transfer of custody as products move through the supply chain, creating a transparent and verifiable history.

### Quality Verification
Document quality checks, temperature logs, and certification validations at each stage of the journey.

### Batch Management
Group products into batches for efficient tracking while maintaining individual product records.

### Recall Management
Quickly identify and trace affected products in case of contamination or quality issues.

### Authenticity Verification
Allow end consumers and retailers to verify product authenticity and view complete supply chain history.

## Smart Contract Architecture

### Data Structures

**Products**: Stores complete product information including origin farm, production timestamp, product type, batch identifier, and current location.

**Supply Chain Events**: Records each movement or transfer in the supply chain with timestamps, handler information, and location data.

**Quality Records**: Maintains quality check results, certifications, temperature logs, and compliance verifications.

**Participants**: Registers authorized supply chain participants with their roles and verification status.

**Batches**: Groups related products for collective tracking and management.

## Use Cases

### Farm Registration
Farmers register products at harvest with origin details, growing conditions, and organic certifications.

### Processing Documentation
Food processors record transformation steps, safety inspections, and packaging details.

### Distribution Tracking
Distributors log temperature-controlled transport conditions and delivery confirmations.

### Retail Verification
Retailers validate product authenticity before shelving and provide transparency to customers.

### Consumer Access
End consumers scan product codes to view complete farm-to-table journey and verify claims.

## Security Model

- Role-based access control for different supply chain participants
- Immutable record keeping prevents tampering with historical data
- Cryptographic verification ensures data integrity
- Authorization checks prevent unauthorized modifications

## Getting Started

### Prerequisites
- Clarinet CLI installed
- Node.js and npm

### Installation

```bash
npm install
```

### Check Contracts

```bash
clarinet check
```

### Run Tests

```bash
clarinet test
```

## Contract Functions

### Administrative
- `register-participant`: Onboard new supply chain members
- `update-participant-status`: Manage participant authorization
- `create-batch`: Initialize product batches

### Product Management
- `register-product`: Add new products to the system
- `record-supply-chain-event`: Log custody transfers and movements
- `add-quality-record`: Document quality checks and certifications
- `update-product-location`: Track current product location

### Verification
- `verify-product-authenticity`: Confirm product legitimacy
- `get-product-history`: Retrieve complete supply chain journey
- `check-quality-status`: Access quality verification records

### Queries
- `get-product-details`: Fetch comprehensive product information
- `get-participant-info`: View supply chain participant details
- `get-batch-products`: List all products in a batch
- `trace-product-origin`: Track back to original source

## Benefits

**Transparency**: Complete visibility into product journey from source to destination

**Trust**: Verifiable records build confidence among all stakeholders

**Efficiency**: Rapid identification of issues enables quick response to recalls

**Compliance**: Automated documentation supports regulatory requirements

**Sustainability**: Track and verify environmentally friendly practices

**Fraud Prevention**: Immutable records prevent counterfeiting and false claims

## License

MIT
