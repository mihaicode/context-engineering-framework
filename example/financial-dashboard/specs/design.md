# Design Document

> **📋 Document Interconnectedness Notice**: This document is part of an interconnected specification system. Changes to design may impact `requirements.md`, `tasks.md`, and `../steering/product.md`. Always review and update related documents when modifying the design.

## Overview

The Financial Dashboard is designed as a comprehensive, demo-focused web application for personal financial management. It leverages Next.js 15's App Router architecture, TypeScript for type safety, and Tailwind CSS v4 for styling. The application follows React Server Components patterns and implements basic security suitable for demonstration and development purposes, with a clear path for future production-grade enhancements.

**Note**: Initial implementation uses simplified demo authentication for rapid prototyping. Full production authentication and security features are planned for future implementation.

## Architecture

### Data Flow Architecture

The Financial Dashboard follows a clear data flow pattern from user interactions through API routes to data processing and storage. Understanding this flow is crucial for developers working on any part of the system.

```mermaid
graph TD
    A[User Browser] --> B[Next.js App Router]
    B --> C[Authentication Middleware]
    C --> D{Authenticated?}
    D -->|No| E[Login Page]
    D -->|Yes| F[Dashboard Layout]
    
    F --> G[Dashboard Widgets]
    F --> H[Transaction Management]
    F --> I[Portfolio View]
    F --> J[Reports & Analytics]
    F --> K[Budget Management]
    F --> L[Settings]
    
    G --> M[API Route: /api/dashboard]
    H --> N[API Route: /api/transactions]
    I --> O[API Route: /api/portfolio]
    J --> P[API Route: /api/reports]
    K --> Q[API Route: /api/budgets]
    L --> R[API Route: /api/settings]
    
    M --> S[PostgreSQL Database]
    N --> S
    O --> S
    P --> S
    Q --> S
    R --> S
    
    O --> T[Market Data API]
    P --> T
    
    N --> U[Bank Integration API]
    
    S --> V[Transaction Data]
    S --> W[Account Data]
    S --> X[Investment Data]
    S --> Y[Budget Data]
    S --> Z[User Settings]
    
    T --> AA[Real-time Stock Prices]
    T --> AB[Market Indices]
    
    U --> AC[Bank Account Balances]
    U --> AD[Transaction History]
    
    subgraph "Data Processing Layer"
        AE[Portfolio Calculator]
        AF[Budget Analyzer]
        AG[Report Generator]
        AH[Risk Assessor]
    end
    
    V --> AE
    W --> AE
    X --> AE
    Y --> AF
    AA --> AE
    AB --> AH
    
    AE --> AI[Portfolio Metrics]
    AF --> AJ[Budget Status]
    AG --> AK[Financial Reports]
    AH --> AL[Risk Metrics]
    
    AI --> I
    AJ --> K
    AK --> J
    AL --> G
```

#### Data Flow Explanation

1. **User Request Flow**: User interactions in the browser are routed through Next.js App Router and authenticated via middleware before reaching specific dashboard sections.

2. **API Layer**: Each dashboard section corresponds to dedicated API routes that handle business logic and data operations.

3. **Data Sources**: The system integrates three primary data sources:
   - **PostgreSQL Database**: Core application data (transactions, accounts, investments, budgets, settings)
   - **Market Data API**: Real-time financial market information
   - **Bank Integration API**: External bank account data and transaction history

4. **Data Processing**: A dedicated processing layer transforms raw data into actionable insights:
   - Portfolio Calculator: Combines investment data with market prices for portfolio valuation
   - Budget Analyzer: Processes transactions against budget categories
   - Report Generator: Aggregates data for comprehensive financial reports
   - Risk Assessor: Analyzes market data for investment risk metrics

5. **Response Flow**: Processed data flows back through the API routes to update the dashboard widgets and user interface components.

This architecture ensures clean separation of concerns, scalable data processing, and maintainable code structure.

### Application Structure

