CREATE DATABASE Insta_Project;
GO

USE Insta_Project;
GO

/* =========================================================
  1.Core Foundation
  Users
  Admins
  Merchants
========================================================= */
   
/* =========================================================
   Users Table
   ======================================================== */
    CREATE TABLE Users (
        UserId INT IDENTITY PRIMARY KEY,

        Name NVARCHAR(200) NOT NULL,
        Email NVARCHAR(200) UNIQUE NOT NULL,
        Phone VARBINARY(256),

        PasswordHash NVARCHAR(510) NOT NULL,

        Gender NVARCHAR(20),
        DateOfBirth DATE,
        Address VARBINARY(256),
        Occupation NVARCHAR(200),
        ProfilePicture NVARCHAR(510),

        Nationality VARBINARY(256),
        AccountNumber VARBINARY(256),
        KYCFilePath VARBINARY(256),
        BiometricsKey VARBINARY(256),

        KYCStatus NVARCHAR(40) NOT NULL DEFAULT 'Pending',

        IsActive BIT NOT NULL DEFAULT 1,
        IsDeleted BIT NULL,
        DeletedAt DATETIME NULL,

        CreatedAt DATETIME2 NOT NULL DEFAULT SYSUTCDATETIME(),

        FailedLoginAttempts INT NOT NULL DEFAULT 0,
        LastLoginAttempt DATETIME NULL,
        IsLocked BIT NOT NULL DEFAULT 0,

        CONSTRAINT CHK_Users_Gender 
            CHECK (Gender IN ('Male','Female','Other') OR Gender IS NULL),

        CONSTRAINT CHK_Users_KYC 
            CHECK (KYCStatus IN ('Pending','Verified','Rejected'))
    );

    /* =========================
   Users Indexes
========================= */


CREATE UNIQUE INDEX IX_Users_Email ON Users(Email);


CREATE INDEX IX_Users_IsActive ON Users(IsActive);


CREATE INDEX IX_Users_LoginAttempts ON Users(FailedLoginAttempts, IsLocked);
/* =========================================================
   Merchants
   ========================================================= */
   CREATE TABLE Merchants (
        MerchantId INT IDENTITY PRIMARY KEY,

        Name NVARCHAR(200) NOT NULL,
        Email NVARCHAR(200) UNIQUE NOT NULL,

        PasswordHash NVARCHAR(510) NOT NULL,

        BusinessName NVARCHAR(300) NOT NULL,

        IsBiometricAllowed BIT NOT NULL DEFAULT 0,

        Status NVARCHAR(40) NOT NULL DEFAULT 'Active',

        CreatedAt DATETIME2 NOT NULL DEFAULT SYSUTCDATETIME(),

        CONSTRAINT CHK_Merchants_Status 
            CHECK (Status IN ('Active','Suspended'))
    );


/* Indexes */
CREATE INDEX IX_Merchants_Email ON Merchants(Email);
CREATE INDEX IX_Merchants_Status ON Merchants(Status);
GO
/* =========================================================
   Admins
   ========================================================= */
    CREATE TABLE Admins (
        AdminId INT IDENTITY PRIMARY KEY,

        Name NVARCHAR(200) NOT NULL,
        Email NVARCHAR(200) UNIQUE NOT NULL,
        PasswordHash NVARCHAR(510) NOT NULL,

        Role NVARCHAR(100) NOT NULL,

        CreatedAt DATETIME2 NOT NULL DEFAULT SYSUTCDATETIME()
    );


CREATE INDEX IX_Admins_Email ON Admins(Email);
GO


/* =========================================================
   2.Wallet System
   Wallets
   MerchantWallets
   LinkedAccounts
========================================================= */

/* =========================================================
   Wallets Table 
   ========================================================= */

CREATE TABLE Wallets (
    WalletId INT IDENTITY PRIMARY KEY,

    UserId INT NOT NULL UNIQUE,

    Balance DECIMAL(18,2) NOT NULL DEFAULT 0,

    Currency NVARCHAR(20) NOT NULL DEFAULT 'USD',

    Status NVARCHAR(40) NOT NULL DEFAULT 'Active',

    CreatedAt DATETIME2 NOT NULL DEFAULT SYSUTCDATETIME(),

    /* =========================
       Constraints
    ========================= */

    CONSTRAINT FK_Wallets_Users 
        FOREIGN KEY (UserId) REFERENCES Users(UserId),

    CONSTRAINT CHK_Wallets_Status 
        CHECK (Status IN ('Active','Blocked','Suspended')),

   
    CONSTRAINT CHK_Wallet_Balance_NonNegative 
        CHECK (Balance >= 0)
);
GO

/* Wallets Indexes */


CREATE UNIQUE INDEX IX_Wallets_UserId 
ON Wallets(UserId);
GO


CREATE INDEX IX_Wallets_Status 
ON Wallets(Status);
GO


CREATE INDEX IX_Wallets_Balance 
ON Wallets(Balance);
GO
/* =========================================================
   MerchantWallets
   ========================================================= */
    CREATE TABLE MerchantWallets (
        WalletId INT IDENTITY PRIMARY KEY,

        MerchantId INT NOT NULL UNIQUE,

        Balance DECIMAL(18,2) NOT NULL DEFAULT 0,

        Currency NVARCHAR(20) NOT NULL DEFAULT 'USD',

        Status NVARCHAR(40) NOT NULL DEFAULT 'Active',

        CreatedAt DATETIME2 NOT NULL DEFAULT SYSUTCDATETIME(),

        CONSTRAINT FK_MerchantWallets_Merchants 
            FOREIGN KEY(MerchantId) REFERENCES Merchants(MerchantId),

        CONSTRAINT CHK_MerchantWallets_Status 
            CHECK (Status IN ('Active','Suspended'))
    );

/* Indexes */
CREATE INDEX IX_MerchantWallets_MerchantId ON MerchantWallets(MerchantId);
CREATE INDEX IX_MerchantWallets_Status ON MerchantWallets(Status);
GO

/* =========================================================
   LinkedAccounts Table
   ========================================================= */
    CREATE TABLE LinkedAccounts (
        LinkedAccountId INT IDENTITY PRIMARY KEY,

        WalletId INT NOT NULL,

        AccountNumber NVARCHAR(100) NOT NULL,
        Type NVARCHAR(100),
        Provider NVARCHAR(100),

        Status NVARCHAR(40) NOT NULL DEFAULT 'Active',

        CreatedAt DATETIME2 NOT NULL DEFAULT SYSUTCDATETIME(),

        /* =========================
           Constraints
        ========================= */

        CONSTRAINT FK_LinkedAccounts_Wallets 
            FOREIGN KEY (WalletId) REFERENCES Wallets(WalletId),

        CONSTRAINT CHK_LinkedAccounts_Status 
            CHECK (Status IN ('Active','Inactive'))
    );

    /* =========================
   LinkedAccounts Indexes
========================= */


CREATE INDEX IX_LinkedAccounts_WalletId ON LinkedAccounts(WalletId);


CREATE INDEX IX_LinkedAccounts_AccountNumber ON LinkedAccounts(AccountNumber);


CREATE INDEX IX_LinkedAccounts_Status ON LinkedAccounts(Status);


/*=========================================================
3.Authentication & Security Layer
MFA
LoginAttempts
LoginLogs
LoginHistory
AuditLogs
UserAuditLog
========================================================= */
/* =========================================================
   MFA
   ========================================================= */
    CREATE TABLE MFA (
        MFAId INT IDENTITY PRIMARY KEY,

        UserId INT NOT NULL,
        Method NVARCHAR(100) NOT NULL,

        IsEnabled BIT NOT NULL DEFAULT 0,

        CreatedAt DATETIME2 NOT NULL DEFAULT SYSUTCDATETIME(),
        UpdatedAt DATETIME2,

        CONSTRAINT FK_MFA_Users 
            FOREIGN KEY(UserId) REFERENCES Users(UserId)
    );

/* Index */
CREATE INDEX IX_MFA_UserId ON MFA(UserId);
GO

/* =========================================================
   LoginLogs
   ========================================================= */
   CREATE TABLE LoginLogs (
        LogId INT IDENTITY PRIMARY KEY,

        UserId INT NOT NULL,

        Status NVARCHAR(40) NOT NULL,
        Method NVARCHAR(100),

        AttemptAt DATETIME2 NOT NULL DEFAULT SYSUTCDATETIME(),

        CONSTRAINT FK_LoginLogs_Users 
            FOREIGN KEY(UserId) REFERENCES Users(UserId),

        CONSTRAINT CHK_LoginLogs_Status 
            CHECK (Status IN ('Success','Failed','Blocked'))
    );

/* Indexes */
CREATE INDEX IX_LoginLogs_UserId ON LoginLogs(UserId);
CREATE INDEX IX_LoginLogs_Status ON LoginLogs(Status);
GO

/* =========================================================
   LoginHistory
   ========================================================= */
    CREATE TABLE LoginHistory (
        LoginId INT IDENTITY PRIMARY KEY,

        UserId INT,

        IPAddress NVARCHAR(100),
        DeviceInfo NVARCHAR(200),

        LoginTime DATETIME2 DEFAULT SYSUTCDATETIME(),

        IsSuccessful BIT,

        CONSTRAINT FK_LoginHistory_Users 
            FOREIGN KEY(UserId) REFERENCES Users(UserId)
    );

/* Index */
CREATE INDEX IX_LoginHistory_UserId ON LoginHistory(UserId);
GO

/* =========================================================
   LoginAttempts
   ========================================================= */
    CREATE TABLE LoginAttempts (
        AttemptId INT IDENTITY PRIMARY KEY,

        UserId INT NULL,

        AttemptTime DATETIME2 NULL,
        IPAddress NVARCHAR(100) NULL,

        IsSuccess BIT NULL,

        CONSTRAINT FK_LoginAttempts_Users 
            FOREIGN KEY(UserId) REFERENCES Users(UserId)
    );

