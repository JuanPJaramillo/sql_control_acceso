--CREATE DATABASE ControlAcceso;
--USE ControlAcceso;

CREATE TABLE Country (
    CountryId INT PRIMARY KEY IDENTITY(1,1),
    Name NVARCHAR(50),
	[State] BIT
);

CREATE TABLE Department (
    DepartmentId INT PRIMARY KEY IDENTITY(1,1),
    CountryId INT,
    Name NVARCHAR(100),
	[State] BIT

    FOREIGN KEY (CountryId) REFERENCES Country(CountryId)
);

CREATE TABLE City (
    CityId INT PRIMARY KEY IDENTITY(1,1),
    DepartmentId INT,
    Name NVARCHAR(100),
	[State] BIT

    FOREIGN KEY (DepartmentId) REFERENCES Department(DepartmentId)
);

CREATE TABLE Company (
    CompanyId INT PRIMARY KEY IDENTITY(1,1),
    NIT NVARCHAR(50),
    Name NVARCHAR(100),
    Phone NVARCHAR(20),
	[State] BIT
);

CREATE TABLE Branch ( --Sede
    BranchId INT PRIMARY KEY IDENTITY(1,1),
    CompanyId INT,
    CityId INT,
    Name NVARCHAR(100),
    Address NVARCHAR(200),
    Phone NVARCHAR(20),
	[State] BIT

    FOREIGN KEY (CompanyId) REFERENCES Company(CompanyId),
    FOREIGN KEY (CityId) REFERENCES City(CityId)
);

CREATE TABLE AreaType ( -- Apartamento, Gym ETC
    AreaTypeId INT PRIMARY KEY IDENTITY(1,1),
	CompanyId INT,
    Name NVARCHAR(100),
    [State] BIT,

	FOREIGN KEY (CompanyId) REFERENCES Company(CompanyId),
);

CREATE TABLE InternalArea ( -- Torre #1 torre #2
    InternalAreaId INT PRIMARY KEY IDENTITY(1,1),
    BranchId INT,
    AreaTypeId INT,
    Name NVARCHAR(100),
	[State] BIT

    FOREIGN KEY (BranchId) REFERENCES Branch(BranchId),
    FOREIGN KEY (AreaTypeId) REFERENCES AreaType(AreaTypeId)
);

CREATE TABLE [InternalLocation] ( -- Apartamento tal
    InternalLocationId INT PRIMARY KEY IDENTITY(1,1),
    InternalAreaId INT,
    Nombre NVARCHAR(100),
    [State] BIT

    FOREIGN KEY (InternalAreaId) REFERENCES InternalArea(InternalAreaId)
);

CREATE TABLE ConfigurationType (
    ConfigurationTypeId INT PRIMARY KEY IDENTITY(1,1),
    Name NVARCHAR(100)
);

CREATE TABLE ConfigurationBranch (
    ConfigurationBranchId INT PRIMARY KEY IDENTITY(1,1),
    BranchId INT,
    ConfigurationTypeId INT,
    Valor NVARCHAR(100)

    FOREIGN KEY (BranchId) REFERENCES Branch(BranchId),
    FOREIGN KEY (ConfigurationTypeId) REFERENCES ConfigurationType(ConfigurationTypeId)
);

CREATE TABLE DocumentType ( -- Identificacion - Cedula
    DocumentTypeId INT PRIMARY KEY IDENTITY(1,1),
    Name NVARCHAR(100),
    [State] BIT
);

CREATE TABLE PersonType ( -- Visitante - Residente - Empleado
    PersonTypeId INT PRIMARY KEY IDENTITY(1,1),
	CompanyId INT NOT NULL,
    Name NVARCHAR(100),
    [State] BIT

	FOREIGN KEY (CompanyId) REFERENCES Company(CompanyId)
);

CREATE TABLE Person (
    PersonId INT PRIMARY KEY IDENTITY(1,1),
	CompanyId INT NOT NULL,
    PersonTypeId INT,
    DocumentTypeId INT,
    FirstName NVARCHAR(100),
    LastName NVARCHAR(100),
    DocumentNumber NVARCHAR(50),
    Phone NVARCHAR(20),
    Email NVARCHAR(100),
    UriPhoto VARCHAR(100),

    FOREIGN KEY (PersonTypeId) REFERENCES PersonType(PersonTypeId),
    FOREIGN KEY (DocumentTypeId) REFERENCES DocumentType(DocumentTypeId),
	FOREIGN KEY (CompanyId) REFERENCES Company(CompanyId)
);

CREATE TABLE Vehicle (
    VehicleId INT PRIMARY KEY IDENTITY(1,1),
	CompanyId INT NOT NULL,
    Plate NVARCHAR(10),
    Brand NVARCHAR(50),
    Model NVARCHAR(50),
    Color NVARCHAR(50),
    VehicleType NVARCHAR(50),
    CreatedAt DATETIME

	FOREIGN KEY (CompanyId) REFERENCES Company(CompanyId)
);

