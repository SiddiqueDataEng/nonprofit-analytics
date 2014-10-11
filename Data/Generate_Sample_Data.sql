-- =============================================
-- NonProfit Analytics Sample Data Generation Script
-- Generates realistic test data for comprehensive analytics testing
-- =============================================

USE NonProfitAnalyticsDB;
GO

-- Clear existing sample data
DELETE FROM nonprofit.FinancialTransactions;
DELETE FROM nonprofit.GrantProgramAllocations;
DELETE FROM nonprofit.Grants;
DELETE FROM nonprofit.VolunteerActivities;
DELETE FROM nonprofit.Volunteers;
DELETE FROM nonprofit.Donations;
DELETE FROM nonprofit.Programs;
DELETE FROM nonprofit.Donors;
GO

-- =============================================
-- Generate Sample Donors (500 