/* Index */
CREATE INDEX IX_LoginAttempts_UserId ON LoginAttempts(UserId);
GO

/* =========================================================
   AuditLogs
   ========================================================= */
    CREATE TABLE AuditLogs (
        AuditId INT IDENTITY PRIMARY KEY,

        UserId INT NOT NULL,

        ActionType NVARCHAR(50) NOT NULL,
        ActionStatus NVARCHAR(50) NOT NULL,

        IPAddress NVARCHAR(50) NOT NULL,

        CreatedAt DATETIME2 NOT NULL DEFAULT SYSUTCDATETIME(),

        CONSTRAINT FK_AuditLogs_Users 
            FOREIGN KEY(UserId) REFERENCES Users(UserId)
    );
/* Indexes */
CREATE INDEX IX_AuditLogs_UserId ON AuditLogs(UserId);
CREATE INDEX IX_AuditLogs_ActionType ON AuditLogs(ActionType);
GO
/*UserAuditLog*/
CREATE TABLE UserAuditLog (
    AuditId INT IDENTITY PRIMARY KEY,
    UserId INT,
    ChangedColumn NVARCHAR(100),
    OldValue NVARCHAR(MAX),
    NewValue NVARCHAR(MAX),
    ChangedBy INT NULL,
    ChangedAt DATETIME DEFAULT GETDATE()
);

/* =========================================================
4.Transactions Core Layer (القلب بتاع النظام)
Transactions
TransactionLogs
Withdrawals
TopUps
 TransactionLimits
 Reversals
  MerchantPayments
========================================================= */
/* =========================================================
   Transactions
   ========================================================= */
CREATE TABLE Transactions (
    TransactionId INT IDENTITY PRIMARY KEY,
    UserId INT NOT NULL,
    WalletId INT NOT NULL,

    Amount DECIMAL(18,2) NOT NULL CHECK (Amount > 0),
    Fee DECIMAL(18,2) NOT NULL DEFAULT 0,

    Currency NVARCHAR(20) NOT NULL DEFAULT 'USD',
    Type NVARCHAR(40) NOT NULL,
    Status NVARCHAR(40) NOT NULL DEFAULT 'Pending',

    ReferenceCode NVARCHAR(200),
    CreatedAt DATETIME2 NOT NULL DEFAULT SYSUTCDATETIME(),

    CONSTRAINT FK_Transactions_Users 
        FOREIGN KEY(UserId) REFERENCES Users(UserId),

    CONSTRAINT FK_Transactions_Wallets 
        FOREIGN KEY(WalletId) REFERENCES Wallets(WalletId),

    CONSTRAINT CHK_Transactions_Type 
        CHECK (Type IN ('TopUp','Withdrawal','P2P','MerchantPayment','TrustedTransfer')),

    CONSTRAINT CHK_Transactions_Status 
        CHECK (Status IN ('Pending','Success','Failed','Blocked','Review'))
);

/* Indexes */
CREATE INDEX IX_Transactions_UserId ON Transactions(UserId);
CREATE INDEX IX_Transactions_WalletId ON Transactions(WalletId);
CREATE INDEX IX_Transactions_Status ON Transactions(Status);
CREATE INDEX IX_Transactions_CreatedAt ON Transactions(CreatedAt);
CREATE INDEX IX_Transactions_Type_Date ON Transactions(Type, CreatedAt DESC);
GO

/* =========================================================
   TransactionLogs
   ========================================================= */

    CREATE TABLE TransactionLogs (
        LogId INT IDENTITY PRIMARY KEY,
        TransactionId INT NOT NULL,
        StatusBefore NVARCHAR(40),
        StatusAfter NVARCHAR(40),
        Action NVARCHAR(200),
        IPAddress NVARCHAR(100),
        CreatedAt DATETIME2 NOT NULL DEFAULT SYSUTCDATETIME(),

        CONSTRAINT FK_TransactionLogs_Transactions 
            FOREIGN KEY(TransactionId) REFERENCES Transactions(TransactionId)
    );


/* Indexes */
CREATE INDEX IX_TransactionLogs_TransactionId ON TransactionLogs(TransactionId);
CREATE INDEX IX_TransactionLogs_CreatedAt ON TransactionLogs(CreatedAt);
GO

/* =========================================================
   Withdrawals
   ========================================================= */

    CREATE TABLE Withdrawals (
        WithdrawalId INT IDENTITY PRIMARY KEY,
        TransactionId INT NOT NULL UNIQUE,

        Status NVARCHAR(40) NOT NULL DEFAULT 'Pending',

        RequestedAt DATETIME2 NOT NULL DEFAULT SYSUTCDATETIME(),
        ProcessedAt DATETIME2 NULL,

        CONSTRAINT FK_Withdrawals_Transactions 
            FOREIGN KEY(TransactionId) REFERENCES Transactions(TransactionId),

        CONSTRAINT CHK_Withdrawals_Status 
            CHECK (Status IN ('Pending','Success','Failed'))
    );

/* Indexes */
CREATE INDEX IX_Withdrawals_Status ON Withdrawals(Status);
GO

/* =========================================================
   TopUps
   ========================================================= */
    CREATE TABLE TopUps (
        TopUpId INT IDENTITY PRIMARY KEY,
        TransactionId INT NOT NULL UNIQUE,

        Provider NVARCHAR(100),
        Source NVARCHAR(100),

        Status NVARCHAR(40) NOT NULL DEFAULT 'Pending',

        CreatedAt DATETIME2 NOT NULL DEFAULT SYSUTCDATETIME(),

        CONSTRAINT FK_TopUps_Transactions 
            FOREIGN KEY(TransactionId) REFERENCES Transactions(TransactionId),

        CONSTRAINT CHK_TopUps_Status 
            CHECK (Status IN ('Pending','Success','Failed'))
    );

/* Indexes */
CREATE INDEX IX_TopUps_Status ON TopUps(Status);
GO
/* =========================================================
   TopUpSources
   ========================================================= */
    CREATE TABLE TopUpSources (
        SourceId INT IDENTITY PRIMARY KEY,

        Provider NVARCHAR(100) NOT NULL,
        Type NVARCHAR(100) NOT NULL,
        Fee DECIMAL(10,2) NOT NULL,

        Description NVARCHAR(200)
    );


/* Index */
CREATE INDEX IX_TopUpSources_Provider ON TopUpSources(Provider);
GO

/* =========================================================
   TransactionLimits
   ========================================================= */
    CREATE TABLE TransactionLimits (
        LimitId INT IDENTITY PRIMARY KEY,
        KYCStatus NVARCHAR(40),
        DailyLimit DECIMAL(18,2)
    );

/* Index */
CREATE INDEX IX_TransactionLimits_KYCStatus ON TransactionLimits(KYCStatus);
GO

/* =========================================================
   Reversals
   ========================================================= */
    CREATE TABLE Reversals (
        ReversalId INT IDENTITY PRIMARY KEY,
        OriginalTransactionId INT,

        Amount DECIMAL(18,2),

        CreatedAt DATETIME2 DEFAULT SYSUTCDATETIME(),

        CONSTRAINT FK_Reversals_Transactions 
            FOREIGN KEY(OriginalTransactionId) REFERENCES Transactions(TransactionId)
    );


/* Index */
CREATE INDEX IX_Reversals_TransactionId ON Reversals(OriginalTransactionId);
GO

/* =========================================================
   MerchantPayments
   ========================================================= */

    CREATE TABLE MerchantPayments (
        MerchantPaymentId INT IDENTITY PRIMARY KEY,

        TransactionId INT NOT NULL UNIQUE,
        MerchantId INT NOT NULL,

        CreatedAt DATETIME2 NOT NULL DEFAULT SYSUTCDATETIME(),

        CONSTRAINT FK_MerchantPayments_Transactions 
            FOREIGN KEY(TransactionId) REFERENCES Transactions(TransactionId),

        CONSTRAINT FK_MerchantPayments_Merchants 
            FOREIGN KEY(MerchantId) REFERENCES Merchants(MerchantId)
    );


/* Indexes */
CREATE INDEX IX_MerchantPayments_MerchantId ON MerchantPayments(MerchantId);
CREATE INDEX IX_MerchantPayments_TransactionId ON MerchantPayments(TransactionId);
GO

/* =========================================================
5.Security Layer
OTPs
UserSessions
Notifications
========================================================= */
   /*UserSessions*/
   CREATE TABLE UserSessions (
        SessionId UNIQUEIDENTIFIER PRIMARY KEY,

        UserId INT NOT NULL,

        RefreshToken NVARCHAR(500) NOT NULL,

        DeviceInfo NVARCHAR(200),

        IPAddress NVARCHAR(100),

        ExpiresAt DATETIME2 NOT NULL,

        IsRevoked BIT NOT NULL DEFAULT 0,

        CreatedAt DATETIME2 NOT NULL DEFAULT SYSUTCDATETIME(),

        CONSTRAINT FK_UserSessions_Users 
            FOREIGN KEY(UserId) REFERENCES Users(UserId)
    );


CREATE INDEX IX_UserSessions_UserId ON UserSessions(UserId);
GO

/*Notifications*/
    CREATE TABLE Notifications (
        NotificationId INT IDENTITY PRIMARY KEY,

        UserId INT NOT NULL,

        Title NVARCHAR(200),
        Message NVARCHAR(500),

        Type NVARCHAR(50), -- Info / Alert / Fraud / Payment

        IsRead BIT NOT NULL DEFAULT 0,

        CreatedAt DATETIME2 NOT NULL DEFAULT SYSUTCDATETIME(),

        CONSTRAINT FK_Notifications_Users 
            FOREIGN KEY(UserId) REFERENCES Users(UserId)
    );

CREATE INDEX IX_Notifications_UserId ON Notifications(UserId);
CREATE INDEX IX_Notifications_IsRead ON Notifications(IsRead);
GO

