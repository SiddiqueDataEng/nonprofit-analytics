-- =============================================
-- NonProfit Analytics Database Creation Script
-- Comprehensive Non-Profit Analytics and Donor Management Platform
-- =============================================

USE master;
GO

-- Create database if it doesn't exist
IF NOT EXISTS (SELECT name FROM sys.databases WHERE name = 'NonProfitAnalyticsDB')
BEGIN
    CREATE DATABASE NonProfitAnalyticsDB
    ON (
        NAME = 'NonProfitAnalyticsDB_Data',
        FILENAME = 'C:\Data\NonProfitAnalyticsDB_Data.mdf',
        SIZE = 1GB,
        MAXSIZE = 10GB,
        FILEGROWTH = 100MB
    )
    LOG ON (
        NAME = 'NonProfitAnalyticsDB_Log',
        FILENAME = 'C:\Data\NonProfitAnalyticsDB_Log.ldf',
        SIZE = 256MB,
        MAXSIZE = 2GB,
        FILEGROWTH = 50MB
    );
END
GO

USE NonProfitAnalyticsDB;
GO

-- =============================================
-- Create Schemas
-- =============================================

-- Main business schema
IF NOT EXISTS (SELECT * FROM sys.schemas WHERE name = 'nonprofit')
    EXEC('CREATE SCHEMA nonprofit');
GO

-- Staging schema for ETL operations
IF NOT EXISTS (SELECT * FROM sys.schemas WHERE name = 'staging')
    EXEC('CREATE SCHEMA staging');
GO

-- Logging and audit schema
IF NOT EXISTS (SELECT * FROM sys.schemas WHERE name = 'logging')
    EXEC('CREATE SCHEMA logging');
GO

-- Reference data schema
IF NOT EXISTS (SELECT * FROM sys.schemas WHERE name = 'reference')
    EXEC('CREATE SCHEMA reference');
GO

-- Analytics and reporting schema
IF NOT EXISTS (SELECT * FROM sys.schemas WHERE name = 'analytics')
    EXEC('CREATE SCHEMA analytics');
GO

-- =============================================
-- Reference Tables
-- =============================================

-- Donor Types
CREATE TABLE reference.DonorTypes (
    DonorTypeID INT IDENTITY(1,1) PRIMARY KEY,
    DonorTypeName NVARCHAR(50) NOT NULL,
    Description NVARCHAR(255),
    MinimumAmount DECIMAL(18,2),
    MaximumAmount DECIMAL(18,2),
    IsActive BIT DEFAULT 1,
    CreatedDate DATETIME2 DEFAULT GETDATE(),
    ModifiedDate DATETIME2 DEFAULT GETDATE()
);

-- Program Categories
CREATE TABLE reference.ProgramCategories (
    CategoryID INT IDENTITY(1,1) PRIMARY KEY,
    CategoryName NVARCHAR(100) NOT NULL,
    Description NVARCHAR(500),
    ParentCategoryID INT,
    IsActive BIT DEFAULT 1,
    CreatedDate DATETIME2 DEFAULT GETDATE(),
    ModifiedDate DATETIME2 DEFAULT GETDATE(),
    FOREIGN KEY (ParentCategoryID) REFERENCES reference.ProgramCategories(CategoryID)
);

-- Grant Types
CREATE TABLE reference.GrantTypes (
    GrantTypeID INT IDENTITY(1,1) PRIMARY KEY,
    GrantTypeName NVARCHAR(100) NOT NULL,
    Description NVARCHAR(500),
    TypicalDuration INT, -- in months
    RequiresMatching BIT DEFAULT 0,
    IsActive BIT DEFAULT 1,
    CreatedDate DATETIME2 DEFAULT GETDATE(),
    ModifiedDate DATETIME2 DEFAULT GETDATE()
);

-- =============================================
-- Core Business Tables
-- =============================================

