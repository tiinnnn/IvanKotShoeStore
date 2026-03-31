USE [master]
GO

-- ============================================================
-- DROP & RECREATE DATABASE
-- ============================================================
IF EXISTS (SELECT name FROM sys.databases WHERE name = N'ASM_BanGiay')
BEGIN
    ALTER DATABASE [ASM_BanGiay] SET SINGLE_USER WITH ROLLBACK IMMEDIATE
    DROP DATABASE [ASM_BanGiay]
END
GO

CREATE DATABASE [ASM_BanGiay]
GO

USE [ASM_BanGiay]
GO

-- ============================================================
-- CREATE TABLES
-- ============================================================

CREATE TABLE [dbo].[Accounts] (
    [Username]  [nvarchar](50)  NOT NULL,
    [Password]  [nvarchar](50)  NOT NULL,
    [Fullname]  [nvarchar](50)  NOT NULL,
    [Email]     [nvarchar](50)  NOT NULL,
    [Photo]     [nvarchar](50)  NULL,
    [Activated] [bit]           NOT NULL,
    [Admin]     [bit]           NOT NULL,
    PRIMARY KEY CLUSTERED ([Username] ASC)
)
GO

CREATE TABLE [dbo].[Categories] (
    [Id]   [char](4)      NOT NULL,
    [Name] [nvarchar](50) NOT NULL,
    PRIMARY KEY CLUSTERED ([Id] ASC)
)
GO

CREATE TABLE [dbo].[Sizes] (
    [Id]        [int] IDENTITY(1,1) NOT NULL,
    [SizeValue] [int]               NOT NULL,
    PRIMARY KEY CLUSTERED ([Id] ASC)
)
GO

CREATE TABLE [dbo].[Products] (
    [Id]          [int] IDENTITY(1,1)   NOT NULL,
    [Name]        [nvarchar](100)       NOT NULL,
    [Image]       [nvarchar](50)        NULL        DEFAULT ('product.jpg'),
    [Price]       [float]               NOT NULL,
    [CreateDate]  [date]                NULL        DEFAULT (getdate()),
    [Available]   [bit]                 NOT NULL,
    [CategoryId]  [char](4)             NOT NULL,
    [Description] [nvarchar](max)       NULL,
    PRIMARY KEY CLUSTERED ([Id] ASC)
)
GO

CREATE TABLE [dbo].[product_sizes] (
    [id]         [int] IDENTITY(1,1) NOT NULL,
    [product_id] [int]               NOT NULL,
    [size_id]    [int]               NOT NULL,
    PRIMARY KEY CLUSTERED ([id] ASC)
)
GO

CREATE TABLE [dbo].[Orders] (
    [Id]            [bigint] IDENTITY(1,1) NOT NULL,
    [Username]      [nvarchar](50)         NOT NULL,
    [CreateDate]    [datetime]             NULL     DEFAULT (getdate()),
    [Address]       [nvarchar](100)        NOT NULL,
    [status]        [int]                  NULL     DEFAULT ((0)),
    [PaymentMethod] [nvarchar](50)         NULL,
    PRIMARY KEY CLUSTERED ([Id] ASC)
)
GO

CREATE TABLE [dbo].[OrderDetails] (
    [Id]        [bigint] IDENTITY(1,1) NOT NULL,
    [OrderId]   [bigint]               NOT NULL,
    [ProductId] [int]                  NOT NULL,
    [Price]     [float]                NOT NULL,
    [Quantity]  [int]                  NOT NULL,
    [Size]      [int]                  NULL,
    PRIMARY KEY CLUSTERED ([Id] ASC)
)
GO

-- ============================================================
-- FOREIGN KEYS
-- ============================================================
ALTER TABLE [dbo].[Products]
    ADD CONSTRAINT [FK_Products_Categories] FOREIGN KEY ([CategoryId])
    REFERENCES [dbo].[Categories] ([Id])
GO

ALTER TABLE [dbo].[product_sizes]
    ADD CONSTRAINT [FK_Product_Rel] FOREIGN KEY ([product_id])
    REFERENCES [dbo].[Products] ([Id])
GO

ALTER TABLE [dbo].[product_sizes]
    ADD CONSTRAINT [FK_Size_Rel] FOREIGN KEY ([size_id])
    REFERENCES [dbo].[Sizes] ([Id])
GO

ALTER TABLE [dbo].[Orders]
    ADD CONSTRAINT [FK_Orders_Accounts] FOREIGN KEY ([Username])
    REFERENCES [dbo].[Accounts] ([Username])
GO

ALTER TABLE [dbo].[OrderDetails]
    ADD CONSTRAINT [FK_OrderDetails_Orders] FOREIGN KEY ([OrderId])
    REFERENCES [dbo].[Orders] ([Id])
GO

ALTER TABLE [dbo].[OrderDetails]
    ADD CONSTRAINT [FK_OrderDetails_Products] FOREIGN KEY ([ProductId])
    REFERENCES [dbo].[Products] ([Id])
GO

-- ============================================================
-- ACCOUNTS  (1 admin + 2 khách hàng mẫu)
-- ============================================================
INSERT INTO [dbo].[Accounts] ([Username],[Password],[Fullname],[Email],[Photo],[Activated],[Admin])
VALUES
    (N'admin',    N'123',      N'Quản trị viên Ivankot', N'admin@ivankot.vn',   NULL, 1, 1),
    (N'khach01',  N'123',      N'Nguyễn Văn An',          N'an@gmail.com',       NULL, 1, 0),
    (N'khach02',  N'123',      N'Trần Thị Bình',           N'binh@gmail.com',     NULL, 1, 0)