/*OTPs*/

    CREATE TABLE OTPs (
        OTPId INT IDENTITY PRIMARY KEY,

        UserId INT NOT NULL,

        Code NVARCHAR(10) NOT NULL,

        Purpose NVARCHAR(50) NOT NULL, -- Login / Transfer / ResetPassword

        ExpiryAt DATETIME2 NOT NULL,

        IsUsed BIT NOT NULL DEFAULT 0,

        CreatedAt DATETIME2 NOT NULL DEFAULT SYSUTCDATETIME(),

        CONSTRAINT FK_OTPs_Users 
            FOREIGN KEY(UserId) REFERENCES Users(UserId)
    );


CREATE INDEX IX_OTPs_UserId ON OTPs(UserId);
GO


/* =========================================================
6.Fraud System
FraudRules
FraudChecks
FraudAlerts
FraudRuleActions
FraudLogs
========================================================= */
/* =========================================================
   FraudRules
   ========================================================= */
    CREATE TABLE FraudRules (
        RuleId INT IDENTITY PRIMARY KEY,

        RuleName NVARCHAR(200),
        ConditionExpression NVARCHAR(400),

        RiskType NVARCHAR(100),

        IsActive BIT NOT NULL DEFAULT 1,

        CreatedAt DATETIME2 NOT NULL DEFAULT SYSUTCDATETIME()
    );


CREATE INDEX IX_FraudRules_IsActive ON FraudRules(IsActive);
GO

/* =========================================================
   FraudChecks
   ========================================================= */
    CREATE TABLE FraudChecks (
        FraudCheckId INT IDENTITY PRIMARY KEY,

        TransactionId INT NOT NULL,
        RuleTriggered NVARCHAR(200),

        Status NVARCHAR(40),

        CheckedAt DATETIME2 NOT NULL DEFAULT SYSUTCDATETIME(),

        CONSTRAINT FK_FraudChecks_Transactions 
            FOREIGN KEY(TransactionId) REFERENCES Transactions(TransactionId),

        CONSTRAINT CHK_FraudChecks_Status 
            CHECK (Status IN ('Safe','Suspicious','Fraud'))
    );

CREATE INDEX IX_FraudChecks_TransactionId ON FraudChecks(TransactionId);
GO

/* =========================================================
   FraudAlerts
   ========================================================= */
    CREATE TABLE FraudAlerts (
        AlertId INT IDENTITY PRIMARY KEY,

        TransactionId INT NOT NULL,

        Message NVARCHAR(400),

        Severity NVARCHAR(40),

        CreatedAt DATETIME2 NOT NULL DEFAULT SYSUTCDATETIME(),

        CONSTRAINT FK_FraudAlerts_Transactions 
            FOREIGN KEY(TransactionId) REFERENCES Transactions(TransactionId),

        CONSTRAINT CHK_FraudAlerts_Severity 
            CHECK (Severity IN ('Low','Medium','High','Critical'))
    );


CREATE INDEX IX_FraudAlerts_TransactionId ON FraudAlerts(TransactionId);
GO

/* =========================================================
   FraudRuleActions
   ========================================================= */
    CREATE TABLE FraudRuleActions (
        ActionId INT IDENTITY PRIMARY KEY,

        RuleId INT NOT NULL,

        ActionType NVARCHAR(100) NOT NULL,

        Severity NVARCHAR(40) NOT NULL,

        CreatedAt DATETIME2 NOT NULL DEFAULT SYSUTCDATETIME(),

        CONSTRAINT FK_FraudRuleActions_Rules 
            FOREIGN KEY(RuleId) REFERENCES FraudRules(RuleId),

        CONSTRAINT CHK_FraudRuleActions_Severity 
            CHECK (Severity IN ('Low','Medium','High','Critical'))
    );


CREATE INDEX IX_FraudRuleActions_RuleId ON FraudRuleActions(RuleId);
GO

/* =========================================================
   FraudLogs
   ========================================================= */

    CREATE TABLE FraudLogs (
        FraudLogId INT IDENTITY PRIMARY KEY,

        TransactionId INT NOT NULL,

        ActionTaken NVARCHAR(200) NOT NULL,
        Reason NVARCHAR(400) NOT NULL,

        CreatedAt DATETIME2 NOT NULL DEFAULT SYSUTCDATETIME(),

        CONSTRAINT FK_FraudLogs_Transactions 
            FOREIGN KEY(TransactionId) REFERENCES Transactions(TransactionId)
    );

CREATE INDEX IX_FraudLogs_TransactionId ON FraudLogs(TransactionId);
GO


/* =========================================================
7.Disputes
Disputes
DisputeActions
========================================================= */
/* =========================================================
   Disputes
   ========================================================= */
    CREATE TABLE Disputes (
        DisputeId INT IDENTITY PRIMARY KEY,

        TransactionId INT NOT NULL,

        Reason NVARCHAR(400),

        Status NVARCHAR(40) NOT NULL DEFAULT 'Open',

        CreatedAt DATETIME2 NOT NULL DEFAULT SYSUTCDATETIME(),

        CONSTRAINT FK_Disputes_Transactions 
            FOREIGN KEY(TransactionId) REFERENCES Transactions(TransactionId),

        CONSTRAINT CHK_Disputes_Status 
            CHECK (Status IN ('Open','Closed','Pending'))
    );


CREATE INDEX IX_Disputes_TransactionId ON Disputes(TransactionId);
GO

/* =========================================================
   DisputeActions
   ========================================================= */

    CREATE TABLE DisputeActions (
        ActionId INT IDENTITY PRIMARY KEY,

        DisputeId INT NOT NULL,
        AdminId INT NOT NULL,
        TransactionId INT NOT NULL,

        ActionType NVARCHAR(100) NOT NULL,
        ActionNote NVARCHAR(400) NOT NULL,

        CreatedAt DATETIME2 NOT NULL DEFAULT SYSUTCDATETIME(),

        CONSTRAINT FK_DisputeActions_Disputes 
            FOREIGN KEY(DisputeId) REFERENCES Disputes(DisputeId),

        CONSTRAINT FK_DisputeActions_Admins 
            FOREIGN KEY(AdminId) REFERENCES Admins(AdminId),

        CONSTRAINT FK_DisputeActions_Transactions 
            FOREIGN KEY(TransactionId) REFERENCES Transactions(TransactionId)
    );

CREATE INDEX IX_DisputeActions_DisputeId ON DisputeActions(DisputeId);
CREATE INDEX IX_DisputeActions_AdminId ON DisputeActions(AdminId);
GO

/* =========================================================
8.Identity / Profile Layer
Biometrics + KYC
UserBiometrics
BiometricSessions
KYC
 ========================================================= */
 
/* =========================================================
   KYC
   ========================================================= */
    CREATE TABLE KYC (
        KYCId INT IDENTITY PRIMARY KEY,

        UserId INT NOT NULL UNIQUE,

        FrontImage NVARCHAR(510),
        BackImage NVARCHAR(510),
        SelfieImage NVARCHAR(510),

        Status NVARCHAR(40) NOT NULL DEFAULT 'Pending',

        ReviewedBy INT NULL,

        CreatedAt DATETIME2 NOT NULL DEFAULT SYSUTCDATETIME(),

        CONSTRAINT FK_KYC_Users 
            FOREIGN KEY(UserId) REFERENCES Users(UserId),

        CONSTRAINT CHK_KYC_Status 
            CHECK (Status IN ('Pending','Approved','Rejected'))
    );

/* Index */
CREATE INDEX IX_KYC_Status ON KYC(Status);
GO

/* =========================================================
   UserBiometrics
   ========================================================= */

    CREATE TABLE UserBiometrics (
        UserBiometricId INT IDENTITY PRIMARY KEY,

        UserId INT NOT NULL,
        BiometricKey UNIQUEIDENTIFIER NOT NULL,

        DeviceId NVARCHAR(200) NOT NULL,

        IsActive BIT NOT NULL DEFAULT 1,

        CreatedAt DATETIME2 NOT NULL DEFAULT SYSUTCDATETIME(),

        CONSTRAINT FK_UserBiometrics_Users 
            FOREIGN KEY(UserId) REFERENCES Users(UserId),

        CONSTRAINT UQ_UserBiometrics_Key 
            UNIQUE (BiometricKey)
    );

/* Indexes */
CREATE INDEX IX_UserBiometrics_UserId ON UserBiometrics(UserId);

/* Filtered Index (Advanced 🔥) */
CREATE NONCLUSTERED INDEX IX_UserBiometrics_ActiveKey
ON UserBiometrics (BiometricKey)
WHERE IsActive = 1;
GO

/* =========================================================
   BiometricSessions
   ========================================================= */

    CREATE TABLE BiometricSessions (
        SessionId UNIQUEIDENTIFIER PRIMARY KEY,

        UserId INT NOT NULL,
        MerchantId INT NOT NULL,

        ExpireAt DATETIME2 NOT NULL,

        IsUsed BIT NOT NULL DEFAULT 0,

        CreatedAt DATETIME2 NOT NULL DEFAULT SYSUTCDATETIME(),

        CONSTRAINT FK_BioSessions_User 
            FOREIGN KEY(UserId) REFERENCES Users(UserId),

        CONSTRAINT FK_BioSessions_Merchant 
            FOREIGN KEY(MerchantId) REFERENCES Merchants(MerchantId)
    );


/* Index */
CREATE INDEX IX_BioSessions_UserId ON BiometricSessions(UserId);
GO

/* =========================================================
   BioData
   ========================================================= */
    CREATE TABLE BioData (
        BioId INT IDENTITY PRIMARY KEY,

        UserId INT NOT NULL UNIQUE,

        Nationality NVARCHAR(100),

        CreatedAt DATETIME2 NOT NULL DEFAULT SYSUTCDATETIME(),

        CONSTRAINT FK_BioData_Users 
            FOREIGN KEY(UserId) REFERENCES Users(UserId)
    );


/* Index */
CREATE INDEX IX_BioData_UserId ON BioData(UserId);
GO