-- Donors
CREATE TABLE nonprofit.Donors (
    DonorID INT IDENTITY(1,1) PRIMARY KEY,
    DonorTypeID INT NOT NULL,
    FirstName NVARCHAR(100),
    LastName NVARCHAR(100),
    OrganizationName NVARCHAR(200),
    Email NVARCHAR(255),
    Phone NVARCHAR(20),
    Address NVARCHAR(500),
    City NVARCHAR(100),
    State NVARCHAR(50),
    ZipCode NVARCHAR(20),
    Country NVARCHAR(100) DEFAULT 'USA',
    PreferredContactMethod NVARCHAR(20),
    TotalLifetimeDonations DECIMAL(18,2) DEFAULT 0,
    FirstDonationDate DATE,
    LastDonationDate DATE,
    DonationFrequency NVARCHAR(20),
    IsActive BIT DEFAULT 1,
    CreatedDate DATETIME2 DEFAULT GETDATE(),
    ModifiedDate DATETIME2 DEFAULT GETDATE(),
    FOREIGN KEY (DonorTypeID) REFERENCES reference.DonorTypes(DonorTypeID)
);

-- Programs
CREATE TABLE nonprofit.Programs (
    ProgramID INT IDENTITY(1,1) PRIMARY KEY,
    CategoryID INT NOT NULL,
    ProgramName NVARCHAR(200) NOT NULL,
    Description NVARCHAR(1000),
    StartDate DATE,
    EndDate DATE,
    Budget DECIMAL(18,2),
    ActualSpent DECIMAL(18,2) DEFAULT 0,
    TargetBeneficiaries INT,
    ActualBeneficiaries INT DEFAULT 0,
    ProgramManager NVARCHAR(100),
    Status NVARCHAR(20) DEFAULT 'Active',
    IsActive BIT DEFAULT 1,
    CreatedDate DATETIME2 DEFAULT GETDATE(),
    ModifiedDate DATETIME2 DEFAULT GETDATE(),
    FOREIGN KEY (CategoryID) REFERENCES reference.ProgramCategories(CategoryID)
);

-- Donations
CREATE TABLE nonprofit.Donations (
    DonationID INT IDENTITY(1,1) PRIMARY KEY,
    DonorID INT NOT NULL,
    ProgramID INT,
    DonationAmount DECIMAL(18,2) NOT NULL,
    DonationDate DATE NOT NULL,
    PaymentMethod NVARCHAR(50),
    TransactionID NVARCHAR(100),
    IsRecurring BIT DEFAULT 0,
    RecurrenceFrequency NVARCHAR(20),
    CampaignSource NVARCHAR(100),
    Notes NVARCHAR(500),
    TaxDeductible BIT DEFAULT 1,
    ReceiptSent BIT DEFAULT 0,
    ThankYouSent BIT DEFAULT 0,
    CreatedDate DATETIME2 DEFAULT GETDATE(),
    ModifiedDate DATETIME2 DEFAULT GETDATE(),
    FOREIGN KEY (DonorID) REFERENCES nonprofit.Donors(DonorID),
    FOREIGN KEY (ProgramID) REFERENCES nonprofit.Programs(ProgramID)
);

-- Volunteers
CREATE TABLE nonprofit.Volunteers (
    VolunteerID INT IDENTITY(1,1) PRIMARY KEY,
    FirstName NVARCHAR(100) NOT NULL,
    LastName NVARCHAR(100) NOT NULL,
    Email NVARCHAR(255),
    Phone NVARCHAR(20),
    Address NVARCHAR(500),
    City NVARCHAR(100),
    State NVARCHAR(50),
    ZipCode NVARCHAR(20),
    Skills NVARCHAR(1000),
    Availability NVARCHAR(500),
    BackgroundCheckDate DATE,
    BackgroundCheckStatus NVARCHAR(20),
    TotalHoursVolunteered DECIMAL(10,2) DEFAULT 0,
    FirstVolunteerDate DATE,
    LastVolunteerDate DATE,
    IsActive BIT DEFAULT 1,
    CreatedDate DATETIME2 DEFAULT GETDATE(),
    ModifiedDate DATETIME2 DEFAULT GETDATE()
);

-- Volunteer Activities
CREATE TABLE nonprofit.VolunteerActivities (
    ActivityID INT IDENTITY(1,1) PRIMARY KEY,
    VolunteerID INT NOT NULL,
    ProgramID INT,
    ActivityDate DATE NOT NULL,
    HoursWorked DECIMAL(5,2) NOT NULL,
    ActivityDescription NVARCHAR(500),
    SupervisorName NVARCHAR(100),
    Notes NVARCHAR(500),
    CreatedDate DATETIME2 DEFAULT GETDATE(),
    ModifiedDate DATETIME2 DEFAULT GETDATE(),
    FOREIGN KEY (VolunteerID) REFERENCES nonprofit.Volunteers(VolunteerID),
    FOREIGN KEY (ProgramID) REFERENCES nonprofit.Programs(ProgramID)
);

