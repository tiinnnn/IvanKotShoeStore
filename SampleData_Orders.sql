USE [ASM_BanGiay]
GO

-- ============================================================
-- SAMPLE DATA: ORDERS
-- Status: 0 = Chờ xác nhận | 1 = Đã xác nhận | 2 = Đang giao
--         3 = Đã giao       | 4 = Đã huỷ
-- ============================================================

SET IDENTITY_INSERT [dbo].[Orders] ON

INSERT INTO [dbo].[Orders] ([Id],[Username],[CreateDate],[Address],[status],[PaymentMethod]) VALUES
(1,  N'khach01', '2026-01-12 09:15:00', N'12 Nguyễn Huệ, Quận 1, TP.HCM',         3, N'COD'),
(2,  N'khach02', '2026-01-18 14:30:00', N'45 Trần Phú, Ba Đình, Hà Nội',            3, N'Chuyển khoản'),
(3,  N'khach01', '2026-01-25 10:00:00', N'12 Nguyễn Huệ, Quận 1, TP.HCM',         3, N'COD'),
(4,  N'khach02', '2026-02-03 16:45:00', N'45 Trần Phú, Ba Đình, Hà Nội',            1, N'Chuyển khoản'),
(5,  N'khach01', '2026-02-10 08:20:00', N'88 Lê Lợi, Hải Châu, Đà Nẵng',           2, N'COD'),
(6,  N'khach02', '2026-02-14 11:05:00', N'45 Trần Phú, Ba Đình, Hà Nội',            0, N'COD'),
(7,  N'khach01', '2026-02-20 13:40:00', N'12 Nguyễn Huệ, Quận 1, TP.HCM',         4, N'Chuyển khoản'),
(8,  N'khach02', '2026-02-25 09:55:00', N'101 Phan Đình Phùng, Phú Nhuận, TP.HCM', 3, N'COD'),
(9,  N'khach01', '2026-03-01 15:20:00', N'12 Nguyễn Huệ, Quận 1, TP.HCM',         1, N'Chuyển khoản'),
(10, N'khach02', '2026-03-05 10:30:00', N'45 Trần Phú, Ba Đình, Hà Nội',            2, N'COD'),
(11, N'khach01', '2026-03-10 17:00:00', N'56 Điện Biên Phủ, Bình Thạnh, TP.HCM',  0, N'COD'),
(12, N'khach02', '2026-03-15 12:15:00', N'23 Hoàng Diệu, Hải Châu, Đà Nẵng',       3, N'Chuyển khoản')

SET IDENTITY_INSERT [dbo].[Orders] OFF
GO

-- ============================================================
-- SAMPLE DATA: ORDER DETAILS
-- Mỗi đơn hàng có 1–3 sản phẩm với size và số lượng đa dạng
-- ============================================================

SET IDENTITY_INSERT [dbo].[OrderDetails] ON

INSERT INTO [dbo].[OrderDetails] ([Id],[OrderId],[ProductId],[Price],[Quantity],[Size]) VALUES
-- Đơn 1: khach01 mua Sneaker Trắng + Oxford Đen
(1,  1, 1, 1250000, 1, 41),
(2,  1, 3, 2350000, 1, 42),

-- Đơn 2: khach02 mua Penny Loafer Nâu
(3,  2, 2, 1890000, 2, 40),

-- Đơn 3: khach01 mua Brogue Nâu Đỏ + Derby Đen Mờ
(4,  3, 4, 2750000, 1, 43),
(5,  3, 5, 2100000, 1, 43),

-- Đơn 4: khach02 mua Brogue Xanh Navy
(6,  4, 6, 2980000, 1, 41),

-- Đơn 5: khach01 mua Sneaker Trắng (x2) + Derby Classic
(7,  5, 1, 1250000, 2, 40),
(8,  5, 7, 1950000, 1, 40),

-- Đơn 6: khach02 mua Oxford Đen Bóng
(9,  6, 3, 2350000, 1, 42),

-- Đơn 7: khach01 mua Penny Loafer Nâu (đã huỷ)
(10, 7, 2, 1890000, 1, 39),

-- Đơn 8: khach02 mua Brogue Nâu Đỏ + Sneaker Trắng
(11, 8, 4, 2750000, 1, 41),
(12, 8, 1, 1250000, 1, 41),

-- Đơn 9: khach01 mua Derby Classic + Derby Đen Mờ
(13, 9, 7, 1950000, 1, 42),
(14, 9, 5, 2100000, 1, 42),

-- Đơn 10: khach02 mua Brogue Xanh Navy + Oxford Đen Bóng
(15, 10, 6, 2980000, 1, 40),
(16, 10, 3, 2350000, 1, 40),

-- Đơn 11: khach01 mua Sneaker Trắng (x3)
(17, 11, 1, 1250000, 3, 41),

-- Đơn 12: khach02 mua Brogue Nâu Đỏ + Penny Loafer + Derby Classic
(18, 12, 4, 2750000, 1, 42),
(19, 12, 2, 1890000, 1, 42),
(20, 12, 7, 1950000, 1, 42)

SET IDENTITY_INSERT [dbo].[OrderDetails] OFF
GO

-- ============================================================
-- KIỂM TRA KẾT QUẢ
-- ============================================================

-- Tổng quan đơn hàng theo trạng thái
SELECT 
    CASE [status]
        WHEN 0 THEN N'Chờ xác nhận'
        WHEN 1 THEN N'Đã xác nhận'
        WHEN 2 THEN N'Đang giao'
        WHEN 3 THEN N'Đã giao'
        WHEN 4 THEN N'Đã huỷ'
    END AS TrangThai,
    COUNT(*) AS SoLuongDon
FROM [dbo].[Orders]
GROUP BY [status]
ORDER BY [status]

-- Doanh thu theo từng đơn hàng (không tính đơn huỷ)
SELECT 
    o.[Id]         AS MaDon,
    o.[Username]   AS KhachHang,
    o.[CreateDate] AS NgayDat,
    SUM(od.[Price] * od.[Quantity]) AS TongTien,
    o.[PaymentMethod] AS HinhThucThanhToan,
    CASE o.[status]
        WHEN 0 THEN N'Chờ xác nhận'
        WHEN 1 THEN N'Đã xác nhận'
        WHEN 2 THEN N'Đang giao'
        WHEN 3 THEN N'Đã giao'
        WHEN 4 THEN N'Đã huỷ'
    END AS TrangThai
FROM [dbo].[Orders] o
INNER JOIN [dbo].[OrderDetails] od ON o.[Id] = od.[OrderId]
WHERE o.[status] != 4
GROUP BY o.[Id], o.[Username], o.[CreateDate], o.[PaymentMethod], o.[status]
ORDER BY o.[CreateDate] DESC
GO