/* =========================================================
      9. System Config Layer
      SystemSettings
      Fees
      Reports
========================================================= */
/*SystemSettings*/
    CREATE TABLE SystemSettings (
        SettingId INT IDENTITY PRIMARY KEY,

        SettingKey NVARCHAR(100) UNIQUE NOT NULL,

        SettingValue NVARCHAR(500) NOT NULL,

        Description NVARCHAR(200),

        IsActive BIT NOT NULL DEFAULT 1,

        UpdatedAt DATETIME2 NOT NULL DEFAULT SYSUTCDATETIME()
    );


CREATE INDEX IX_SystemSettings_Key ON SystemSettings(SettingKey);
GO

/* =========================================================
   Fees
   ========================================================= */
    CREATE TABLE Fees (
        FeeId INT IDENTITY PRIMARY KEY,

        OperationType NVARCHAR(100) NOT NULL,

        FeeType NVARCHAR(40) NOT NULL,

        FeeValue DECIMAL(18,2) NOT NULL CHECK (FeeValue >= 0),

        Currency NVARCHAR(20) NOT NULL,

        IsActive BIT NOT NULL DEFAULT 1,

        CreatedAt DATETIME2 NOT NULL DEFAULT SYSUTCDATETIME(),

        CONSTRAINT CHK_Fees_Type 
            CHECK (FeeType IN ('Fixed','Percentage'))
    );

/* Indexes */
CREATE INDEX IX_Fees_OperationType ON Fees(OperationType);
CREATE INDEX IX_Fees_IsActive ON Fees(IsActive);
GO

/* =========================================================
   Reports
   ========================================================= */
    CREATE TABLE Reports (
        ReportId INT IDENTITY PRIMARY KEY,

        GeneratedBy INT NOT NULL,

        FraudRate DECIMAL(5,2),
        LossPrevented DECIMAL(18,2),

        Notes NVARCHAR(400),

        CreatedAt DATETIME2 NOT NULL DEFAULT SYSUTCDATETIME(),

        CONSTRAINT FK_Reports_Admins 
            FOREIGN KEY(GeneratedBy) REFERENCES Admins(AdminId)
    );


CREATE INDEX IX_Reports_GeneratedBy ON Reports(GeneratedBy);
GO


/* =========================================================
   ALTER Columns (Only if table already exists)
   ========================================================= */
IF EXISTS (SELECT 1 FROM sys.tables WHERE name = 'Users')
BEGIN
    -- Phone
    IF EXISTS (SELECT 1 FROM sys.columns 
               WHERE Name = 'Phone' AND Object_ID = Object_ID('Users'))
        ALTER TABLE Users ALTER COLUMN Phone VARBINARY(256);

    -- Address
    IF EXISTS (SELECT 1 FROM sys.columns 
               WHERE Name = 'Address' AND Object_ID = Object_ID('Users'))
        ALTER TABLE Users ALTER COLUMN Address VARBINARY(256);

    -- Nationality
    IF EXISTS (SELECT 1 FROM sys.columns 
               WHERE Name = 'Nationality' AND Object_ID = Object_ID('Users'))
        ALTER TABLE Users ALTER COLUMN Nationality VARBINARY(256);

    -- AccountNumber
    IF EXISTS (SELECT 1 FROM sys.columns 
               WHERE Name = 'AccountNumber' AND Object_ID = Object_ID('Users'))
        ALTER TABLE Users ALTER COLUMN AccountNumber VARBINARY(256);

    -- KYCFilePath
    IF EXISTS (SELECT 1 FROM sys.columns 
               WHERE Name = 'KYCFilePath' AND Object_ID = Object_ID('Users'))
        ALTER TABLE Users ALTER COLUMN KYCFilePath VARBINARY(256);

    -- BiometricsKey
    IF EXISTS (SELECT 1 FROM sys.columns 
               WHERE Name = 'BiometricsKey' AND Object_ID = Object_ID('Users'))
        ALTER TABLE Users ALTER COLUMN BiometricsKey VARBINARY(256);
END
GO

/*TRIGGER*/

/* ========================================================
   1. Users → Create Wallet Automatically
======================================================= */
CREATE TRIGGER TR_Users_AfterInsert
ON Users
AFTER INSERT
AS
BEGIN
    SET NOCOUNT ON;

    INSERT INTO Wallets (UserId, Balance, Currency, Status, CreatedAt)
    SELECT i.UserId, 0, 'USD', 'Active', SYSUTCDATETIME()
    FROM inserted i;
END;
GO




CREATE OR ALTER TRIGGER TRG_Wallets_Balance_Update
ON Wallets
AFTER UPDATE
AS
BEGIN
    SET NOCOUNT ON;
    

    IF UPDATE(Balance)
    BEGIN
        INSERT INTO AuditLogs (UserId, ActionType, ActionStatus, IPAddress, CreatedAt)
        SELECT 
            i.UserId,
            'WalletBalanceUpdate',
            CASE WHEN i.Balance > d.Balance THEN 'Credit' ELSE 'Debit' END,
            'System',
            SYSUTCDATETIME()
        FROM inserted i
        INNER JOIN deleted d ON i.WalletId = d.WalletId
        WHERE ABS(i.Balance - d.Balance) > 0.01; 
    END
END;
GO


CREATE OR ALTER TRIGGER TRG_Wallets_Balance_Protect
ON Wallets
FOR UPDATE
AS
BEGIN
    SET NOCOUNT ON;
    

    IF EXISTS (SELECT 1 FROM inserted WHERE Balance < 0)
    BEGIN
        RAISERROR('Cannot set negative wallet balance', 16, 1);
        ROLLBACK TRANSACTION;
        RETURN;
    END
END;
GO


CREATE OR ALTER TRIGGER TRG_Users_Status_Changes
ON Users
AFTER UPDATE
AS
BEGIN
    SET NOCOUNT ON;
    

    IF UPDATE(IsActive) OR UPDATE(IsLocked) OR UPDATE(KYCStatus)
    BEGIN
        INSERT INTO UserAuditLog (UserId, ChangedColumn, OldValue, NewValue, ChangedBy, ChangedAt)
        SELECT 
            i.UserId,
            CASE 
                WHEN UPDATE(IsActive) THEN 'IsActive'
                WHEN UPDATE(IsLocked) THEN 'IsLocked'
                WHEN UPDATE(KYCStatus) THEN 'KYCStatus'
            END,
            CASE 
                WHEN UPDATE(IsActive) THEN CAST(d.IsActive AS NVARCHAR(10))
                WHEN UPDATE(IsLocked) THEN CAST(d.IsLocked AS NVARCHAR(10))
                WHEN UPDATE(KYCStatus) THEN d.KYCStatus
            END,
            CASE 
                WHEN UPDATE(IsActive) THEN CAST(i.IsActive AS NVARCHAR(10))
                WHEN UPDATE(IsLocked) THEN CAST(i.IsLocked AS NVARCHAR(10))
                WHEN UPDATE(KYCStatus) THEN i.KYCStatus
            END,
            NULL, -- System
            SYSUTCDATETIME()
        FROM inserted i
        INNER JOIN deleted d ON i.UserId = d.UserId
        WHERE (i.IsActive <> d.IsActive OR i.IsLocked <> d.IsLocked OR i.KYCStatus <> d.KYCStatus);
    END
END;
GO


CREATE OR ALTER TRIGGER TRG_LoginAttempts_LockAccount
ON LoginAttempts
AFTER INSERT
AS
BEGIN
    SET NOCOUNT ON;
    
    DECLARE @UserId INT, @FailedAttempts INT, @MaxAttempts INT = 5;
    

    SELECT @UserId = i.UserId, @FailedAttempts = COUNT(*)
    FROM inserted i
    INNER JOIN LoginAttempts la ON la.UserId = i.UserId 
    WHERE la.IsSuccess = 0 
    AND la.AttemptTime > DATEADD(HOUR, -1, SYSUTCDATETIME())
    GROUP BY i.UserId
    HAVING COUNT(*) >= @MaxAttempts;
    

    IF @UserId IS NOT NULL AND @FailedAttempts >= @MaxAttempts
    BEGIN
        UPDATE Users 
        SET IsLocked = 1, 
            LastLoginAttempt = SYSUTCDATETIME()
        WHERE UserId = @UserId;
        
   
        INSERT INTO Notifications (UserId, Title, Message, Type, CreatedAt)
        VALUES (@UserId, 'حسابك تم قفله', 'تم قفل حسابك بسبب محاولات دخول كتيرة. اتصل بالدعم.', 'Alert', SYSUTCDATETIME());
    END
END;
GO


CREATE OR ALTER TRIGGER TRG_Update_FailedLoginAttempts
ON LoginAttempts
AFTER INSERT
AS
BEGIN
    SET NOCOUNT ON;
    
    UPDATE u
    SET FailedLoginAttempts = (
        SELECT COUNT(*) 
        FROM LoginAttempts la 
        WHERE la.UserId = u.UserId 
        AND la.IsSuccess = 0 
        AND la.AttemptTime > DATEADD(HOUR, -24, SYSUTCDATETIME())
    ),
    LastLoginAttempt = SYSUTCDATETIME()
    FROM Users u
    INNER JOIN inserted i ON u.UserId = i.UserId
    WHERE i.IsSuccess = 0;
END;
GO


CREATE OR ALTER TRIGGER TRG_Transactions_Prevent_Locked
ON Transactions
FOR INSERT
AS
BEGIN
    SET NOCOUNT ON;
    
    IF EXISTS (
        SELECT 1 FROM inserted i
        INNER JOIN Users u ON i.UserId = u.UserId
        WHERE u.IsLocked = 1 OR u.IsActive = 0
    )
    BEGIN
        RAISERROR('Cannot process transactions for locked or inactive accounts', 16, 1);
        ROLLBACK TRANSACTION;
    END
END;
GO