-- Grants
CREATE TABLE nonprofit.Grants (
    GrantID INT IDENTITY(1,1) PRIMARY KEY,
    GrantTypeID INT NOT NULL,
    GrantorName NVARCHAR(200) NOT NULL,
    GrantName NVARCHAR(200) NOT NULL,
    GrantAmount DECIMAL(18,2) NOT NULL,
    ApplicationDate DATE,
    AwardDate DATE,
    StartDate DATE,
    EndDate DATE,
    Status NVARCHAR(20) DEFAULT 'Applied',
    PurposeDescription NVARCHAR(1000),
    RequiresReporting BIT DEFAULT 1,
    MatchingRequired DECIMAL(18,2) DEFAULT 0,
    MatchingSecured DECIMAL(18,2) DEFAULT 0,
    AmountReceived DECIMAL(18,2) DEFAULT 0,
    AmountSpent DECIMAL(18,2) DEFAULT 0,
    ProjectManager NVARCHAR(100),
    Notes NVARCHAR(1000),
    CreatedDate DATETIME2 DEFAULT GETDATE(),
    ModifiedDate DATETIME2 DEFAULT GETDATE(),
    FOREIGN KEY (GrantTypeID) REFERENCES reference.GrantTypes(GrantTypeID)
);

-- Grant Program Allocations
CREATE TABLE nonprofit.GrantProgramAllocations (
    AllocationID INT IDENTITY(1,1) PRIMARY KEY,
    GrantID INT NOT NULL,
    ProgramID INT NOT NULL,
    AllocatedAmount DECIMAL(18,2) NOT NULL,
    SpentAmount DECIMAL(18,2) DEFAULT 0,
    AllocationDate DATE DEFAULT GETDATE(),
    Notes NVARCHAR(500),
    CreatedDate DATETIME2 DEFAULT GETDATE(),
    ModifiedDate DATETIME2 DEFAULT GETDATE(),
    FOREIGN KEY (GrantID) REFERENCES nonprofit.Grants(GrantID),
    FOREIGN KEY (ProgramID) REFERENCES nonprofit.Programs(ProgramID)
);

-- Financial Transactions
CREATE TABLE nonprofit.FinancialTransactions (
    TransactionID INT IDENTITY(1,1) PRIMARY KEY,
    TransactionType NVARCHAR(50) NOT NULL, -- Income, Expense, Transfer
    Amount DECIMAL(18,2) NOT NULL,
    TransactionDate DATE NOT NULL,
    AccountCode NVARCHAR(20),
    Description NVARCHAR(500),
    ProgramID INT,
    GrantID INT,
    DonationID INT,
    VendorName NVARCHAR(200),
    InvoiceNumber NVARCHAR(100),
    ApprovedBy NVARCHAR(100),
    Notes NVARCHAR(500),
    CreatedDate DATETIME2 DEFAULT GETDATE(),
    ModifiedDate DATETIME2 DEFAULT GETDATE(),
    FOREIGN KEY (ProgramID) REFERENCES nonprofit.Programs(ProgramID),
    FOREIGN KEY (GrantID) REFERENCES nonprofit.Grants(GrantID),
    FOREIGN KEY (DonationID) REFERENCES nonprofit.Donations(DonationID)
);

-- =============================================
-- Analytics Tables
-- =============================================

-- Donor Analytics
CREATE TABLE analytics.DonorAnalytics (
    AnalyticsID INT IDENTITY(1,1) PRIMARY KEY,
    DonorID INT NOT NULL,
    AnalysisDate DATE NOT NULL,
    DonorSegment NVARCHAR(50),
    LifetimeValue DECIMAL(18,2),
    AverageDonationAmount DECIMAL(18,2),
    DonationFrequency DECIMAL(5,2),
    LastDonationDaysAgo INT,
    ChurnRiskScore DECIMAL(5,2),
    EngagementScore DECIMAL(5,2),
    PreferredCampaignType NVARCHAR(100),
    PredictedNextDonation DECIMAL(18,2),
    CreatedDate DATETIME2 DEFAULT GETDATE(),
    FOREIGN KEY (DonorID) REFERENCES nonprofit.Donors(DonorID)
);

