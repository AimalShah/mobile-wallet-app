# Digital Wallet & Payment System
## Project Research and Technical Planning Document

**Project Type:**  Semester Project  
**Domain:** FinTech / Digital Payments  
**Backend:** Go (Golang)  
**Frontend:** Flutter (Dart)  
**Database:** PostgreSQL  
**Project Inspiration:** NayaPay, SadaPay  
**Reference:** [Go Microservices Payments System – CodeWise](https://youtu.be/AVy0hy4qSnQ)

---

# 1. Introduction

Digital payment applications have become an important part of everyday financial activities. Applications like NayaPay and SadaPay allow users to manage their money, transfer funds, make payments, and monitor their financial activities through their smartphones.

The purpose of this project is to develop a similar digital wallet and payment management system.

The application will allow users to create accounts, manage digital wallets, transfer money to other users, add and withdraw funds, view transaction history, and perform other common digital banking activities.

The project will be developed using Go for the backend and Flutter for the mobile application, following the technology requirements of the university.

For the initial version, the system will operate in a controlled testing environment. It will use simulated banking services instead of connecting to actual banks or processing real financial transactions.

However, the application itself will be fully functional. All user accounts, wallet balances, transfers, and transaction records will be stored and managed through the backend and database.

The goal is to develop a working financial software system rather than simply creating a user interface that looks like a banking application.

# 2. Project Objectives

The main objectives are:

- Develop a functional digital wallet application.
- Implement secure user registration and authentication.
- Allow users to create and manage digital wallets.
- Implement money transfers between registered users.
- Develop a reliable transaction processing system.
- Implement double-entry accounting for financial records.
- Simulate bank deposits and withdrawals.
- Provide transaction history and downloadable receipts.
- Develop a simulated virtual debit card system.
- Implement QR-based payments.
- Provide an administrative dashboard for monitoring users and transactions.
- Ensure that financial transactions are consistent and reliable.
- Learn how real payment systems manage financial records and communicate with external financial services.

# 3. Project Scope

The application will initially operate using simulated money denominated in Pakistani Rupees (PKR).

Users will be able to interact with the application as they would with an ordinary digital wallet.

The system will support multiple independent users, each having their own wallet and transaction history.

## 3.1 User Features

### Account Registration and Authentication

Users should be able to:

- Register using their name, email, and phone number.
- Log in using their credentials.
- Verify their phone number through OTP verification.
- Manage their profile.
- Change their password.
- Log out securely.
- Recover their account through a password recovery process.

### Digital Wallet

Every registered user will receive a digital wallet.

The wallet should provide:

- Unique wallet identification.
- PKR currency support.
- Available balance.
- Wallet status.
- Account information.
- Transaction history.
- Daily and monthly transaction limits.

### Money Transfers

Users should be able to send money to other registered users.

The transfer process should include:

1. Enter the recipient's phone number or wallet ID.
2. Retrieve and display recipient information.
3. Enter the transfer amount.
4. Confirm the transaction.
5. Authenticate the transaction using a transaction PIN.
6. Process the transfer through the backend.
7. Update both wallet balances.
8. Generate a transaction reference.
9. Display a successful or failed transaction receipt.

Transfers must be processed safely to prevent duplicate payments and incorrect balances.

### Add Money

Users should be able to simulate adding money to their wallets.

Possible methods:

- bank transfer.
- Simulated bank account.
- Test deposit through the application.

The simulated banking provider should be responsible for approving or rejecting deposit requests.

### Withdraw Money

Users should be able to simulate withdrawing money from their wallets.

The system should validate the available balance and process the withdrawal through the mock banking provider.

### Transaction History

Users should be able to:

- View all transactions.
- View transaction details.
- Filter transactions by date.
- Search using transaction references.
- Identify incoming and outgoing payments.
- View successful, pending, and failed transactions.
- Generate downloadable receipts.

### Virtual Debit Cards

The system will provide simulated virtual debit cards.

Possible functionality:

- Generate a virtual card.
- Display masked card information.
- Freeze and unfreeze cards.
- Set spending limits.
- Simulate online card payments.
- View card transaction history.

This feature will not issue actual Visa or Mastercard cards.

### QR Payments

Users should be able to:

- Generate a personal payment QR code.
- Scan another user's payment QR code.
- Retrieve recipient information.
- Enter a payment amount.
- Confirm the payment.
- Complete the simulated transaction.

QR codes should contain a secure wallet reference or payment request identifier rather than sensitive account information.

### Notifications

Users should receive notifications for:

- Successful transfers.
- Incoming payments.
- Failed transactions.
- Deposits.
- Withdrawals.
- Virtual card activity.
- Important account events.

# 4. Technology Stack

The project will use the following technologies.

| Component              | Technology        | Purpose                                |
| ---------------------- | ----------------- | -------------------------------------- |
| Mobile Application     | Flutter           | User interface                         |
| Programming Language   | Dart              | Mobile development                     |
| Backend                | Go                | Business logic and APIs                |
| API Framework          | Chi               | HTTP routing                           |
| Database               | PostgreSQL        | Persistent storage                     |
| Database Driver        | pgx               | PostgreSQL communication               |
| Query Generation       | sqlc              | Type-safe database queries             |
| Authentication         | JWT               | Access authentication                  |
| Password Security      | Argon2id          | Password hashing                       |
| Internal Communication | gRPC              | Communication between backend services |
| Message Broker         | NATS JetStream    | Asynchronous events                    |
| Caching                | Redis             | Caching and temporary data             |
| Database Migrations    | golang-migrate    | Schema management                      |
| API Documentation      | Swagger / OpenAPI | API documentation                      |
| Containerization       | Docker            | Development environment                |
| Backend Testing        | Go testing        | Unit and integration testing           |
| Mobile Testing         | Flutter testing   | Widget and integration testing         |

## 4.1 Why Go?

Go is suitable for backend systems that require predictable performance, concurrency, and reliable network communication.

It provides:

- Goroutines for concurrent operations.
- Strong static typing.
- Excellent standard library support.
- Efficient HTTP servers.
- Built-in testing tools.
- Good support for gRPC and distributed systems.

Go will handle authentication, wallet management, financial transactions, payment processing, and communication with simulated banking services.

## 4.2 Why Flutter?

Flutter will be used to develop the mobile application.

It provides:

- Cross-platform application development.
- Reusable widgets.
- Consistent UI rendering.
- Good state management options.
- HTTP API integration.
- Support for QR scanning and camera functionality.

Recommended Flutter packages:

- flutter_riverpod
- go_router
- dio
- freezed
- json_serializable
- mobile_scanner
- flutter_secure_storage
- local_auth

# 5. Backend Architecture

The backend will be responsible for all financial operations.

Flutter must never directly modify wallet balances or create financial ledger entries.

All important operations must pass through the Go backend.

The system will follow a modular architecture with independently organized business components.

## 5.1 API Gateway

The API Gateway will act as the entry point for the mobile application.

Responsibilities:

- Receive HTTP requests.
- Validate incoming requests.
- Authenticate users.
- Apply rate limiting.
- Route requests to the appropriate backend modules.
- Return standardized responses.

## 5.2 Authentication Module

Responsibilities:

- User registration.
- Login and logout.
- Passwiord hashing.
- JWT generation.
- Refresh token rotation.
- Session management.
- Role-based authorization.

## 5.3 Wallet Module

Responsibilities:

- Create wallets.
- Retrieve wallet information.
- Manage wallet status.
- Calculate available balances.
- Manage transaction limits.
- Maintain wallet account references.

## 5.4 Ledger Module

The ledger is the most important component of the financial system.

It will maintain the permanent financial record of every transaction.

The system will use double-entry accounting.

Every financial transaction must have equal total debit and credit amounts.

Ledger records must be immutable. Historical entries should never be edited or deleted to correct a financial mistake.

Corrections should be made through reversal or compensating transactions.

## 5.5 Transfer Module

Responsibilities:

- Validate transfer requests.
- Identify recipients.
- Check available balances.
- Prevent duplicate requests.
- Process wallet transfers.
- Create ledger entries.
- Handle failed transactions.
- Generate transaction references.

## 5.6 Banking Simulation Module

This module will simulate external banking infrastructure.

It will provide simulated deposit, withdrawal, and bank transfer operations.

The simulator should support:

- Successful payments.
- Rejected payments.
- Insufficient funds.
- Delayed responses.
- Provider downtime.
- Duplicate webhook delivery.
- Payment timeouts.

## 5.7 Notification Module

Responsibilities:

- Generate transaction notifications.
- Send in-app notifications.
- Publish transaction events.
- Support push notifications.
- Notify users about important account activities.

# 6. Double-Entry Accounting

A reliable payment system cannot simply update a user's balance whenever money is sent or received.

Instead, the system must maintain an accounting record.

Consider the following example.

Ali sends PKR 1,000 to Ahmed.

Before the transfer:

- Ali has PKR 10,000.
- Ahmed has PKR 2,000.

After the transfer:

- Ali has PKR 9,000.
- Ahmed has PKR 3,000.

The ledger will record:

| Account                  | Debit | Credit |
| ------------------------ | ----: | -----: |
| Ali's wallet liability   | 1,000 |      0 |
| Ahmed's wallet liability |     0 |  1,000 |
| Total                    | 1,000 |  1,000 |
|                          |       |        |
|                          |       |        |

The transaction must be processed inside a database transaction.

If any operation fails, all changes must be rolled back.

The system should also implement:

- Database locking where appropriate.
- Idempotency keys.
- Atomic transactions.
- Balance reconciliation.
- Transaction references.
- Immutable financial records.

All PKR amounts should be stored using integer minor units (paisa), never floating-point values.

# 7. Database Design

The initial database will contain the following tables.

| Table               | Description                   |
| ------------------- | ----------------------------- |
| users               | User accounts                 |
| profiles            | Personal information          |
| wallets             | Digital wallets               |
| accounts            | Ledger accounts               |
| ledger_transactions | Financial transaction records |
| ledger_entries      | Debit and credit entries      |
| transfers           | P2P transfer records          |
| deposits            | Deposit requests              |
| withdrawals         | Withdrawal requests           |
| payment_methods     | Simulated bank accounts       |
| cards               | Virtual debit cards           |
| card_transactions   | Simulated card payments       |
| qr_codes            | Payment QR records            |
| notifications       | User notifications            |
| refresh_tokens      | Authentication sessions       |
| idempotency_keys    | Duplicate request prevention  |
| audit_logs          | Administrative activity       |
| simulation_events   | Mock banking provider events  |

The database must maintain proper foreign keys, indexes, unique constraints, and transaction isolation.

# 8. Payment Simulation

Since this project will not connect to real financial networks, external providers will be simulated.

However, their behavior should resemble actual financial service providers.

## 8.1 Mock Bank

The Mock Bank will simulate external bank accounts and payment operations.

It should support:

- Bank account creation.
- Account balance simulation.
- Deposit requests.
- Withdrawal requests.
- Payment approval.
- Payment rejection.
- Payment status queries.

## 8.2 Mock Raast

A separate integration adapter will simulate Raast-style payment operations.

It can support:

- Simulated IBAN lookup.
- Recipient verification.
- Payment initiation.
- Payment confirmation.
- Failed payment responses.

This will not connect to Pakistan's actual Raast infrastructure.

## 8.3 Mock Card Processor

The card processor will simulate:

- Card authorization.
- Payment approval.
- Payment rejection.
- Spending limits.
- Card freezing.
- Transaction records.

All generated cards and card transactions will be test data.

# 9. Security Requirements

Even a university testing project should follow good security practices.

Important requirements:

- Passwords must be hashed using a secure password hashing algorithm.
- JWT secrets must be stored in environment variables.
- Refresh tokens should be securely managed and rotated.
- Users must only access their own wallet information.
- Admin endpoints must require administrator authorization.
- Financial endpoints must validate every request.
- Transfers must have idempotency protection.
- Sensitive information must not appear in application logs.
- API requests should have rate limits.
- Database credentials must not be committed to Git.
- Financial operations must use database transactions.

The application should clearly display that it is a simulated financial environment.

# 10. Testing Strategy

Testing is essential because a payment system can appear to work while still having serious financial consistency problems.

The project will include several types of tests.

## Unit Testing

Test individual backend components:

- Authentication.
- Wallet balance calculations.
- Transfer validation.
- Ledger calculations.
- Transaction status changes.
- Payment provider simulation.

## Integration Testing

Test the interaction between:

- Go backend and PostgreSQL.
- Wallet and ledger modules.
- Transfer and banking simulation modules.
- Authentication and authorization.
- Event publishing and notification processing.

## Concurrency Testing

Test multiple financial requests happening simultaneously.

For example:

A user has PKR 5,000 and sends two simultaneous requests to transfer PKR 4,000.

The system must prevent both requests from succeeding.

The wallet must never become negative.

## Failure Testing

Test scenarios such as:

- Database unavailable.
- Banking provider timeout.
- Rejected deposit.
- Failed withdrawal.
- Duplicate payment request.
- Duplicate webhook event.
- Backend restart during normal operations.

## Flutter Testing

Test:

- Registration and login screens.
- Wallet dashboard.
- Transfer flow.
- Transaction history.
- Error handling.
- Loading states.
- API integration.

# 11. Administrative Dashboard

An administrative interface should be included to make the system easier to monitor and demonstrate.

The dashboard should provide:

- Total registered users.
- Active and suspended wallets.
- Total simulated deposits.
- Total simulated withdrawals.
- Total transfers.
- Successful and failed transactions.
- Recent financial activity.
- User account management.
- Transaction inspection.
- Audit logs.
- Simulation provider controls.

Administrators should not be able to silently modify financial records or balances.

Any administrative adjustment must create an auditable financial transaction.

# 12. Suggested Project Structure

```text
digital-wallet/
│
├── backend/
│   ├── cmd/
│   │   ├── gateway/
│   │   ├── auth/
│   │   ├── wallet/
│   │   ├── transfer/
│   │   └── notification/
│   │
│   ├── internal/
│   │   ├── auth/
│   │   ├── wallet/
│   │   ├── ledger/
│   │   ├── transfer/
│   │   ├── banking/
│   │   └── notification/
│   │
│   ├── migrations/
│   ├── proto/
│   ├── pkg/
│   ├── tests/
│   ├── go.mod
│   └── Dockerfile
│
├── mobile/
│   ├── lib/
│   │   ├── core/
│   │   ├── features/
│   │   │   ├── auth/
│   │   │   ├── home/
│   │   │   ├── wallet/
│   │   │   ├── transfers/
│   │   │   ├── transactions/
│   │   │   ├── cards/
│   │   │   └── profile/
│   │   ├── shared/
│   │   └── main.dart
│   └── pubspec.yaml
│
├── infrastructure/
│   ├── docker-compose.yml
│   ├── postgres/
│   ├── nats/
│   └── redis/
│
├── docs/
│   ├── architecture.md
│   ├── database-design.md
│   ├── api-specification.md
│   ├── security.md
│   └── testing.md
│
└── README.md
```

This is a proposed structure. The actual number of independently running services can be reduced during initial development.

# 13. Development Roadmap

The project should be developed in manageable stages.

### Phase 1: Research and Planning

- Study digital wallet architecture.
- Understand double-entry accounting.
- Research payment processing.
- Learn Go backend development.
- Understand Flutter architecture.
- Design the database.
- Prepare API specifications.

### Phase 2: Backend Foundation

- Initialize the Go project.
- Configure PostgreSQL.
- Set up database migrations.
- Implement authentication.
- Implement user management.
- Implement JWT authentication.

### Phase 3: Financial Engine

- Implement wallet creation.
- Implement ledger accounts.
- Implement double-entry accounting.
- Implement balance calculation.
- Implement internal money transfers.
- Add idempotency and concurrency protection.

### Phase 4: Banking Simulation

- Implement mock bank accounts.
- Implement deposits.
- Implement withdrawals.
- Implement simulated payment failures.
- Implement simulated external payment events.

### Phase 5: Flutter Application

- Set up Flutter architecture.
- Implement authentication screens.
- Implement wallet dashboard.
- Implement transfer screens.
- Implement transaction history.
- Connect the application to Go APIs.

### Phase 6: Advanced Features

- QR payments.
- Virtual debit cards.
- Notifications.
- Transaction receipts.
- Administrative dashboard.
- Fraud detection.

### Phase 7: Testing and Documentation

- Write backend tests.
- Write Flutter tests.
- Test financial consistency.
- Perform concurrency testing.
- Test application recovery after backend restarts.
- Document APIs and architecture.
- Prepare the final university demonstration.

# 14. Final Demonstration Scenario

The final demonstration should show a complete transaction journey.

1. Register Ali and Ahmed as separate users.
2. Log in as Ali.
3. Simulate a bank deposit of PKR 10,000.
4. Verify Ali's wallet balance.
5. Log in as Ahmed.
6. Verify Ahmed's initial wallet balance.
7. Transfer PKR 3,000 from Ali to Ahmed.
8. Verify both wallet balances.
9. Display the transaction receipt.
10. Attempt an invalid transfer and demonstrate its rejection.
11. Open the administrative dashboard.
12. Inspect the transaction and ledger records.
13. Restart the backend.
14. Verify that all account balances and transaction records remain intact.

This will demonstrate that the project has a functional backend, persistent database, and properly implemented financial operations.

# 15. Research Topics and Learning Resources

Before implementation, research the following subjects.

## Go Backend Development

- Go project structure.
- HTTP servers and REST APIs.
- Middleware.
- Context and cancellation.
- Goroutines and channels.
- Database transactions.
- gRPC.
- Error handling.
- Unit and integration testing.

Official resources:

- https://go.dev/doc/
- https://go.dev/doc/tutorial/
- https://grpc.io/docs/languages/go/

## Flutter Development

- Dart fundamentals.
- Widget tree.
- StatelessWidget and StatefulWidget.
- State management with Riverpod.
- REST API integration.
- Navigation with GoRouter.
- Secure token storage.
- Widget and integration testing.

Official resources:

- https://docs.flutter.dev/
- https://dart.dev/guides

## Financial Systems

- Double-entry accounting.
- General ledger.
- Debit and credit.
- Wallet accounting.
- Payment processing lifecycle.
- Idempotency.
- Transaction reconciliation.
- Payment settlement.
- Fraud detection.

## Database Engineering

- PostgreSQL transactions.
- ACID properties.
- Isolation levels.
- Row-level locking.
- Database indexes.
- Foreign keys.
- Constraints.
- Database migrations.

Resources:

- https://www.postgresql.org/docs/
- https://sqlc.dev/

## Distributed Systems

- Microservices architecture.
- gRPC communication.
- Message queues.
- Event-driven architecture.
- Transactional outbox.
- Sagas.
- Retry mechanisms.
- Dead-letter queues.

Resources:

- https://docs.nats.io/
- https://microservices.io/

## Reference Project

The following course will be used as a backend architecture reference:

[Go Microservices Payments System – CodeWise](https://youtu.be/AVy0hy4qSnQ)

The course should be studied to understand how a payment system is structured, how its financial operations work, and how Go services communicate.

The university project will adapt these concepts to a smaller, manageable system with a Flutter frontend and simulated external payment providers.

# 16. Expected Outcome

At the end of development, the project should provide a working digital wallet platform with:

- A functional Flutter mobile application.
- A Go backend.
- PostgreSQL database integration.
- Secure user authentication.
- Independent user wallets.
- Double-entry financial accounting.
- Working P2P money transfers.
- Simulated bank deposits and withdrawals.
- Virtual debit card simulation.
- QR payment functionality.
- Transaction history and receipts.
- Administrative monitoring.
- Automated tests.

The system will use simulated money and will not process actual financial transactions.

The objective is to demonstrate the engineering principles behind digital wallet and payment infrastructure through a working, testable software application.

---

**Project Development Philosophy**

Build the financial engine first, verify its correctness, and then connect the mobile application.

A payment system is not successful simply because money appears to move between two screens. It is successful when every transaction is recorded correctly, balances remain consistent, failures are handled safely, and the system can recover without losing financial records.



