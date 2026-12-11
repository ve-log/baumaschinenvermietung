/*
  VE-Log – SQL Server Zielstruktur
  Ausgangspunkt für spätere Migration. Noch nicht mit der aktuellen Firebase-Webseite verbunden.
  Vor Ausführung auf dem Firmenserver mit SQL-/DocuWare-Administrator abstimmen.
*/
IF DB_ID(N'VELog') IS NULL
BEGIN
    CREATE DATABASE [VELog];
END;
GO
USE [VELog];
GO

IF OBJECT_ID(N'dbo.Machines', N'U') IS NULL
CREATE TABLE dbo.Machines (
    MachineId UNIQUEIDENTIFIER NOT NULL CONSTRAINT PK_Machines PRIMARY KEY DEFAULT NEWSEQUENTIALID(),
    SourceFirebaseId NVARCHAR(128) NULL,
    Name NVARCHAR(200) NOT NULL,
    InventoryNumber NVARCHAR(80) NULL,
    LicensePlate NVARCHAR(40) NULL,
    DeviceNumber NVARCHAR(80) NULL,
    SerialNumber NVARCHAR(100) NULL,
    Category NVARCHAR(80) NULL,
    WeightKg DECIMAL(12,2) NULL,
    Status NVARCHAR(30) NOT NULL CONSTRAINT DF_Machines_Status DEFAULT N'verfuegbar',
    IsActive BIT NOT NULL CONSTRAINT DF_Machines_IsActive DEFAULT 1,
    CreatedAtUtc DATETIME2(0) NOT NULL CONSTRAINT DF_Machines_Created DEFAULT SYSUTCDATETIME(),
    UpdatedAtUtc DATETIME2(0) NOT NULL CONSTRAINT DF_Machines_Updated DEFAULT SYSUTCDATETIME(),
    CONSTRAINT UQ_Machines_SourceFirebaseId UNIQUE (SourceFirebaseId)
);
GO

IF OBJECT_ID(N'dbo.Customers', N'U') IS NULL
CREATE TABLE dbo.Customers (
    CustomerId UNIQUEIDENTIFIER NOT NULL CONSTRAINT PK_Customers PRIMARY KEY DEFAULT NEWSEQUENTIALID(),
    CustomerNumber NVARCHAR(50) NULL,
    CompanyName NVARCHAR(200) NULL,
    ContactName NVARCHAR(200) NULL,
    Phone NVARCHAR(50) NULL,
    Email NVARCHAR(254) NULL,
    Address NVARCHAR(500) NULL,
    CreatedAtUtc DATETIME2(0) NOT NULL CONSTRAINT DF_Customers_Created DEFAULT SYSUTCDATETIME()
);
GO

IF OBJECT_ID(N'dbo.Rentals', N'U') IS NULL
CREATE TABLE dbo.Rentals (
    RentalId UNIQUEIDENTIFIER NOT NULL CONSTRAINT PK_Rentals PRIMARY KEY DEFAULT NEWSEQUENTIALID(),
    SourceFirebaseId NVARCHAR(128) NULL,
    MachineId UNIQUEIDENTIFIER NOT NULL,
    CustomerId UNIQUEIDENTIFIER NULL,
    ConstructionSite NVARCHAR(300) NULL,
    RentalReference NVARCHAR(100) NULL,
    PlannedStartUtc DATETIME2(0) NULL,
    PlannedEndUtc DATETIME2(0) NULL,
    ActualStartUtc DATETIME2(0) NULL,
    ActualEndUtc DATETIME2(0) NULL,
    Status NVARCHAR(30) NOT NULL CONSTRAINT DF_Rentals_Status DEFAULT N'angefragt',
    CreatedAtUtc DATETIME2(0) NOT NULL CONSTRAINT DF_Rentals_Created DEFAULT SYSUTCDATETIME(),
    CONSTRAINT FK_Rentals_Machines FOREIGN KEY (MachineId) REFERENCES dbo.Machines(MachineId),
    CONSTRAINT FK_Rentals_Customers FOREIGN KEY (CustomerId) REFERENCES dbo.Customers(CustomerId),
    CONSTRAINT UQ_Rentals_SourceFirebaseId UNIQUE (SourceFirebaseId)
);
GO