GO

-- ============================================================
-- CATEGORIES  (7 hãng dùng cho 7 ảnh)
-- ============================================================
INSERT INTO [dbo].[Categories] ([Id],[Name]) VALUES
    (N'IVSP', N'Ivankot Sneaker'),
    (N'IVLF', N'Ivankot Loafer'),
    (N'IVOX', N'Ivankot Oxford'),
    (N'IVBG', N'Ivankot Brogue'),
    (N'IVDR', N'Ivankot Derby'),
    (N'IVCL', N'Ivankot Classic'),
    (N'IVFM', N'Ivankot Formal')
GO

-- ============================================================
-- SIZES
-- ============================================================
SET IDENTITY_INSERT [dbo].[Sizes] ON
INSERT INTO [dbo].[Sizes] ([Id],[SizeValue]) VALUES
    (1, 38), (2, 39), (3, 40), (4, 41), (5, 42)
SET IDENTITY_INSERT [dbo].[Sizes] OFF
GO

-- ============================================================
-- PRODUCTS  (7 sản phẩm mẫu — mỗi ảnh 1 sản phẩm)
-- ============================================================
SET IDENTITY_INSERT [dbo].[Products] ON

INSERT INTO [dbo].[Products] ([Id],[Name],[Image],[Price],[CreateDate],[Available],[CategoryId],[Description]) VALUES
(1,  N'Ivankot Air Knit Trắng',
     N'1.jpg', 1250000,
     CAST(N'2026-01-10' AS Date), 1, N'IVSP',
     N'Thiết kế lưới thoáng khí, đế EVA siêu nhẹ. Phù hợp cho cả thể thao lẫn dạo phố hàng ngày.'),

(2,  N'Ivankot Penny Loafer Nâu',
     N'2.jpg', 1890000,
     CAST(N'2026-01-15' AS Date), 1, N'IVLF',
     N'Da bê thuộc thủ công, màu cognac ấm áp. Kiểu dáng Penny Loafer cổ điển, dễ phối đồ.'),

(3,  N'Ivankot Oxford Đen Bóng',
     N'3.jpg', 2350000,
     CAST(N'2026-01-20' AS Date), 1, N'IVOX',
     N'Mũi nhọn tinh tế, da bò nguyên tấm đánh bóng gương. Lý tưởng cho môi trường công sở.'),

(4,  N'Ivankot Brogue Nâu Đỏ',
     N'4.jpg', 2750000,
     CAST(N'2026-02-01' AS Date), 1, N'IVBG',
     N'Đục lỗ brogue truyền thống kết hợp đế Goodyear welt. Chất da cao cấp nhập khẩu Ý.'),

(5,  N'Ivankot Derby Đen Mờ',
     N'5.jpg', 2100000,
     CAST(N'2026-02-05' AS Date), 1, N'IVDR',
     N'Phom Derby mở thoải mái, da matte sang trọng. Đế cao su chống trơn trượt hiệu quả.'),

(6,  N'Ivankot Brogue Xanh Navy',
     N'6.jpg', 2980000,
     CAST(N'2026-02-10' AS Date), 1, N'IVCL',
     N'Màu xanh navy độc đáo, nổi bật trong bộ sưu tập. Chỉ khâu tương phản vàng đồng tinh xảo.'),

(7,  N'Ivankot Derby Đen Classic',
     N'7.jpg', 1950000,
     CAST(N'2026-02-14' AS Date), 1, N'IVFM',
     N'Kiểu dáng Derby chuẩn mực, phù hợp cả đi làm lẫn dự tiệc. Da bò tổng hợp bền đẹp.')

SET IDENTITY_INSERT [dbo].[Products] OFF
GO

-- ============================================================
-- PRODUCT_SIZES  (mỗi sản phẩm có đủ 5 size)
-- ============================================================
-- Product 1
INSERT INTO [dbo].[product_sizes] ([product_id],[size_id]) VALUES (1,1),(1,2),(1,3),(1,4),(1,5)
-- Product 2
INSERT INTO [dbo].[product_sizes] ([product_id],[size_id]) VALUES (2,1),(2,2),(2,3),(2,4),(2,5)
-- Product 3
INSERT INTO [dbo].[product_sizes] ([product_id],[size_id]) VALUES (3,1),(3,2),(3,3),(3,4),(3,5)
-- Product 4
INSERT INTO [dbo].[product_sizes] ([product_id],[size_id]) VALUES (4,1),(4,2),(4,3),(4,4),(4,5)
-- Product 5
INSERT INTO [dbo].[product_sizes] ([product_id],[size_id]) VALUES (5,1),(5,2),(5,3),(5,4),(5,5)
-- Product 6
INSERT INTO [dbo].[product_sizes] ([product_id],[size_id]) VALUES (6,1),(6,2),(6,3),(6,4),(6,5)
-- Product 7
INSERT INTO [dbo].[product_sizes] ([product_id],[size_id]) VALUES (7,1),(7,2),(7,3),(7,4),(7,5)
GO

USE [master]
GO
ALTER DATABASE [ASM_BanGiay] SET READ_WRITE
GO