CREATE OR ALTER TRIGGER TRG_Transactions_Update_Wallet
ON Transactions
AFTER UPDATE
AS
BEGIN
    SET NOCOUNT ON;
    
    IF UPDATE(Status)
    BEGIN
        UPDATE w
        SET Balance = w.Balance + 
            CASE 
                WHEN i.Type IN ('TopUp','P2P','TrustedTransfer') THEN i.Amount - i.Fee
                WHEN i.Type IN ('Withdrawal','MerchantPayment') THEN -(i.Amount + i.Fee)
                ELSE 0
            END
        FROM Wallets w
        INNER JOIN inserted i ON w.WalletId = i.WalletId
        INNER JOIN deleted d ON i.TransactionId = d.TransactionId
        WHERE i.Status = 'Success' AND d.Status <> 'Success';

        INSERT INTO TransactionLogs (TransactionId, StatusBefore, StatusAfter, Action, CreatedAt)
        SELECT 
            i.TransactionId, d.Status, i.Status, 
            'Balance Updated - ' + i.Type, SYSUTCDATETIME()
        FROM inserted i
        INNER JOIN deleted d ON i.TransactionId = d.TransactionId
        WHERE i.Status = 'Success' AND d.Status <> 'Success';
    END
END;
GO

CREATE OR ALTER TRIGGER TRG_KYC_Update_UserStatus
ON KYC
AFTER UPDATE
AS
BEGIN
    SET NOCOUNT ON;
    
    IF UPDATE(Status)
    BEGIN
        UPDATE u
        SET KYCStatus = i.Status
        FROM Users u
        INNER JOIN inserted i ON u.UserId = i.UserId
        INNER JOIN deleted d ON i.KYCId = d.KYCId
        WHERE i.Status <> d.Status;
    END
END;
GO

CREATE OR ALTER TRIGGER TRG_Sessions_Cleanup
ON UserSessions
AFTER INSERT
AS
BEGIN
    SET NOCOUNT ON;
    
    
    UPDATE us
    SET IsRevoked = 1
    FROM UserSessions us
    WHERE us.ExpiresAt < SYSUTCDATETIME()
    AND us.IsRevoked = 0;
END;
GO


CREATE OR ALTER TRIGGER TRG_OTP_Prevent_Reuse
ON OTPs
FOR UPDATE
AS
BEGIN
    SET NOCOUNT ON;
    
    IF UPDATE(IsUsed)
    BEGIN
        IF EXISTS (
            SELECT 1 FROM inserted i
            WHERE i.IsUsed = 1 AND DATEDIFF(MINUTE, i.CreatedAt, SYSUTCDATETIME()) > 5
        )
        BEGIN
            RAISERROR('OTP expired or already used', 16, 1);
            ROLLBACK TRANSACTION;
        END
    END
END;
GO


CREATE OR ALTER TRIGGER TRG_MerchantPayments_UpdateBalance
ON MerchantPayments
AFTER INSERT
AS
BEGIN
    SET NOCOUNT ON;
    
    
    UPDATE mw
    SET Balance = mw.Balance + t.Amount
    FROM MerchantWallets mw
    INNER JOIN inserted i ON i.MerchantId = mw.MerchantId  
    INNER JOIN Transactions t ON t.TransactionId = i.TransactionId  
    WHERE t.Status = 'Success';
END;
GO

CREATE OR ALTER TRIGGER TRG_Transactions_FraudCheck
ON Transactions
AFTER INSERT
AS
BEGIN
    SET NOCOUNT ON;
    
    INSERT INTO FraudChecks (TransactionId, RuleTriggered, Status, CheckedAt)
    SELECT 
        i.TransactionId,
        'HighValueTransaction',
        CASE WHEN i.Amount > 1000 THEN 'Suspicious' ELSE 'Safe' END,
        SYSUTCDATETIME()
    FROM inserted i
    INNER JOIN Users u ON i.UserId = u.UserId
    WHERE i.Amount > 1000 OR u.FailedLoginAttempts > 3;
END;
GO


CREATE OR ALTER TRIGGER TRG_OTP_Cleanup
ON OTPs
AFTER INSERT
AS
BEGIN
    SET NOCOUNT ON;
    
    DELETE FROM OTPs 
    WHERE ExpiryAt < SYSUTCDATETIME() AND IsUsed = 0;
END;
GO

CREATE OR ALTER TRIGGER TRG_Disputes_Notify
ON Disputes
AFTER INSERT
AS
BEGIN
    SET NOCOUNT ON;
    
    INSERT INTO Notifications (UserId, Title, Message, Type, CreatedAt)
    SELECT 
        t.UserId,
        'شكوى جديدة',
        'تم فتح شكوى على معاملتك #' + CAST(i.DisputeId AS NVARCHAR(20)),
        'Alert',
        SYSUTCDATETIME()
    FROM inserted i
    INNER JOIN Transactions t ON i.TransactionId = t.TransactionId;
END;
GO

CREATE OR ALTER TRIGGER TRG_Reports_UpdateStats
ON FraudAlerts
AFTER INSERT
AS
BEGIN
    SET NOCOUNT ON;
    
    UPDATE r
    SET FraudRate = (
        SELECT COUNT(*) * 100.0 / (SELECT COUNT(*) FROM Transactions WHERE CreatedAt >= DATEADD(DAY, -7, SYSUTCDATETIME()))
        FROM FraudAlerts fa
        WHERE fa.CreatedAt >= DATEADD(DAY, -7, SYSUTCDATETIME())
    )
    FROM Reports r
    WHERE r.ReportId = (SELECT MAX(ReportId) FROM Reports);
END;
GO




CREATE INDEX IX_Transactions_User_Date ON Transactions(UserId, CreatedAt) INCLUDE (Amount, Status);
CREATE INDEX IX_LoginLogs_Date_Status ON LoginLogs(AttemptAt DESC, Status);
CREATE INDEX IX_Notifications_User_Read ON Notifications(UserId, IsRead DESC);

CREATE INDEX IX_Users_KYC_Active ON Users(KYCStatus, IsActive) INCLUDE (UserId, Name, Email);
GO

/*STORED_PROCEDUER*/
/* =========================================================
   1. AUTHENTICATION PROCEDURES
========================================================= */
CREATE OR ALTER PROCEDURE SP_Users_Register
    @Name NVARCHAR(200),
    @Email NVARCHAR(200),
    @PasswordHash NVARCHAR(510),
    @Phone NVARCHAR(100) = NULL 
AS
BEGIN
    SET NOCOUNT ON;
    BEGIN TRY
        BEGIN TRANSACTION;
        
        DECLARE @EncryptedPhone VARBINARY(256);
        IF @Phone IS NOT NULL
            SET @EncryptedPhone = COMPRESS(@Phone);  
        
        INSERT INTO Users (Name, Email, PasswordHash, Phone)
        VALUES (@Name, @Email, @PasswordHash, @EncryptedPhone);
        
        DECLARE @UserId INT = @@IDENTITY;
        
        INSERT INTO Wallets (UserId) VALUES (@UserId);
        
        EXEC SP_OTPs_Generate @UserId, 'EmailVerification';
        
        COMMIT TRANSACTION;
        SELECT @UserId AS UserId, 'UserCreated' AS Status;
    END TRY
    BEGIN CATCH
        IF @@TRANCOUNT > 0 ROLLBACK TRANSACTION;
        THROW;
    END CATCH
END;
GO

CREATE OR ALTER PROCEDURE SP_Users_Login
    @Email NVARCHAR(200),
    @PasswordHash NVARCHAR(510)
AS
BEGIN
    SET NOCOUNT ON;
    
    DECLARE @UserId INT, @IsLocked BIT, @FailedAttempts INT;
    
    SELECT @UserId = UserId, @IsLocked = IsLocked, @FailedAttempts = FailedLoginAttempts
    FROM Users WHERE Email = @Email;
    
    IF @UserId IS NULL
    BEGIN
        INSERT INTO LoginAttempts (AttemptTime, IsSuccess) VALUES (SYSUTCDATETIME(), 0);
        RAISERROR('Invalid credentials', 16, 1);
        RETURN;
    END
    
    IF @IsLocked = 1
    BEGIN
        RAISERROR('Account is locked', 16, 1);
        RETURN;
    END
    
    IF EXISTS (SELECT 1 FROM Users WHERE UserId = @UserId AND PasswordHash = @PasswordHash)
    BEGIN
        UPDATE Users SET FailedLoginAttempts = 0, LastLoginAttempt = SYSUTCDATETIME() 
        WHERE UserId = @UserId;
        
        INSERT INTO LoginLogs (UserId, Status, Method, AttemptAt) 
        VALUES (@UserId, 'Success', 'EmailPassword', SYSUTCDATETIME());
        
        INSERT INTO LoginHistory (UserId, LoginTime, IsSuccessful) 
        VALUES (@UserId, SYSUTCDATETIME(), 1);
        
        SELECT UserId, Name, Email, KYCStatus, IsActive FROM Users WHERE UserId = @UserId;
    END
    ELSE
    BEGIN
        UPDATE Users 
        SET FailedLoginAttempts = FailedLoginAttempts + 1, 
            LastLoginAttempt = SYSUTCDATETIME()
        WHERE UserId = @UserId;
        
        INSERT INTO LoginAttempts (UserId, AttemptTime, IsSuccess) 
        VALUES (@UserId, SYSUTCDATETIME(), 0);
        
        INSERT INTO LoginHistory (UserId, LoginTime, IsSuccessful) 
        VALUES (@UserId, SYSUTCDATETIME(), 0);
        
        RAISERROR('Invalid credentials', 16, 1);
    END
END;
GO

CREATE OR ALTER PROCEDURE SP_Sessions_Create
    @UserId INT,
    @RefreshToken NVARCHAR(500),
    @DeviceInfo NVARCHAR(200) = NULL,
    @IPAddress NVARCHAR(100) = NULL,
    @ExpiresInHours INT = 24