IF OBJECT_ID(N'dbo.HandoverLogs', N'U') IS NULL
CREATE TABLE dbo.HandoverLogs (
    HandoverLogId UNIQUEIDENTIFIER NOT NULL CONSTRAINT PK_HandoverLogs PRIMARY KEY DEFAULT NEWSEQUENTIALID(),
    SourceFirebaseId NVARCHAR(128) NULL,
    MachineId UNIQUEIDENTIFIER NOT NULL,
    RentalId UNIQUEIDENTIFIER NULL,
    LogType NVARCHAR(20) NOT NULL, -- ausgabe / rueckgabe / werkstatt
    EventAtUtc DATETIME2(0) NOT NULL,
    OperatingHours DECIMAL(12,2) NULL,
    MileageKm DECIMAL(12,2) NULL,
    FuelLevel NVARCHAR(40) NULL,
    FuelLitres DECIMAL(12,2) NULL,
    CustomerNameSnapshot NVARCHAR(200) NULL,
    ConstructionSiteSnapshot NVARCHAR(300) NULL,
    ReferenceNumber NVARCHAR(100) NULL,
    ServiceCounter DECIMAL(12,2) NULL,
    UvvStatus NVARCHAR(100) NULL,
    TankFull NVARCHAR(40) NULL,
    FrostProtection DECIMAL(12,2) NULL,
    NewDamageDescription NVARCHAR(MAX) NULL,
    Notes NVARCHAR(MAX) NULL,
    ChecklistJson NVARCHAR(MAX) NULL,
    DeviationsJson NVARCHAR(MAX) NULL,
    SignatureFileId UNIQUEIDENTIFIER NULL,
    CreatedByUserId UNIQUEIDENTIFIER NULL,
    CreatedAtUtc DATETIME2(0) NOT NULL CONSTRAINT DF_HandoverLogs_Created DEFAULT SYSUTCDATETIME(),
    CONSTRAINT FK_HandoverLogs_Machines FOREIGN KEY (MachineId) REFERENCES dbo.Machines(MachineId),
    CONSTRAINT FK_HandoverLogs_Rentals FOREIGN KEY (RentalId) REFERENCES dbo.Rentals(RentalId),
    CONSTRAINT UQ_HandoverLogs_SourceFirebaseId UNIQUE (SourceFirebaseId),
    CONSTRAINT CK_HandoverLogs_Type CHECK (LogType IN (N'ausgabe',N'rueckgabe',N'werkstatt'))
);
GO

IF OBJECT_ID(N'dbo.Files', N'U') IS NULL
CREATE TABLE dbo.Files (
    FileId UNIQUEIDENTIFIER NOT NULL CONSTRAINT PK_Files PRIMARY KEY DEFAULT NEWSEQUENTIALID(),
    SourceFirebaseId NVARCHAR(128) NULL,
    OriginalFileName NVARCHAR(260) NULL,
    StorageRelativePath NVARCHAR(1000) NOT NULL,
    ContentType NVARCHAR(150) NULL,
    SizeBytes BIGINT NULL,
    Sha256Hex CHAR(64) NULL,
    IsGuestPublished BIT NOT NULL CONSTRAINT DF_Files_GuestPublished DEFAULT 0,
    UploadedByUserId UNIQUEIDENTIFIER NULL,
    UploadedAtUtc DATETIME2(0) NOT NULL CONSTRAINT DF_Files_Uploaded DEFAULT SYSUTCDATETIME(),
    CONSTRAINT UQ_Files_SourceFirebaseId UNIQUE (SourceFirebaseId)
);
GO

IF OBJECT_ID(N'dbo.HandoverLogFiles', N'U') IS NULL
CREATE TABLE dbo.HandoverLogFiles (
    HandoverLogId UNIQUEIDENTIFIER NOT NULL,
    FileId UNIQUEIDENTIFIER NOT NULL,
    FileRole NVARCHAR(30) NOT NULL, -- damage_photo / signature / other
    CONSTRAINT PK_HandoverLogFiles PRIMARY KEY (HandoverLogId, FileId),
    CONSTRAINT FK_HandoverLogFiles_Log FOREIGN KEY (HandoverLogId) REFERENCES dbo.HandoverLogs(HandoverLogId),
    CONSTRAINT FK_HandoverLogFiles_File FOREIGN KEY (FileId) REFERENCES dbo.Files(FileId)
);
GO