```bash
financial-dashboard/
├── app/                          # App Router directory
│   ├── (auth)/                  # Authentication route group
│   │   ├── login/              # Demo login page
│   │   └── logout/             # Logout functionality
│   ├── (dashboard)/            # Protected dashboard routes
│   │   ├── dashboard/          # Main dashboard overview
│   │   ├── transactions/       # Transaction management
│   │   ├── portfolio/          # Investment portfolio
│   │   ├── reports/            # Reports and analytics
│   │   ├── budgets/            # Budget management
│   │   └── settings/           # User settings
│   ├── api/                    # API routes
│   │   ├── auth/              # Authentication endpoints
│   │   ├── transactions/      # Transaction CRUD operations
│   │   ├── portfolio/         # Portfolio management
│   │   ├── reports/           # Report generation
│   │   ├── integrations/      # Bank API integrations
│   │   └── market-data/       # Real-time market data
│   ├── components/             # Reusable UI components
│   │   ├── ui/                # Base UI components
│   │   ├── charts/            # Financial charts
│   │   ├── forms/             # Form components
│   │   └── widgets/           # Dashboard widgets
│   ├── lib/                   # Utility libraries
│   │   ├── auth.ts           # Authentication logic
│   │   ├── db.ts             # Database connection
│   │   ├── encryption.ts     # Data encryption
│   │   ├── validation.ts     # Data validation
│   │   └── market-api.ts     # Market data API client
│   ├── hooks/                 # Custom React hooks
│   ├── types/                 # TypeScript type definitions
│   ├── middleware.ts          # Authentication middleware
│   ├── layout.tsx            # Root layout component
│   ├── page.tsx              # Landing page
│   └── globals.css           # Global styles
├── public/                    # Static assets
├── prisma/                   # Database schema and migrations
├── docs/                     # Documentation
├── tests/                    # Test files
└── config files              # Configuration files
```

### Technology Stack

- **Framework**: Next.js 15 with App Router
- **Language**: TypeScript 5
- **Database**: PostgreSQL with Prisma ORM
- **Authentication**: Simple demo authentication (future: NextAuth.js with JWT and OAuth)
- **Styling**: Tailwind CSS v4 with shadcn/ui components
- **Charts**: Recharts for financial visualizations
- **State Management**: Zustand for global state
- **Validation**: Zod for schema validation
- **Real-time**: Server-Sent Events for live data updates
- **Security**: bcrypt for password hashing, crypto for encryption
- **Testing**: Jest, React Testing Library, Playwright
- **Deployment**: Vercel with edge functions

## Components and Interfaces

### Authentication System (Demo Implementation)

**Purpose**: Simple authentication for demo purposes (matching requirements.md R1 specification)

**Key Components**:

- Basic login form with hardcoded test credentials (username: `demo`, password: `demo123`)
- Simple session management using cookies/localStorage  
- Route protection middleware for dashboard access
- Basic logout functionality that clears session

**Design Note**: This implementation deliberately maintains minimal complexity to match requirements.md specification of "hardcoded test credentials" for rapid prototyping.

**Interface**:

```typescript
interface DemoUser {
  id: string;
  username: string;
  role: 'demo';
}

interface DemoSession {
  user: DemoUser;
  isAuthenticated: boolean;
}

// Demo credentials (exactly matching requirements.md R1)
const DEMO_CREDENTIALS = {
  username: 'demo',
  password: 'demo123'
};
```

**Future Production Interface** (deferred to future implementation):

```typescript
interface AuthUser {
  id: string;
  email: string;
  name: string;
  role: 'user' | 'admin';
  mfaEnabled: boolean;
  lastLogin: Date;
}

interface AuthSession {
  user: AuthUser;
  accessToken: string;
  refreshToken: string;
  expiresAt: Date;
}
```

### Dashboard Overview Component

**Purpose**: Comprehensive financial overview with key metrics and real-time updates

**Key Features**:

- Net worth and account balance display
- Income vs expenses charts
- Recent transactions summary
- Portfolio performance indicators
- Customizable widget layout

**Interface**:

```typescript
interface DashboardData {
  netWorth: number;
  totalBalance: number;
  monthlyIncome: number;
  monthlyExpenses: number;
  portfolioValue: number;
  portfolioChange: number;
  recentTransactions: Transaction[];
}
```

### Transaction Management System

**Purpose**: Complete transaction tracking with categorization and search

**Key Features**:

- Transaction CRUD operations
- Smart categorization with ML suggestions
- Bulk import from CSV and bank APIs
- Advanced filtering and search
- Audit trail for all changes