AS
BEGIN
    SET NOCOUNT ON;
    
    IF NOT EXISTS (SELECT 1 FROM Users WHERE UserId = @UserId AND IsActive = 1 AND IsLocked = 0)
    BEGIN
        RAISERROR('Invalid user', 16, 1);
        RETURN;
    END
    
    DECLARE @SessionId UNIQUEIDENTIFIER = NEWID();
    DECLARE @ExpiresAt DATETIME2 = DATEADD(HOUR, @ExpiresInHours, SYSUTCDATETIME());
    
    INSERT INTO UserSessions (SessionId, UserId, RefreshToken, DeviceInfo, IPAddress, ExpiresAt, CreatedAt)
    VALUES (@SessionId, @UserId, @RefreshToken, @DeviceInfo, @IPAddress, @ExpiresAt, SYSUTCDATETIME());
    
    SELECT @SessionId AS SessionId, @ExpiresAt AS ExpiresAt;
END;
GO

/* =========================================================
   2. WALLET & TRANSACTIONS
========================================================= */

CREATE OR ALTER PROCEDURE SP_Wallets_TopUp
    @UserId INT,
    @Amount DECIMAL(18,2),
    @Provider NVARCHAR(100)
AS
BEGIN
    SET NOCOUNT ON;
    BEGIN TRY
        BEGIN TRANSACTION;
        
        DECLARE @WalletId INT, @TransactionId INT;
        
        SELECT @WalletId = WalletId FROM Wallets WHERE UserId = @UserId;
        
        IF @WalletId IS NULL
        BEGIN
            RAISERROR('Wallet not found', 16, 1);
            RETURN;
        END
        
        INSERT INTO Transactions (UserId, WalletId, Amount, Currency, Type, Status)
        VALUES (@UserId, @WalletId, @Amount, 'USD', 'TopUp', 'Pending');
        SET @TransactionId = @@IDENTITY;
        
        INSERT INTO TopUps (TransactionId, Provider, Source, Status)
        VALUES (@TransactionId, @Provider, 'Card', 'Pending');
        
        COMMIT TRANSACTION;
        SELECT @TransactionId AS TransactionId;
    END TRY
    BEGIN CATCH
        ROLLBACK TRANSACTION;
        THROW;
    END CATCH
END;
GO

CREATE OR ALTER PROCEDURE SP_Transactions_ConfirmTopUp
    @TransactionId INT
AS
BEGIN
    SET NOCOUNT ON;
    
    UPDATE t SET Status = 'Success'
    FROM Transactions t WHERE t.TransactionId = @TransactionId;
    
    UPDATE tu SET Status = 'Success' 
    FROM TopUps tu WHERE tu.TransactionId = @TransactionId;
END;
GO

CREATE OR ALTER PROCEDURE SP_Wallets_Withdraw
    @UserId INT,
    @Amount DECIMAL(18,2),
    @LinkedAccountId INT
AS
BEGIN
    SET NOCOUNT ON;
    DECLARE @WalletId INT, @CurrentBalance DECIMAL(18,2);
    
    SELECT @WalletId = w.WalletId, @CurrentBalance = w.Balance
    FROM Wallets w WHERE w.UserId = @UserId;
    
    IF @CurrentBalance < @Amount
    BEGIN
        RAISERROR('Insufficient balance', 16, 1);
        RETURN;
    END
    
    INSERT INTO Transactions (UserId, WalletId, Amount, Currency, Type, Status)
    VALUES (@UserId, @WalletId, @Amount, 'USD', 'Withdrawal', 'Pending');
    
    DECLARE @TransactionId INT = @@IDENTITY;
    INSERT INTO Withdrawals (TransactionId, Status) VALUES (@TransactionId, 'Pending');
END;
GO

/* =========================================================
   3. MERCHANT OPERATIONS
========================================================= */

CREATE OR ALTER PROCEDURE SP_Merchants_Register
    @Name NVARCHAR(200),
    @Email NVARCHAR(200),
    @PasswordHash NVARCHAR(510),
    @BusinessName NVARCHAR(300)
AS
BEGIN
    INSERT INTO Merchants (Name, Email, PasswordHash, BusinessName)
    VALUES (@Name, @Email, @PasswordHash, @BusinessName);
    
    DECLARE @MerchantId INT = @@IDENTITY;
    INSERT INTO MerchantWallets (MerchantId) VALUES (@MerchantId);
    
    SELECT @MerchantId AS MerchantId;
END;
GO

CREATE OR ALTER PROCEDURE SP_MerchantPayments_Process
    @TransactionId INT,
    @MerchantId INT
AS
BEGIN
    SET NOCOUNT ON;
    
    IF EXISTS (SELECT 1 FROM Transactions WHERE TransactionId = @TransactionId AND Status = 'Success')
    BEGIN
        INSERT INTO MerchantPayments (TransactionId, MerchantId)
        VALUES (@TransactionId, @MerchantId);
    END
    ELSE
    BEGIN
        RAISERROR('Transaction not confirmed', 16, 1);
    END
END;
GO

/* =========================================================
   4. SECURITY & OTP
========================================================= */

CREATE OR ALTER PROCEDURE SP_OTPs_Generate
    @UserId INT,
    @Purpose NVARCHAR(50),
    @ExpiryMinutes INT = 5
AS
BEGIN
    DECLARE @Code NVARCHAR(10) = FORMAT(RAND() * 1000000, '000000');
    DECLARE @ExpiryAt DATETIME2 = DATEADD(MINUTE, @ExpiryMinutes, SYSUTCDATETIME());
    
    INSERT INTO OTPs (UserId, Code, Purpose, ExpiryAt)
    VALUES (@UserId, @Code, @Purpose, @ExpiryAt);
    
    SELECT @Code AS OTP;
END;
GO

CREATE OR ALTER PROCEDURE SP_OTPs_Validate
    @UserId INT,
    @Code NVARCHAR(10),
    @Purpose NVARCHAR(50)
AS
BEGIN
    IF EXISTS (
        SELECT 1 FROM OTPs 
        WHERE UserId = @UserId AND Code = @Code AND Purpose = @Purpose 
        AND ExpiryAt > SYSUTCDATETIME() AND IsUsed = 0
    )
    BEGIN
        UPDATE OTPs SET IsUsed = 1 
        WHERE UserId = @UserId AND Code = @Code AND Purpose = @Purpose;
        SELECT 1 AS IsValid;
    END
    ELSE
    BEGIN
        SELECT 0 AS IsValid;
    END
END;
GO

/* =========================================================
   5. KYC & ADMIN
========================================================= */

CREATE OR ALTER PROCEDURE SP_KYC_Submit
    @UserId INT,
    @FrontImage NVARCHAR(510),
    @BackImage NVARCHAR(510),
    @SelfieImage NVARCHAR(510)
AS
BEGIN
    INSERT INTO KYC (UserId, FrontImage, BackImage, SelfieImage)
    VALUES (@UserId, @FrontImage, @BackImage, @SelfieImage);
END;
GO

CREATE OR ALTER PROCEDURE SP_KYC_Review
    @KYCId INT,
    @AdminId INT,
    @Status NVARCHAR(40),  -- Approved/Rejected
    @Notes NVARCHAR(400) = NULL
AS
BEGIN
    UPDATE KYC 
    SET Status = @Status, ReviewedBy = @AdminId
    WHERE KYCId = @KYCId;
END;
GO

/* =========================================================
   6. REPORTS & DASHBOARD
========================================================= */

CREATE OR ALTER PROCEDURE SP_Reports_Transactions
    @UserId INT = NULL,
    @DateFrom DATETIME2 = NULL,
    @DateTo DATETIME2 = NULL,
    @Status NVARCHAR(40) = NULL
AS
BEGIN
    SELECT 
        t.TransactionId, t.Amount, t.Type, t.Status, t.CreatedAt,
        u.Name, w.Balance
    FROM Transactions t
    INNER JOIN Users u ON t.UserId = u.UserId
    INNER JOIN Wallets w ON t.WalletId = w.WalletId
    WHERE (@UserId IS NULL OR t.UserId = @UserId)
    AND (@DateFrom IS NULL OR t.CreatedAt >= @DateFrom)
    AND (@DateTo IS NULL OR t.CreatedAt <= @DateTo)
    AND (@Status IS NULL OR t.Status = @Status)
    ORDER BY t.CreatedAt DESC;
END;
GO


CREATE OR ALTER PROCEDURE SP_Reports_Dashboard
AS
BEGIN
    SELECT 
        (SELECT COUNT(*) FROM Users) AS TotalUsers,
        (SELECT COUNT(*) FROM Merchants) AS TotalMerchants,
        (SELECT SUM(Balance) FROM Wallets) AS TotalWalletBalance,
        (SELECT COUNT(*) FROM Transactions WHERE Status = 'Success') AS TotalTransactions,
        (SELECT COUNT(*) FROM FraudAlerts WHERE CreatedAt >= DATEADD(DAY, -7, SYSUTCDATETIME())) AS RecentFraudAlerts;
END;
GO


CREATE OR ALTER PROCEDURE SP_Admin_LockedUsers
AS
BEGIN
    SELECT u.UserId, u.Name, u.Email, u.FailedLoginAttempts, u.LastLoginAttempt
    FROM Users u
    WHERE u.IsLocked = 1 OR u.FailedLoginAttempts >= 3
    ORDER BY u.FailedLoginAttempts DESC;
END;
GO



--VIEWS AND FUNCTIONS
CREATE VIEW VW_UsersWithWallets AS
SELECT 
    u.UserId, u.Name, u.Email, u.KYCStatus, u.IsLocked,
    w.Balance, w.Status AS WalletStatus
FROM Users u
LEFT JOIN Wallets w ON u.UserId = w.UserId
WHERE u.IsDeleted = 0;

CREATE VIEW VW_TodayTransactions AS
SELECT 
    t.*, u.Name AS UserName, m.BusinessName