IF OBJECT_ID(N'dbo.MachineDocuments', N'U') IS NULL
CREATE TABLE dbo.MachineDocuments (
    MachineDocumentId UNIQUEIDENTIFIER NOT NULL CONSTRAINT PK_MachineDocuments PRIMARY KEY DEFAULT NEWSEQUENTIALID(),
    SourceFirebaseId NVARCHAR(128) NULL,
    MachineId UNIQUEIDENTIFIER NOT NULL,
    DocumentType NVARCHAR(100) NOT NULL,
    Title NVARCHAR(250) NULL,
    ExpiryDate DATE NULL,
    FileId UNIQUEIDENTIFIER NOT NULL,
    UploadedByUserId UNIQUEIDENTIFIER NULL,
    UploadedAtUtc DATETIME2(0) NOT NULL CONSTRAINT DF_MachineDocuments_Uploaded DEFAULT SYSUTCDATETIME(),
    CONSTRAINT FK_MachineDocuments_Machines FOREIGN KEY (MachineId) REFERENCES dbo.Machines(MachineId),
    CONSTRAINT FK_MachineDocuments_Files FOREIGN KEY (FileId) REFERENCES dbo.Files(FileId),
    CONSTRAINT UQ_MachineDocuments_SourceFirebaseId UNIQUE (SourceFirebaseId)
);
GO

IF OBJECT_ID(N'dbo.Users', N'U') IS NULL
CREATE TABLE dbo.Users (
    UserId UNIQUEIDENTIFIER NOT NULL CONSTRAINT PK_Users PRIMARY KEY DEFAULT NEWSEQUENTIALID(),
    SourceFirebaseUid NVARCHAR(128) NULL,
    DisplayName NVARCHAR(200) NOT NULL,
    LoginName NVARCHAR(120) NOT NULL,
    RoleName NVARCHAR(30) NOT NULL,
    IsActive BIT NOT NULL CONSTRAINT DF_Users_IsActive DEFAULT 1,
    CreatedAtUtc DATETIME2(0) NOT NULL CONSTRAINT DF_Users_Created DEFAULT SYSUTCDATETIME(),
    CONSTRAINT UQ_Users_LoginName UNIQUE (LoginName),
    CONSTRAINT UQ_Users_SourceFirebaseUid UNIQUE (SourceFirebaseUid)
);
GO

IF OBJECT_ID(N'dbo.AuditLog', N'U') IS NULL
CREATE TABLE dbo.AuditLog (
    AuditLogId BIGINT IDENTITY(1,1) NOT NULL CONSTRAINT PK_AuditLog PRIMARY KEY,
    UserId UNIQUEIDENTIFIER NULL,
    EntityName NVARCHAR(100) NOT NULL,
    EntityId NVARCHAR(128) NOT NULL,
    ActionName NVARCHAR(50) NOT NULL,
    OccurredAtUtc DATETIME2(0) NOT NULL CONSTRAINT DF_AuditLog_Occurred DEFAULT SYSUTCDATETIME(),
    DetailsJson NVARCHAR(MAX) NULL
);
GO

IF OBJECT_ID(N'dbo.GuestMachineViews', N'U') IS NULL
CREATE TABLE dbo.GuestMachineViews (
    MachineId UNIQUEIDENTIFIER NOT NULL CONSTRAINT PK_GuestMachineViews PRIMARY KEY,
    IsPublished BIT NOT NULL CONSTRAINT DF_GuestMachineViews_Published DEFAULT 0,
    PublishedDataJson NVARCHAR(MAX) NOT NULL,
    UpdatedAtUtc DATETIME2(0) NOT NULL CONSTRAINT DF_GuestMachineViews_Updated DEFAULT SYSUTCDATETIME(),
    CONSTRAINT FK_GuestMachineViews_Machines FOREIGN KEY (MachineId) REFERENCES dbo.Machines(MachineId)
);
GO

CREATE INDEX IX_HandoverLogs_Machine_Event ON dbo.HandoverLogs(MachineId, EventAtUtc DESC);
CREATE INDEX IX_MachineDocuments_Machine_Expiry ON dbo.MachineDocuments(MachineId, ExpiryDate);
CREATE INDEX IX_Rentals_Machine_Status ON dbo.Rentals(MachineId, Status);
GO

/*
  Nach Migration:
  - SQL-Login nur für VE-Log-Backend, kein direkter Browserzugriff.
  - Kein Passwort im Frontend.
  - Datenbank- und Dateibackups getrennt planen und Restore testen.
  - SQL Server nicht direkt für Clients/Internet freigeben.
*/