**Interface**:

```typescript
interface Transaction {
  id: string;
  amount: number;
  description: string;
  category: Category;
  date: Date;
  account: Account;
  tags: string[];
  notes?: string;
  receipt?: string;
  createdAt: Date;
  updatedAt: Date;
}

interface Category {
  id: string;
  name: string;
  color: string;
  icon: string;
  parentId?: string;
  budgetLimit?: number;
}
```

### Portfolio Management System

**Purpose**: Investment tracking with real-time market data

**Key Features**:

- Multi-asset portfolio tracking
- Real-time price updates
- Performance analytics and benchmarking
- Asset allocation visualizations
- Dividend and split tracking

**Interface**:

```typescript
interface Portfolio {
  id: string;
  name: string;
  holdings: Holding[];
  totalValue: number;
  totalCost: number;
  totalGainLoss: number;
  dailyChange: number;
}

interface Holding {
  id: string;
  symbol: string;
  name: string;
  quantity: number;
  averageCost: number;
  currentPrice: number;
  marketValue: number;
  gainLoss: number;
  assetType: 'stock' | 'bond' | 'crypto' | 'fund';
}
```

### Reporting and Analytics Engine

**Purpose**: Advanced financial analytics and report generation

**Key Features**:

- Customizable date range reports
- Spending trend analysis
- Cash flow projections
- Export to PDF and CSV
- Automated insights and alerts

**Interface**:

```typescript
interface FinancialReport {
  id: string;
  type: 'income-statement' | 'cash-flow' | 'net-worth' | 'custom';
  period: DateRange;
  data: ReportData;
  insights: Insight[];
  generatedAt: Date;
}

interface ReportData {
  income: CategoryTotal[];
  expenses: CategoryTotal[];
  netCashFlow: number;
  projections?: Projection[];
}
```

### Budget Management System

**Purpose**: Budget creation, tracking, and goal management

**Key Features**:

- Category-based budget allocation
- Progress tracking with alerts
- Goal setting and milestone tracking
- Automated budget suggestions
- Variance analysis

**Interface**:

```typescript
interface Budget {
  id: string;
  name: string;
  period: 'monthly' | 'quarterly' | 'yearly';
  categories: BudgetCategory[];
  startDate: Date;
  endDate: Date;
  totalAllocated: number;
  totalSpent: number;
}

interface BudgetCategory {
  categoryId: string;
  allocated: number;
  spent: number;
  remaining: number;
  alerts: AlertRule[];
}
```

## Data Models

### Core Financial Entities

```typescript
// User and Account Management (Demo Implementation - simplified per requirements.md)
interface DemoUser {
  id: string;
  username: string;
  role: 'demo';
}

// Future Production User Model (deferred)
interface User {
  id: string;
  email: string;
  name: string;
  passwordHash: string;
  mfaSecret?: string;
  preferences: UserPreferences;
  createdAt: Date;
  updatedAt: Date;
}

interface Account {
  id: string;
  userId: string;
  name: string;
  type: 'checking' | 'savings' | 'credit' | 'investment' | 'loan';
  balance: number;
  currency: string;
  institution?: string;
  accountNumber?: string;
  isActive: boolean;
}

// Transaction and Category Models
interface Transaction {
  id: string;
  userId: string;
  accountId: string;
  amount: number;
  description: string;
  categoryId: string;
  date: Date;
  type: 'income' | 'expense' | 'transfer';
  status: 'pending' | 'completed' | 'cancelled';
  tags: string[];
  notes?: string;
  receiptUrl?: string;
  recurringRuleId?: string;
}

// Investment and Portfolio Models
interface Investment {
  id: string;
  portfolioId: string;
  symbol: string;
  name: string;
  assetType: 'stock' | 'bond' | 'etf' | 'crypto' | 'commodity';
  quantity: number;
  averageCost: number;
  currentPrice: number;
  lastUpdated: Date;
}

// Budget and Goal Models
interface FinancialGoal {
  id: string;
  userId: string;
  name: string;
  targetAmount: number;
  currentAmount: number;
  targetDate: Date;
  category: string;
  priority: 'low' | 'medium' | 'high';
  status: 'active' | 'completed' | 'paused';
}
```