FROM Transactions t
LEFT JOIN Users u ON t.UserId = u.UserId
LEFT JOIN MerchantPayments mp ON t.TransactionId = mp.TransactionId
LEFT JOIN Merchants m ON mp.MerchantId = m.MerchantId
WHERE CAST(t.CreatedAt AS DATE) = CAST(SYSUTCDATETIME() AS DATE);

CREATE VIEW VW_DashboardStats AS
SELECT 
    (SELECT COUNT(*) FROM Users) AS TotalUsers,
    (SELECT COUNT(*) FROM Merchants) AS TotalMerchants,
    (SELECT SUM(Balance) FROM Wallets) AS TotalBalance,
    (SELECT COUNT(*) FROM Transactions WHERE Status = 'Success' 
     AND CreatedAt >= DATEADD(DAY, -30, SYSUTCDATETIME())) AS MonthlyTransactions;
GO


CREATE FUNCTION FN_EncryptData(@Data NVARCHAR(4000))
RETURNS VARBINARY(8000)
AS
BEGIN
    RETURN COMPRESS(@Data);
END;
GO


CREATE FUNCTION FN_DecryptData(@EncryptedData VARBINARY(8000))
RETURNS NVARCHAR(4000)
AS
BEGIN
    RETURN DECOMPRESS(@EncryptedData);
END;
GO



CREATE OR ALTER TRIGGER TRG_OTP_AutoCleanup
ON OTPs
AFTER INSERT
AS
BEGIN
    SET NOCOUNT ON;
    
    DELETE TOP (10000) FROM OTPs 
    WHERE ExpiryAt < SYSUTCDATETIME() AND IsUsed = 0;
END;
GO


CREATE OR ALTER TRIGGER TRG_Sessions_AutoCleanup
ON UserSessions
AFTER INSERT
AS
BEGIN
    SET NOCOUNT ON;
    

    DELETE TOP (5000) FROM UserSessions 
    WHERE ExpiresAt < SYSUTCDATETIME() AND IsRevoked = 0;
END;
GO


CREATE OR ALTER PROCEDURE SP_System_Cleanup
AS
BEGIN
    SET NOCOUNT ON;
    
    DECLARE @DeletedOTPs INT = 0, @DeletedSessions INT = 0;
    
 
    DELETE TOP (50000) FROM OTPs 
    WHERE ExpiryAt < DATEADD(DAY, -1, SYSUTCDATETIME());
    SET @DeletedOTPs = @@ROWCOUNT;
    
  
    DELETE TOP (10000) FROM UserSessions 
    WHERE ExpiresAt < SYSUTCDATETIME();
    SET @DeletedSessions = @@ROWCOUNT;
    
   
    DELETE TOP (100000) FROM LoginLogs 
    WHERE AttemptAt < DATEADD(DAY, -30, SYSUTCDATETIME());
    
    SELECT 
        @DeletedOTPs AS 'OTPs Deleted',
        @DeletedSessions AS 'Sessions Deleted',
        'Cleanup Complete' AS Status;
END;
GO


CREATE OR ALTER PROCEDURE SP_System_Maintenance
AS
BEGIN

    EXEC SP_System_Cleanup;
    

    EXEC SP_Reports_Dashboard;
    
 
    INSERT INTO FraudChecks (TransactionId, Status, CheckedAt)
    SELECT TOP 100 t.TransactionId, 'Safe', SYSUTCDATETIME()
    FROM Transactions t
    WHERE NOT EXISTS (SELECT 1 FROM FraudChecks fc WHERE fc.TransactionId = t.TransactionId);
    
    PRINT '✅ Maintenance Complete!';
END;
GO




/*6. الـ API Endpoints Procedures (للـ Backend)*/
-- API: Get User Profile
CREATE PROCEDURE API_GetUserProfile
    @UserId INT
AS
BEGIN
    SELECT 
        u.Name, u.Email, u.KYCStatus, u.IsActive,
        w.Balance,
        (SELECT COUNT(*) FROM Transactions t WHERE t.UserId = u.UserId AND t.Status = 'Success') AS TotalTransactions
    FROM Users u
    LEFT JOIN Wallets w ON u.UserId = w.UserId
    WHERE u.UserId = @UserId;
END;
GO



/* =========================================================
   جدول الأشخاص الموثوقين
========================================================= */

CREATE TABLE TrustedContacts (
    TrustedId INT IDENTITY PRIMARY KEY,
    
    UserId INT NOT NULL,           
    TrustedUserId INT NOT NULL,   
    
    NickName NVARCHAR(100),       
    TrustedPhone NVARCHAR(20),     
    
    LimitDaily DECIMAL(18,2) NOT NULL DEFAULT 5000 CHECK (LimitDaily >= 0),
    LimitTotal DECIMAL(18,2) NOT NULL DEFAULT 25000 CHECK (LimitTotal >= 0),
    
    IsActive BIT NOT NULL DEFAULT 1,
    CreatedAt DATETIME2 DEFAULT SYSUTCDATETIME(),
    UpdatedAt DATETIME2 DEFAULT SYSUTCDATETIME(),
    
    CONSTRAINT FK_TrustedContacts_User 
        FOREIGN KEY(UserId) REFERENCES Users(UserId),
    CONSTRAINT FK_TrustedContacts_TrustedUser 
        FOREIGN KEY(TrustedUserId) REFERENCES Users(UserId),
    
    CONSTRAINT UQ_TrustedContact UNIQUE(UserId, TrustedUserId),
    
    CONSTRAINT CHK_TrustedPhone CHECK (TrustedPhone LIKE '[0-1][0-9][0-9][0-9][0-9][0-9][0-9][0-9][0-9][0-9][0-9]' OR TrustedPhone IS NULL)
);
GO


/* جدول معاملات التحويلات للموثوقين */

CREATE TABLE TrustedTransfers (
    TransferId INT IDENTITY PRIMARY KEY,
    
    SenderId INT NOT NULL,
    ReceiverId INT NOT NULL,
    
    Amount DECIMAL(18,2) NOT NULL CHECK (Amount > 0),
    Fee DECIMAL(18,2) NOT NULL DEFAULT 0 CHECK (Fee >= 0),
    
    Status NVARCHAR(40) NOT NULL DEFAULT 'Pending',
    ReferenceCode NVARCHAR(50),
    
    TrustedContactId INT NULL,
    CreatedAt DATETIME2 DEFAULT SYSUTCDATETIME(),
    ProcessedAt DATETIME2 NULL,
    
    CONSTRAINT FK_TrustedTransfers_Sender 
        FOREIGN KEY(SenderId) REFERENCES Users(UserId),
    CONSTRAINT FK_TrustedTransfers_Receiver 
        FOREIGN KEY(ReceiverId) REFERENCES Users(UserId),
    CONSTRAINT FK_TrustedTransfers_Contact 
        FOREIGN KEY(TrustedContactId) REFERENCES TrustedContacts(TrustedId),
    
    CONSTRAINT CHK_TrustedTransfer_Status 
        CHECK (Status IN ('Pending','Success','Failed','Cancelled'))
);
GO

/* Indexes */
CREATE INDEX IX_TrustedContacts_User ON TrustedContacts(UserId) INCLUDE (TrustedUserId, IsActive);
CREATE INDEX IX_TrustedContacts_TrustedUser ON TrustedContacts(TrustedUserId);
CREATE INDEX IX_TrustedTransfers_Sender ON TrustedTransfers(SenderId) INCLUDE (Status, Amount);
CREATE INDEX IX_TrustedTransfers_Date ON TrustedTransfers(CreatedAt DESC) INCLUDE (Status);
CREATE INDEX IX_TrustedTransfers_Status_Date ON TrustedTransfers(Status, CreatedAt DESC);
GO

USE Insta_Testing;
GO

/* =========================================================
   SP_TrustedContacts_List 
========================================================= */
CREATE OR ALTER PROCEDURE SP_TrustedContacts_List
    @UserId INT
AS
BEGIN
    SET NOCOUNT ON;
    
    SELECT 
        tc.TrustedId, 
        tc.NickName, 
        tc.TrustedPhone,
        tu.Name AS TrustedName, 
        tu.Email AS TrustedEmail,
        tu.Phone,
        tc.LimitDaily, 
        tc.LimitTotal,
        tc.IsActive,
        
        ISNULL(tc_total.TotalTransferred, 0) AS TotalTransferred,
        ISNULL(tc_daily.TodayUsed, 0) AS TodayUsed,
        
        CASE 
            WHEN tc.LimitDaily IS NULL THEN NULL
            WHEN (tc.LimitDaily - ISNULL(tc_daily.TodayUsed, 0)) < 0 THEN 0
            ELSE (tc.LimitDaily - ISNULL(tc_daily.TodayUsed, 0))
        END AS DailyRemaining,
        
        CASE 
            WHEN tc.LimitTotal IS NULL THEN NULL
            WHEN (tc.LimitTotal - ISNULL(tc_total.TotalTransferred, 0)) < 0 THEN 0
            ELSE (tc.LimitTotal - ISNULL(tc_total.TotalTransferred, 0))
        END AS TotalRemaining
        
    FROM TrustedContacts tc
    INNER JOIN Users tu ON tc.TrustedUserId = tu.UserId
    OUTER APPLY (
        SELECT SUM(Amount) AS TotalTransferred
        FROM TrustedTransfers tt 
        WHERE tt.TrustedContactId = tc.TrustedId AND tt.Status = 'Success'
    ) tc_total
    OUTER APPLY (
        SELECT SUM(Amount) AS TodayUsed
        FROM TrustedTransfers ttd 
        WHERE ttd.SenderId = @UserId 
          AND ttd.ReceiverId = tc.TrustedUserId 
          AND CAST(ttd.CreatedAt AS DATE) = CAST(GETDATE() AS DATE)
          AND ttd.Status = 'Success'
    ) tc_daily
    WHERE tc.UserId = @UserId AND tc.IsActive = 1
    ORDER BY tc.CreatedAt DESC;