CREATE TABLE PersonVehicle (
    PersonVehicleId INT PRIMARY KEY IDENTITY(1,1),
    PersonId INT,
    VehicleId INT

    FOREIGN KEY (PersonId) REFERENCES Person(PersonId),
    FOREIGN KEY (VehicleId) REFERENCES Vehicle(VehicleId)
);


CREATE TABLE Users (
    UserId INT PRIMARY KEY IDENTITY(1,1),
    CompanyId INT NOT NULL,
    FirstName NVARCHAR(100) NOT NULL,
    LastName NVARCHAR(100),
    Email NVARCHAR(100) NOT NULL UNIQUE,
    PasswordHash NVARCHAR(255) NOT NULL,
    Phone NVARCHAR(30),
    CreatedAt DATETIME NOT NULL DEFAULT GETDATE(),
	IsActive	BIT,

    FOREIGN KEY (CompanyId) REFERENCES Company(CompanyId)
);

CREATE TABLE PersonBlocked (
    PersonBlockedId INT PRIMARY KEY IDENTITY(1,1),
    PersonId INT,
    Reason NVARCHAR(200),
    UserId INT,
    [State] BIT,
    UnblockDate DATETIME,
    UnblockByUserId INT

    FOREIGN KEY (PersonId) REFERENCES Person(PersonId),
    FOREIGN KEY (UserId) REFERENCES Users(UserId),
    FOREIGN KEY (UnblockByUserId) REFERENCES Users(UserId)
);

CREATE TABLE PersonDetail (
    DetailPersonId INT PRIMARY KEY IDENTITY(1,1),
    PersonId INT,
    InternalLocationId INT

    FOREIGN KEY (PersonId) REFERENCES Person(PersonId),
    FOREIGN KEY (InternalLocationId) REFERENCES [InternalLocation](InternalLocationId)
);

CREATE TABLE [Authorization] (
    AuthorizationId INT PRIMARY KEY IDENTITY(1,1),
    PersonId INT,
    AuthorizedByPersonId INT,
    InternalLocationId INT,
    MaxEntries INT,
    DateInit DATETIME,
    DateEnd DATETIME,
    [State] BIT

    FOREIGN KEY (PersonId) REFERENCES Person(PersonId),
    FOREIGN KEY (AuthorizedByPersonId) REFERENCES Person(PersonId),
    FOREIGN KEY (InternalLocationId) REFERENCES [InternalLocation](InternalLocationId)
);

CREATE TABLE AccessLog (
    AccessLogId INT PRIMARY KEY IDENTITY(1,1),
    PersonId INT,
    VehicleId INT,
	CompanyId INT NOT NULL,
    InternalLocationId INT,
    AuthorizationId INT,
    AccessDate DATETIME,
    AccessType NVARCHAR(10),
    Device NVARCHAR(30)

    FOREIGN KEY (PersonId) REFERENCES Person(PersonId),
	FOREIGN KEY (CompanyId) REFERENCES Company(CompanyId),
    FOREIGN KEY (VehicleId) REFERENCES Vehicle(VehicleId),
    FOREIGN KEY (InternalLocationId) REFERENCES [InternalLocation](InternalLocationId),
    FOREIGN KEY (AuthorizationId) REFERENCES [Authorization](AuthorizationId)
);

CREATE TABLE Pages (
    PageId INT PRIMARY KEY IDENTITY(1,1),
    Name NVARCHAR(100) NOT NULL,     
    Route NVARCHAR(200) NOT NULL,    
    Description NVARCHAR(255),        
    [State] BIT
);

CREATE TABLE Roles (
    RoleId INT PRIMARY KEY IDENTITY(1,1),
    CompanyId INT NOT NULL,
    Name NVARCHAR(100) NOT NULL,
    [State] BIT NOT NULL DEFAULT 1,

    FOREIGN KEY (CompanyId) REFERENCES Company(CompanyId)
);

CREATE TABLE Permissions (
    PermissionId INT PRIMARY KEY IDENTITY(1,1),
    Name NVARCHAR(50) NOT NULL,         
    Description NVARCHAR(100)
);

CREATE TABLE UserRoles (
	UserRole INT PRIMARY KEY IDENTITY(1,1),
    UserId INT NOT NULL,
    RoleId INT NOT NULL

    FOREIGN KEY (UserId) REFERENCES Users(UserId),
    FOREIGN KEY (RoleId) REFERENCES Roles(RoleId)
);

CREATE TABLE RolePermissions (
	RolePermission INT PRIMARY KEY IDENTITY(1,1),
    RoleId INT NOT NULL,
	PageId INT NOT NULL,
    PermissionId INT NOT NULL

	FOREIGN KEY (PageId) REFERENCES Pages(PageId),
    FOREIGN KEY (RoleId) REFERENCES Roles(RoleId),
    FOREIGN KEY (PermissionId) REFERENCES [Permissions](PermissionId)
);

CREATE TABLE LogTransactions(
	TransactionID INT PRIMARY KEY IDENTITY(1,1),
	Source VARCHAR(100) NOT NULL,
	Process VARCHAR(100) NOT NULL,
	Message VARCHAR(MAX),
	Details VARCHAR(MAX),
	DateTransaction DATETIME
)