# Kafka Database Integration

This repository contains Kafka applications with database connectivity and CDC (Change Data Capture) patterns, including real-time data processing and streaming analytics.

## 🏗️ Repository Structure

```
kafka-database-integration/
├── services/
│   └── user-cdc-processor/         # User data processing with Change Data Capture
├── streams/
│   └── bank-balance-streams/       # Real-time bank balance calculation using Kafka Streams
├── database/                       # Database schemas and migration scripts
├── docs/                           # Documentation
├── scripts/                        # Build and deployment scripts
└── config/                         # Configuration files
```

## 📁 Services Overview

### user-cdc-processor
**Purpose**: Kafka integration with database persistence using CDC patterns

**Technology Stack**:
- Spring Boot
- Spring Kafka
- Database integration (JPA/Hibernate)
- MySQL Database

**Features**:
- Consumes messages from topic: `dbserver1.mydb.users`
- Automatically saves user data to database
- CDC (Change Data Capture) pattern implementation
- JSON message parsing and object mapping
- Database repository integration

**API Endpoints**:
- User management endpoints for CRUD operations
- Kafka consumer for database change events

**Default Port**: 8083

**Key Components**:
- `UserController` - REST API for user operations
- `KafkaConsumer` - Listens to database change events
- `UserService` - Business logic for user operations
- `UserRepository` - Database persistence layer
- `User` model - User data structure

### bank-balance-streams
**Purpose**: Real-time bank balance calculation using Kafka Streams

**Technology Stack**:
- Apache Kafka Streams 2.7.1
- Spring Boot 3.0.0
- Lombok for boilerplate reduction
- JSON serialization/deserialization

**Features**:
- Real-time balance calculation from transaction streams
- Kafka Streams topology for data processing
- Transaction aggregation and balance updates
- Stream processing with state stores
- Custom JSON Serdes for data serialization

**Default Port**: 8084

**Key Components**:
- `BankBalanceApp` - Main streams application
- `BankTransactionProducer` - Transaction data generator
- `BankBalanceTopology` - Stream processing topology
- `BankTransaction` & `BankBalance` - Data models
- `JsonSerde` - Custom JSON serializer/deserializer

## 🚀 Quick Start

### Prerequisites
- Java 17 or higher
- Maven 3.6 or higher
- Apache Kafka running on localhost:9092
- MySQL Database (for user-cdc-processor)

### Running Services

#### User CDC Processor
```bash
cd services/user-cdc-processor
mvn clean install
mvn spring-boot:run
```

#### Bank Balance Streams
```bash
cd streams/bank-balance-streams
mvn clean install
mvn exec:java -Dexec.mainClass="com.github.programmingwithmati.BankBalanceApp"
```

## 🐳 Docker Support

You can run the services using Docker Compose:

```bash
docker-compose up -d
```

This will start:
- Kafka (localhost:9092)
- Zookeeper (localhost:2181)
- MySQL Database (localhost:3306)
- User CDC Processor (localhost:8083)
- Bank Balance Streams (localhost:8084)
- Kafka UI (localhost:8090)

## 📋 API Documentation

### User CDC Processor Service

#### Create User
```http
POST http://localhost:8083/api/users
Content-Type: application/json

{
  "id": 1,
  "name": "John Doe",
  "email": "john.doe@example.com",
  "createdAt": "2026-02-25T10:00:00Z"
}
```

#### Get All Users
```http
GET http://localhost:8083/api/users
```

#### Get User by ID
```http
GET http://localhost:8083/api/users/1
```

### Bank Balance Streams

The streams application automatically processes bank transactions and updates balances in real-time.

#### Transaction Topic Format
```json
{
  "transactionId": "txn_12345",
  "accountId": "acc_67890",
  "amount": 100.50,
  "timestamp": "2026-02-25T10:00:00Z",
  "type": "DEPOSIT"
}
```

#### Balance Topic Format
```json
{
  "accountId": "acc_67890",
  "balance": 1500.75,
  "lastUpdated": "2026-02-25T10:00:00Z",
  "transactionCount": 5
}
```

## 🔄 Development Workflow

### Branch Strategy
- `main` - Production-ready database integration
- `develop` - Development features
- `feature/kafka-streams-enhancement` - Advanced streaming features
- `feature/cdc-improvements` - Enhanced CDC capabilities

### Building All Services
```bash
./scripts/build-all.sh
```

### Running Tests
```bash
./scripts/test-all.sh
```

## 📊 Service Dependencies

### CDC Flow
```
Database Changes → Kafka CDC → user-cdc-processor → Database Storage
```

### Streaming Flow
```
Bank Transactions → Kafka Streams → bank-balance-streams → Balance Calculations
```

## 🔧 Configuration

### Database Configuration
MySQL connection settings for user-cdc-processor:

```properties
spring.datasource.url=jdbc:mysql://localhost:3306/userdb
spring.datasource.username=root
spring.datasource.password=password
spring.jpa.hibernate.ddl-auto=update
```

### Kafka Configuration
All services use Kafka running on `localhost:9092` by default:

```properties
spring.kafka.bootstrap-servers=localhost:9092
```

### Topics Configuration
- `dbserver1.mydb.users` - Database change events for users
- `bank-transactions` - Bank transaction events
- `bank-balances` - Real-time balance updates

## 🗄️ Database Setup

### MySQL Schema for User CDC
```sql
CREATE DATABASE IF NOT EXISTS userdb;

USE userdb;

CREATE TABLE users (
    id BIGINT PRIMARY KEY AUTO_INCREMENT,
    name VARCHAR(255) NOT NULL,
    email VARCHAR(255) UNIQUE NOT NULL,
    created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
    updated_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP
);
```

### Topics for Bank Balance Streams
```bash
# Create topics for bank transactions and balances
kafka-topics --create --topic bank-transactions --bootstrap-server localhost:9092 --partitions 3 --replication-factor 1
kafka-topics --create --topic bank-balances --bootstrap-server localhost:9092 --partitions 3 --replication-factor 1
```

## 🧪 Testing

### Running Unit Tests
```bash
mvn test
```

### Running Integration Tests
```bash
mvn verify
```

### Stream Topology Testing
The bank-balance-streams includes comprehensive topology testing using Kafka Streams test utilities.

## 📝 Logging

Services use appropriate logging frameworks:
- Spring Boot logging for user-cdc-processor
- Log4j for bank-balance-streams

Configure log levels in respective configuration files.

## 🔍 Monitoring

### Kafka Topics
Monitor CDC and streaming data:
```bash
# Monitor user CDC events
kafka-console-consumer --bootstrap-server localhost:9092 --topic dbserver1.mydb.users --from-beginning

# Monitor bank transactions
kafka-console-consumer --bootstrap-server localhost:9092 --topic bank-transactions --from-beginning

# Monitor balance updates
kafka-console-consumer --bootstrap-server localhost:9092 --topic bank-balances --from-beginning
```

### Service Health
Check service health endpoints:
- `http://localhost:8083/actuator/health` - User CDC Processor
- `http://localhost:8084/actuator/health` - Bank Balance Streams

## 🤝 Contributing

1. Fork the repository
2. Create a feature branch
3. Make your changes
4. Add tests for new functionality
5. Submit a pull request

## 📄 License

This project is licensed under the MIT License - see the LICENSE file for details.

## 📞 Support

For support and questions:
- Create an issue in the repository
- Contact the development team

---

*Last Updated: February 2026*