-- Program Impact Metrics
CREATE TABLE analytics.ProgramImpactMetrics (
    MetricID INT IDENTITY(1,1) PRIMARY KEY,
    ProgramID INT NOT NULL,
    MetricDate DATE NOT NULL,
    BeneficiariesServed INT,
    CostPerBeneficiary DECIMAL(18,2),
    EfficiencyRatio DECIMAL(5,4),
    OutcomeScore DECIMAL(5,2),
    SatisfactionRating DECIMAL(3,2),
    RetentionRate DECIMAL(5,2),
    ImpactDescription NVARCHAR(1000),
    CreatedDate DATETIME2 DEFAULT GETDATE(),
    FOREIGN KEY (ProgramID) REFERENCES nonprofit.Programs(ProgramID)
);

-- Financial Performance Metrics
CREATE TABLE analytics.FinancialPerformanceMetrics (
    MetricID INT IDENTITY(1,1) PRIMARY KEY,
    MetricDate DATE NOT NULL,
    TotalRevenue DECIMAL(18,2),
    TotalExpenses DECIMAL(18,2),
    NetIncome DECIMAL(18,2),
    ProgramExpenseRatio DECIMAL(5,4),
    FundraisingEfficiency DECIMAL(5,4),
    AdministrativeRatio DECIMAL(5,4),
    CashReserves DECIMAL(18,2),
    MonthsOfReserves DECIMAL(5,2),
    CreatedDate DATETIME2 DEFAULT GETDATE()
);

-- =============================================
-- Staging Tables for ETL
-- =============================================

-- Staging Donor Data
CREATE TABLE staging.DonorData (
    StagingID INT IDENTITY(1,1) PRIMARY KEY,
    SourceSystem NVARCHAR(50),
    ExternalID NVARCHAR(100),
    FirstName NVARCHAR(100),
    LastName NVARCHAR(100),
    OrganizationName NVARCHAR(200),
    Email NVARCHAR(255),
    Phone NVARCHAR(20),
    Address NVARCHAR(500),
    City NVARCHAR(100),
    State NVARCHAR(50),
    ZipCode NVARCHAR(20),
    Country NVARCHAR(100),
    DonorType NVARCHAR(50),
    PreferredContactMethod NVARCHAR(20),
    LoadDate DATETIME2 DEFAULT GETDATE(),
    ProcessedFlag BIT DEFAULT 0,
    ErrorMessage NVARCHAR(1000)
);

-- Staging Donation Data
CREATE TABLE staging.DonationData (
    StagingID INT IDENTITY(1,1) PRIMARY KEY,
    SourceSystem NVARCHAR(50),
    ExternalDonorID NVARCHAR(100),
    ExternalProgramID NVARCHAR(100),
    DonationAmount DECIMAL(18,2),
    DonationDate DATE,
    PaymentMethod NVARCHAR(50),
    TransactionID NVARCHAR(100),
    IsRecurring BIT,
    RecurrenceFrequency NVARCHAR(20),
    CampaignSource NVARCHAR(100),
    LoadDate DATETIME2 DEFAULT GETDATE(),
    ProcessedFlag BIT DEFAULT 0,
    ErrorMessage NVARCHAR(1000)
);

-- =============================================
-- Logging Tables
-- =============================================

-- ETL Process Log
CREATE TABLE logging.ETLProcessLog (
    LogID INT IDENTITY(1,1) PRIMARY KEY,
    ProcessName NVARCHAR(100) NOT NULL,
    StartTime DATETIME2 NOT NULL,
    EndTime DATETIME2,
    Status NVARCHAR(20) NOT NULL, -- Running, Success, Failed
    RecordsProcessed INT DEFAULT 0,
    RecordsInserted INT DEFAULT 0,
    RecordsUpdated INT DEFAULT 0,
    RecordsRejected INT DEFAULT 0,
    ErrorMessage NVARCHAR(MAX),
    CreatedDate DATETIME2 DEFAULT GETDATE()
);

-- Data Quality Log
CREATE TABLE logging.DataQualityLog (
    LogID INT IDENTITY(1,1) PRIMARY KEY,
    TableName NVARCHAR(100) NOT NULL,
    ColumnName NVARCHAR(100),
    QualityRule NVARCHAR(200) NOT NULL,
    RecordsChecked INT NOT NULL,
    RecordsFailed INT NOT NULL,
    FailureRate DECIMAL(5,4),
    CheckDate DATETIME2 DEFAULT GETDATE(),
    Details NVARCHAR(MAX)
);