END;
GO

/* =========================================================
   SP_TrustedContacts_Add 
========================================================= */
CREATE OR ALTER PROCEDURE SP_TrustedContacts_Add
    @UserId INT,
    @TrustedUserId INT,
    @NickName NVARCHAR(100),
    @TrustedPhone NVARCHAR(20)
AS
BEGIN
    SET NOCOUNT ON;
    
    IF @UserId = @TrustedUserId
    BEGIN
        RAISERROR('Cannot add yourself as trusted contact', 16, 1);
        RETURN;
    END
    
    IF EXISTS(SELECT 1 FROM TrustedContacts WHERE UserId = @UserId AND TrustedUserId = @TrustedUserId)
    BEGIN
        RAISERROR('Trusted contact already exists', 16, 1);
        RETURN;
    END
    
    INSERT INTO TrustedContacts (UserId, TrustedUserId, NickName, TrustedPhone)
    VALUES (@UserId, @TrustedUserId, @NickName, @TrustedPhone);
    
    SELECT @@IDENTITY AS TrustedId, 'Added' AS Status;
END;
GO

/* =========================================================
   SP_TrustedTransfers_Send 
========================================================= */
CREATE OR ALTER PROCEDURE SP_TrustedTransfers_Send
    @SenderId INT,
    @ReceiverId INT,
    @Amount DECIMAL(18,2),
    @TrustedContactId INT = NULL
AS
BEGIN
    SET NOCOUNT ON;
    DECLARE @Fee DECIMAL(18,2) = 1.00;
    DECLARE @ReferenceCode NVARCHAR(50);
    DECLARE @TodayUsed DECIMAL(18,2), @LimitDaily DECIMAL(18,2);
    
    BEGIN TRY
        BEGIN TRANSACTION;
        
   
        SET @ReferenceCode = 'TR-' + FORMAT(GETDATE(), 'yyyyMMdd') + '-' + 
                            RIGHT('000000' + CAST(ABS(CHECKSUM(NEWID())) % 1000000 AS NVARCHAR(6)), 6);
        
     
        IF @TrustedContactId IS NOT NULL
        BEGIN
            SELECT 
                @LimitDaily = tc.LimitDaily,
                @TodayUsed = ISNULL(SUM(tt.Amount), 0)
            FROM TrustedContacts tc
            LEFT JOIN TrustedTransfers tt ON tt.TrustedContactId = tc.TrustedId 
                AND tt.Status = 'Success' 
                AND CAST(tt.CreatedAt AS DATE) = CAST(GETDATE() AS DATE)
            WHERE tc.TrustedId = @TrustedContactId
            GROUP BY tc.LimitDaily;
            
           
            IF (@TodayUsed + @Amount) > ISNULL(@LimitDaily, 999999)
            BEGIN
                DECLARE @ErrorMsg NVARCHAR(200) = 'Daily limit exceeded. Used: ' + 
                                                 CAST(@TodayUsed AS NVARCHAR(20)) + 
                                                 ', Limit: ' + CAST(@LimitDaily AS NVARCHAR(20));
                RAISERROR(@ErrorMsg, 16, 1);
                ROLLBACK TRANSACTION;
                RETURN;
            END
        END
        
       
        INSERT INTO TrustedTransfers (SenderId, ReceiverId, Amount, Fee, TrustedContactId, ReferenceCode)
        VALUES (@SenderId, @ReceiverId, @Amount, @Fee, @TrustedContactId, @ReferenceCode);
        
        COMMIT TRANSACTION;
        SELECT @@IDENTITY AS TransferId, @ReferenceCode AS ReferenceCode, 'Created' AS Status;
        
    END TRY
    BEGIN CATCH
        IF @@TRANCOUNT > 0 ROLLBACK TRANSACTION;
        THROW;
    END CATCH
END;
GO

/* - VIEW + TRIGGER */

CREATE VIEW VW_TrustedTransfers AS
SELECT 
    tt.TransferId, tt.Amount, tt.Fee, tt.Status, tt.ReferenceCode, tt.CreatedAt,
    su.Name AS SenderName, su.Email AS SenderEmail,
    ru.Name AS ReceiverName, ru.Email AS ReceiverEmail,
    tc.NickName,
    CASE WHEN tt.Status = 'Success' THEN '✅ نجح' 
         WHEN tt.Status = 'Pending' THEN '⏳ قيد الانتظار' 
         ELSE '❌ فشل' END AS StatusIcon
FROM TrustedTransfers tt
INNER JOIN Users su ON tt.SenderId = su.UserId
INNER JOIN Users ru ON tt.ReceiverId = ru.UserId
LEFT JOIN TrustedContacts tc ON tt.TrustedContactId = tc.TrustedId;
GO

CREATE OR ALTER TRIGGER TRG_TrustedTransfers_Process
ON TrustedTransfers
AFTER UPDATE
AS
BEGIN
    SET NOCOUNT ON;
    
    IF UPDATE(Status) AND EXISTS(SELECT 1 FROM inserted WHERE Status = 'Success')
    BEGIN
        UPDATE ws SET Balance = ws.Balance - (i.Amount + i.Fee)
        FROM Wallets ws INNER JOIN inserted i ON ws.UserId = i.SenderId
        WHERE i.Status = 'Success';
        
        UPDATE wr SET Balance = wr.Balance + i.Amount
        FROM Wallets wr INNER JOIN inserted i ON wr.UserId = i.ReceiverId
        WHERE i.Status = 'Success';
        
        UPDATE tt SET ProcessedAt = SYSUTCDATETIME()
        FROM TrustedTransfers tt INNER JOIN inserted i ON tt.TransferId = i.TransferId
        WHERE i.Status = 'Success';
    END
END;
GO


/*ALTER TRANSACTIONS*/

CREATE PROCEDURE SP_Wallets_UpdateBalance
    @WalletId INT,
    @Amount DECIMAL(18,2),
    @TransactionType NVARCHAR(50)
AS
BEGIN
    -- Atomic Balance Update مع Lock
    UPDATE Wallets WITH (ROWLOCK, UPDLOCK)
    SET Balance = Balance + @Amount
    WHERE WalletId = @WalletId AND Balance + @Amount >= 0;
END;


ALTER TABLE TransactionLogs ADD OldBalance DECIMAL(18,2), NewBalance DECIMAL(18,2);

CREATE PARTITION FUNCTION PF_Transactions (DATETIME2)
AS RANGE RIGHT FOR VALUES ('2024-01-01', '2025-01-01');



--  Production 
-- 1. Rate Limiting System
CREATE TABLE RateLimits (
    RateLimitId INT IDENTITY PRIMARY KEY,
    UserId INT,
    Action NVARCHAR(50),
    LimitPerMinute INT DEFAULT 5,
    CurrentCount INT DEFAULT 0,
    ResetAt DATETIME2,
    CONSTRAINT FK_RateLimits_Users FOREIGN KEY(UserId) REFERENCES Users(UserId)
);
GO

-- 2. Advanced Dashboard View
CREATE VIEW VW_AdminDashboard AS
SELECT 
    COUNT(CASE WHEN u.IsActive=1 THEN 1 END) AS ActiveUsers,
    SUM(w.Balance) AS TotalBalance,
    COUNT(CASE WHEN t.Status='Success' AND t.CreatedAt>=DATEADD(HOUR,-24,SYSUTCDATETIME()) THEN 1 END) AS TodayTransactions,
    COUNT(fa.AlertId) AS TodayFraudAlerts,
    COUNT(l.LogId) AS TodayLogins
FROM Users u, Wallets w, Transactions t, FraudAlerts fa, LoginLogs l;
GO

-- 3. Production SPs للـ Balance Updates

CREATE OR ALTER PROCEDURE SP_Wallets_UpdateBalance
    @WalletId INT,
    @Amount DECIMAL(18,2),
    @TransactionType NVARCHAR(50) = NULL 
AS
BEGIN
    SET NOCOUNT ON;
    

    DECLARE @CurrentBalance DECIMAL(18,2);
    SELECT @CurrentBalance = Balance FROM Wallets WHERE WalletId = @WalletId;
    
    IF @CurrentBalance + @Amount < 0
    BEGIN
        RAISERROR('Insufficient balance', 16, 1);
        RETURN;
    END
    

    UPDATE Wallets WITH (ROWLOCK, UPDLOCK)
    SET Balance = Balance + @Amount
    WHERE WalletId = @WalletId;
  
    INSERT INTO AuditLogs (UserId, ActionType, ActionStatus, IPAddress, CreatedAt)
    SELECT UserId, 'BalanceUpdate', 
           CASE WHEN @Amount > 0 THEN 'Credit' ELSE 'Debit' END,
           'System', SYSUTCDATETIME()
    FROM Wallets WHERE WalletId = @WalletId;
END;
GO

-- 4. Health Check SP
CREATE OR ALTER PROCEDURE SP_System_HealthCheck
AS
BEGIN
    SELECT 
        'Database' AS Component,
        CASE WHEN DATABASEPROPERTYEX(DB_NAME(), 'Status') = 'ONLINE' THEN 'Healthy' ELSE 'Unhealthy' END AS Status,
        GETDATE() AS CheckTime;
    
    SELECT 'Disk Space' AS Component, 
           CAST(FILEPROPERTY(name, 'SpaceUsed') * 8.0 / 1024 AS DECIMAL(10,2)) AS 'UsedMB',
           CAST(size * 8.0 / 1024 AS DECIMAL(10,2)) AS 'TotalMB'
    FROM sys.master_files WHERE database_id = DB_ID();
END;
GO

-- 5. Final Indexes 
CREATE NONCLUSTERED INDEX IX_Transactions_Performance 
ON Transactions (Status, CreatedAt DESC) 
INCLUDE (UserId, WalletId, Amount, Type);

CREATE NONCLUSTERED COLUMNSTORE INDEX IX_Transactions_Analytics 
ON Transactions (CreatedAt, Amount, Status);
GO