### Security and Encryption Models

```typescript
interface EncryptedData {
  data: string;
  iv: string;
  tag: string;
  algorithm: string;
}

interface AuditLog {
  id: string;
  userId: string;
  action: string;
  entityType: string;
  entityId: string;
  oldValues?: Record<string, any>;
  newValues?: Record<string, any>;
  ipAddress: string;
  userAgent: string;
  timestamp: Date;
}
```

## Error Handling

### Basic Error Handling (Demo Implementation)

- **Authentication Errors**: Clear error messages for demo login failures
- **Authorization Errors**: Simple access denied messages for protected routes
- **Data Validation**: Basic input validation and sanitization
- **Financial Data Integrity**: Transaction rollback on calculation errors
- **API Rate Limiting**: Basic rate limiting for API endpoints

### Basic Data Protection (Demo Implementation)

- **HTTPS Enforcement**: Secure communications using TLS
- **Input Sanitization**: Basic protection against XSS and injection attacks
- **Environment Variables**: Secure configuration management
- **Session Management**: Simple session timeout and cleanup
- **Basic Logging**: Simple audit trails for user actions

### Future Production Security (Deferred)

- **Advanced Encryption**: AES-256 encryption for sensitive data at rest
- **Comprehensive Security**: Full TLS 1.3, data masking, backup integrity
- **Anomaly Detection**: Real-time monitoring for suspicious activities
- **Security Auditing**: Comprehensive penetration testing and compliance

### Real-time Data Handling

- **Market Data Failures**: Graceful fallback to cached data with staleness indicators
- **Bank API Timeouts**: Retry logic with exponential backoff
- **Connection Loss**: Offline-capable UI with sync when reconnected
- **Data Conflicts**: Conflict resolution for concurrent edits

## Testing Strategy

### Testing Framework and Tools

**Primary Testing Stack:**

- **Unit Testing**: Jest with React Testing Library for component and logic testing
- **Integration Testing**: Jest with Supertest for API endpoint testing
- **End-to-End Testing**: Playwright for full user journey testing
- **Visual Testing**: Playwright with screenshot comparison for UI regression testing
- **Performance Testing**: Lighthouse CI for performance metrics and Core Web Vitals
- **Security Testing**: OWASP ZAP integration and custom security test suites

**Test Structure:**

```bash
tests/
├── unit/                    # Unit tests for individual components and utilities
│   ├── components/         # React component tests
│   ├── lib/               # Utility function tests
│   ├── hooks/             # Custom hook tests
│   └── api/               # API route handler tests
├── integration/            # Integration tests for API endpoints and data flow
│   ├── auth/              # Authentication flow tests
│   ├── transactions/      # Transaction CRUD tests
│   ├── portfolio/         # Portfolio calculation tests
│   └── reports/           # Report generation tests
├── e2e/                   # End-to-end tests for complete user workflows
│   ├── auth-flow.spec.ts  # Login/logout scenarios
│   ├── dashboard.spec.ts  # Dashboard interaction tests
│   └── transactions.spec.ts # Transaction management tests
├── performance/           # Performance and load testing
│   ├── lighthouse/        # Lighthouse CI configuration
│   └── load-tests/        # Load testing scenarios
└── security/              # Security-specific tests
    ├── auth-security.spec.ts
    └── data-protection.spec.ts
```

### Security Testing

1. **Authentication Testing**
   - **Tools**: Jest + Supertest for API testing, Playwright for E2E flows
   - **Coverage**: Password strength validation, session management, route protection
   - **Automation**: CI/CD pipeline integration with security test gates
   - **Metrics**: 100% coverage of authentication endpoints and middleware

2. **Data Protection Testing**
   - **Tools**: Custom encryption test suite, database migration testing
   - **Coverage**: Data encryption at rest, secure data transmission, access control
   - **Automation**: Automated vulnerability scanning with OWASP ZAP
   - **Metrics**: Zero security vulnerabilities in CI/CD pipeline

### Financial Logic Testing