-- =============================================
-- Indexes for Performance
-- =============================================

-- Donors indexes
CREATE INDEX IX_Donors_DonorType ON nonprofit.Donors(DonorTypeID);
CREATE INDEX IX_Donors_Email ON nonprofit.Donors(Email);
CREATE INDEX IX_Donors_LastDonationDate ON nonprofit.Donors(LastDonationDate);
CREATE INDEX IX_Donors_TotalLifetimeDonations ON nonprofit.Donors(TotalLifetimeDonations);

-- Donations indexes
CREATE INDEX IX_Donations_DonorID ON nonprofit.Donations(DonorID);
CREATE INDEX IX_Donations_ProgramID ON nonprofit.Donations(ProgramID);
CREATE INDEX IX_Donations_DonationDate ON nonprofit.Donations(DonationDate);
CREATE INDEX IX_Donations_Amount ON nonprofit.Donations(DonationAmount);

-- Programs indexes
CREATE INDEX IX_Programs_CategoryID ON nonprofit.Programs(CategoryID);
CREATE INDEX IX_Programs_Status ON nonprofit.Programs(Status);
CREATE INDEX IX_Programs_StartDate ON nonprofit.Programs(StartDate);

-- Volunteers indexes
CREATE INDEX IX_Volunteers_Email ON nonprofit.Volunteers(Email);
CREATE INDEX IX_Volunteers_LastVolunteerDate ON nonprofit.Volunteers(LastVolunteerDate);

-- Grants indexes
CREATE INDEX IX_Grants_GrantTypeID ON nonprofit.Grants(GrantTypeID);
CREATE INDEX IX_Grants_Status ON nonprofit.Grants(Status);
CREATE INDEX IX_Grants_AwardDate ON nonprofit.Grants(AwardDate);

-- Financial Transactions indexes
CREATE INDEX IX_FinancialTransactions_Type ON nonprofit.FinancialTransactions(TransactionType);
CREATE INDEX IX_FinancialTransactions_Date ON nonprofit.FinancialTransactions(TransactionDate);
CREATE INDEX IX_FinancialTransactions_ProgramID ON nonprofit.FinancialTransactions(ProgramID);

-- =============================================
-- Insert Reference Data
-- =============================================

-- Donor Types
INSERT INTO reference.DonorTypes (DonorTypeName, Description, MinimumAmount, MaximumAmount) VALUES
('Individual', 'Individual donor', 0, 999.99),
('Major Donor', 'High-value individual donor', 1000, 9999.99),
('Corporate', 'Corporate sponsor or donor', 500, NULL),
('Foundation', 'Private or public foundation', 1000, NULL),
('Government', 'Government grants and funding', 5000, NULL),
('Anonymous', 'Anonymous donations', 0, NULL);

-- Program Categories
INSERT INTO reference.ProgramCategories (CategoryName, Description) VALUES
('Education', 'Educational programs and scholarships'),
('Healthcare', 'Health and medical assistance programs'),
('Housing', 'Housing assistance and shelter programs'),
('Food Security', 'Food banks and nutrition programs'),
('Youth Development', 'Programs for children and youth'),
('Senior Services', 'Programs for elderly population'),
('Environmental', 'Environmental conservation programs'),
('Community Development', 'Community building and development'),
('Emergency Relief', 'Disaster relief and emergency assistance'),
('Arts & Culture', 'Arts, culture, and heritage programs');

-- Grant Types
INSERT INTO reference.GrantTypes (GrantTypeName, Description, TypicalDuration, RequiresMatching) VALUES
('Federal Grant', 'Federal government funding', 36, 1),
('State Grant', 'State government funding', 24, 0),
('Foundation Grant', 'Private foundation funding', 12, 0),
('Corporate Grant', 'Corporate social responsibility funding', 12, 0),
('Research Grant', 'Research and development funding', 24, 1),
('Capacity Building', 'Organizational development funding', 18, 0),
('Program Grant', 'Specific program funding', 12, 0),
('Capital Grant', 'Infrastructure and equipment funding', 60, 1);

PRINT 'NonProfit Analytics Database created successfully with comprehensive schema for donor management, program tracking, volunteer coordination, grant management, and financial analytics.';
GO