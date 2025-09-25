# EcoMarket 🌱

**A Decentralized Sustainable Goods Marketplace Platform on Stacks**

EcoMarket is a blockchain-powered platform that enables vendors to showcase eco-friendly products, connect with conscious consumers, and monetize sustainable goods through direct transactions. Built on the Stacks blockchain using Clarity smart contracts, EcoMarket creates a transparent, decentralized ecosystem for the sustainable commerce community.

## Features

### 🌿 For Vendors
- **Vendor Registration**: Create detailed profiles with sustainability statements and eco credentials
- **Product Listings**: Showcase sustainable products with comprehensive descriptions
- **Eco-Rating System**: Build eco-ratings through community engagement and sales
- **Direct Monetization**: Receive payments directly from customers for products
- **Community Building**: Connect with conscious consumers and expand your customer base

### 🛒 For Customers
- **Product Discovery**: Browse and discover sustainable products and eco-friendly vendors
- **Vendor Subscriptions**: Follow favorite vendors to stay updated on new products
- **Product Reviews**: Review and rate products to help build vendor credibility
- **Direct Purchasing**: Buy products with direct STX payments to vendors
- **Community Engagement**: Build relationships within the sustainable commerce community

### 📊 Platform Features
- **Decentralized Governance**: No central authority controls the marketplace
- **Transparent Metrics**: All transactions and interactions recorded on-chain
- **Eco-Rating System**: Algorithm-based vendor sustainability scoring
- **Transaction Tracking**: Complete history of sales and purchase activities

## Smart Contract Overview

### Core Data Structures

**Vendor Profiles**
- Vendor name and sustainability statement
- Eco-rating score and verification status
- Marketplace statistics (products, customers, subscriptions)
- Registration timestamp

**Product Catalog**
- Vendor information and product descriptions
- Community engagement metrics (reviews, visits)
- Revenue totals and listing date
- Featured/highlighted status

**Customer Relationships**
- Customer-to-vendor subscription relationships
- Subscription timestamps for analytics

**Metrics & Analytics**
- Sales history (received and made)
- Balance snapshot tracking
- Marketplace tenure
- Comprehensive vendor performance data

### Key Functions

#### Vendor Functions
- `register-vendor`: Join the EcoMarket platform
- `list-product`: Add new products to your catalog
- `subscribe-to-vendor`: Follow other vendors for updates

#### Customer Functions
- `review-product`: Review and rate products
- `purchase-product`: Send STX payments to buy products

#### Read-Only Functions
- `get-vendor-profile`: Retrieve vendor information
- `get-product`: Fetch product catalog details
- `get-vendor-metrics`: Access performance data
- `is-subscribed`: Check subscription status
- `has-reviewed-product`: Verify review status

## Getting Started

### Prerequisites
- Stacks wallet (Leather, Xverse, or similar)
- STX tokens for transactions and purchases
- Understanding of Clarity smart contracts

### Vendor Registration
1. Call `register-vendor` with your name and sustainability statement
2. Your profile will be created with initial metrics
3. Start listing products to build your eco-rating

### Listing Products
1. Use `list-product` with detailed product descriptions
2. Your product gets a unique ID and is added to the catalog
3. Customers can now review and purchase your products

### Purchasing Products
1. Browse products using `get-product`
2. Review interesting products with `review-product`
3. Purchase products directly using `purchase-product`

## Contract Architecture

The smart contract uses several interconnected data maps:

- **vendor-profiles**: Core vendor information and statistics
- **product-catalog**: Individual product data and metrics
- **customer-relationships**: Subscription relationships
- **product-reviews**: User review tracking
- **product-purchases**: Transaction records
- **vendor-metrics**: Comprehensive analytics and performance data

## Eco-Rating System

Vendor eco-rating is calculated based on:
- Number of listed products (×10 points each)
- Customer count (×5 points each)
- Total sales received (1 point per STX)
- STX wallet balance contribution
- Marketplace tenure bonus

## Security & Error Handling

The contract includes comprehensive error handling:
- `err-owner-only`: Owner-restricted functions
- `err-not-found`: Missing data validation
- `err-unauthorized`: Permission checks
- `err-invalid-input`: Input validation
- `err-already-exists`: Duplicate prevention
