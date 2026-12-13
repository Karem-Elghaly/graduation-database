# 🗄️ InstaShield – Database Design & SQL Scripts

## 📌 Overview

This repository contains the SQL Server database design and implementation for **InstaShield**, a digital wallet and electronic payment graduation project.

The database is designed to support the application's core operations, including user management, digital wallets, financial transactions, identity verification, biometric authentication, security monitoring, and fraud detection.

It serves as the database foundation for the InstaShield backend and related application components.

## 🛠️ Technologies

- Microsoft SQL Server
- Transact-SQL (T-SQL)
- Relational Database Design
- Primary Keys and Foreign Keys
- Constraints and Indexes
- Entity Framework Core Integration

## ✨ Database Modules

The database script includes tables and relationships covering the following areas:

### 1. User Management
- User accounts and profile information.
- User sessions and login history.
- Login attempts and audit logs.
- Multi-factor authentication records.

### 2. Digital Wallet & Transactions
- Wallets and financial transactions.
- Deposits (Top-Ups) and withdrawals.
- Transaction logs and limits.
- Transaction reversals.
- Merchant payments.

### 3. Identity Verification (KYC)
- KYC verification records.
- Front and back identity document references.
- Selfie image references.
- Verification status and review information.

### 4. Security & Authentication
- One-Time Passwords (OTPs).
- User sessions and refresh-token records.
- Biometric authentication data.
- Biometric sessions.
- Notifications.

### 5. Fraud Detection
- Fraud detection rules.
- Transaction fraud checks.
- Fraud alerts and severity levels.
- Fraud action records and logs.

### 6. Disputes & System Configuration
- Transaction disputes.
- Administrative dispute actions.
- System settings and configuration records.

## 🗺️ Database Diagrams

### Entity Relationship Diagram (ERD)

The ERD illustrates the database entities, relationships, and key connections.

![InstaShield Entity Relationship Diagram](InstaSheiled_ERD.jpg)

### Class Diagram

The class diagram provides a visual overview of the system's classes and their relationships.

![InstaShield Class Diagram](InstaSheiled_Classes.jpg)

## 📁 Repository Structure

```text
graduation-database/
│
├── InstaSheiled_ERD.jpg
├── InstaSheiled_Classes.jpg
├── SQLDATABASE Insta_Project.sql
└── README.md
```

## 🚀 Getting Started

### Prerequisites

- Microsoft SQL Server.
- SQL Server Management Studio (SSMS).

### Installation

1. Clone the repository:

```bash
git clone https://github.com/Karem-Elghaly/graduation-database.git
```

2. Open SQL Server Management Studio.

3. Connect to your SQL Server instance.

4. Open the following SQL script:

```text
SQLDATABASE Insta_Project.sql
```

5. Execute the script.

The script includes the creation of the `Insta_Project` database and its database objects.

6. Refresh the Databases section in SQL Server Management Studio to verify the database.

## 🔗 Related Project

**InstaShield – ASP.NET Core Backend**

[View Backend Repository](https://github.com/Karem-Elghaly/InstaShield-ASPNET-Core)

## 👨‍💻 Author

**Karem Elghaly**

.NET Backend Developer

- **GitHub:** [Karem-Elghaly](https://github.com/Karem-Elghaly)
- **LinkedIn:** [Karem Elghaly](https://www.linkedin.com/in/karem-elghaly-a7b3a2396/)
- **Portfolio:** [karem-elghaly.github.io](https://karem-elghaly.github.io/)

---

⭐ If you find this project interesting, feel free to explore the repository!