1. **Calculation Accuracy Testing**
   - **Tools**: Jest with precision decimal libraries for financial calculations
   - **Coverage**: Portfolio valuation, budget variance, currency conversion, tax calculations
   - **Test Data**: Comprehensive test scenarios with edge cases and boundary conditions
   - **Validation**: Cross-verification with known financial calculation standards
   - **Metrics**: 100% test coverage for all financial calculation functions

2. **Data Integrity Testing**
   - **Tools**: Database integration tests with test transactions
   - **Coverage**: Transaction reconciliation, investment tracking, report consistency
   - **Automation**: Automated data validation checks in CI/CD pipeline
   - **Metrics**: Zero data inconsistencies in automated test runs

### Performance Testing

1. **Load Testing**
   - **Tools**: Artillery for API load testing, Lighthouse CI for frontend performance
   - **Coverage**: Concurrent user scenarios, large dataset handling, real-time updates
   - **Thresholds**: <2s page load time, >90 Lighthouse performance score
   - **Automation**: Performance regression tests in CI/CD pipeline

2. **Integration Testing**
   - **Tools**: Jest with mock services for third-party API testing
   - **Coverage**: Bank API reliability, market data feeds, service failover scenarios
   - **Automation**: Health check monitoring and automated failover testing
   - **Metrics**: 99.9% uptime for critical integrations

### User Experience Testing

1. **Accessibility Testing**
   - **Tools**: Jest with @testing-library/jest-dom, axe-core for automated a11y testing
   - **Coverage**: WCAG 2.1 AA compliance, screen reader compatibility, keyboard navigation
   - **Automation**: Accessibility tests integrated into component test suites
   - **Metrics**: Zero accessibility violations in automated testing

2. **Cross-Browser and Device Testing**
   - **Tools**: Playwright with multiple browser engines, BrowserStack integration
   - **Coverage**: Desktop browsers (Chrome, Firefox, Safari, Edge), mobile devices (iOS, Android)
   - **Automation**: Cross-browser test matrix in CI/CD pipeline
   - **Metrics**: 100% feature compatibility across target browsers and devices

### Test-Driven Development Integration

**Development Workflow:**

1. **Red**: Write failing tests for new features based on requirements
2. **Green**: Implement minimal code to make tests pass
3. **Refactor**: Improve code while maintaining test coverage
4. **Verify**: Run comprehensive test suite including integration and E2E tests

**Quality Gates:**

- **Unit Test Coverage**: Minimum 90% coverage for business logic
- **Integration Test Coverage**: 100% coverage for API endpoints
- **E2E Test Coverage**: All critical user journeys covered
- **Performance Thresholds**: All Lighthouse metrics >90
- **Security Standards**: Zero high/medium vulnerabilities in scans

**Continuous Integration:**

- Automated test execution on every pull request
- Performance regression detection and blocking
- Security vulnerability scanning and reporting
- Accessibility compliance verification
- Cross-browser compatibility validation
  - Report generation workflow
  - Error message clarity

## Implementation Considerations

### Performance Optimizations

- **Database Optimization**: Indexed queries for financial data retrieval
- **Caching Strategy**: Redis for session data and market prices
- **Real-time Updates**: Server-Sent Events for live portfolio updates
- **Image Optimization**: Lazy loading for charts and receipt images
- **Code Splitting**: Route-based splitting for faster page loads

### Security Implementation

- **Zero-Trust Architecture**: Verify every request and user action
- **Principle of Least Privilege**: Minimal access rights for all operations
- **Data Classification**: Tiered security based on data sensitivity
- **Incident Response**: Automated alerting for security events
- **Compliance**: SOC 2 Type II and PCI DSS compliance preparation

### Scalability Architecture

- **Microservices Ready**: Modular design for future service extraction
- **Database Sharding**: User-based partitioning for horizontal scaling
- **CDN Integration**: Global asset distribution for performance
- **Auto-scaling**: Cloud infrastructure with demand-based scaling
- **API Rate Limiting**: Fair usage policies and abuse prevention

### Developer Experience

- **Type Safety**: Comprehensive TypeScript coverage
- **API Documentation**: OpenAPI specifications for all endpoints
- **Development Tools**: Hot reload, TypeScript checking, and linting
- **Testing Framework**: Comprehensive unit, integration, and E2E testing
- **CI/CD Pipeline**: Automated testing, security scanning, and deployment
