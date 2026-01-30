-- =====================================================
-- Digital Payments Feature Adoption Analysis
-- Database Schema Definition
-- =====================================================
-- This schema defines the structure for analyzing
-- digital payments feature adoption, retention, and
-- user behavior patterns.
-- =====================================================

-- Users Table
-- Contains user signup information and demographics
CREATE TABLE users (
    user_id VARCHAR(10) PRIMARY KEY,
    signup_date DATE NOT NULL,
    city VARCHAR(50) NOT NULL,
    device_type VARCHAR(10) NOT NULL CHECK (device_type IN ('Android', 'iOS')),
    acquisition_channel VARCHAR(20) NOT NULL CHECK (acquisition_channel IN ('Organic', 'Referral', 'Paid'))
);

-- Transactions Table
-- Records all payment transactions made by users
CREATE TABLE transactions (
    transaction_id VARCHAR(15) PRIMARY KEY,
    user_id VARCHAR(10) NOT NULL,
    txn_date DATE NOT NULL,
    amount DECIMAL(10, 2) NOT NULL CHECK (amount > 0),
    payment_method VARCHAR(10) NOT NULL CHECK (payment_method IN ('UPI', 'Wallet', 'Card')),
    status VARCHAR(10) NOT NULL CHECK (status IN ('Success', 'Failed')),
    FOREIGN KEY (user_id) REFERENCES users(user_id)
);

-- Sessions Table
-- Tracks user app sessions for retention analysis
CREATE TABLE sessions (
    session_id VARCHAR(15) PRIMARY KEY,
    user_id VARCHAR(10) NOT NULL,
    session_date DATE NOT NULL,
    FOREIGN KEY (user_id) REFERENCES users(user_id)
);

-- Indexes for performance optimization
CREATE INDEX idx_transactions_user_id ON transactions(user_id);
CREATE INDEX idx_transactions_txn_date ON transactions(txn_date);
CREATE INDEX idx_transactions_status ON transactions(status);
CREATE INDEX idx_sessions_user_id ON sessions(user_id);
CREATE INDEX idx_sessions_session_date ON sessions(session_date);
CREATE INDEX idx_users_signup_date ON users(signup_date);
CREATE INDEX idx_users_acquisition_channel ON users(acquisition_channel);

-- =====================================================
-- Data Loading Notes:
-- Load data from CSV files:
-- 1. users.csv -> users table
-- 2. transactions.csv -> transactions table
-- 3. sessions.csv -> sessions table
-- =====================================================

