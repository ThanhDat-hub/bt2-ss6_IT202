-- Giải pháp 1: Sử dụng Subquery (Khuyên dùng vì tính chính xác)
-- Bước 1: Tìm giá thấp nhất cho mỗi hotel_id
-- Bước 2: Join lại với bảng chính để lấy thông tin chi tiết của phòng đó

SELECT 
    r.hotel_id, 
    r.room_name, 
    r.price_per_night AS min_price
FROM 
    Rooms r
INNER JOIN (
    SELECT 
        hotel_id, 
        MIN(price_per_night) AS min_price
    FROM 
        Rooms
    GROUP BY 
        hotel_id
) AS min_prices ON r.hotel_id = min_prices.hotel_id 
               AND r.price_per_night = min_prices.min_price;


-- Giải pháp 2: Sử dụng Window Function (Nếu dùng MySQL 8.0+)
-- Cách này gọn hơn và xử lý tốt nếu có nhiều phòng cùng giá thấp nhất

SELECT 
    hotel_id, 
    room_name, 
    price_per_night
FROM (
    SELECT 
        hotel_id, 
        room_name, 
        price_per_night,
        ROW_NUMBER() OVER(PARTITION BY hotel_id ORDER BY price_per_night ASC) as row_num
    FROM 
        Rooms
) AS ranked_rooms
WHERE 
    row_num = 1;

-- Giải pháp 3: "Chữa cháy" nhanh (Không khuyến khích cho nghiệp vụ chính xác)
-- Sử dụng ANY_VALUE để bảo MySQL lấy đại một cái tên phòng
-- SELECT hotel_id, ANY_VALUE(room_name), MIN(price_per_night)
-- FROM Rooms
-- GROUP BY hotel_id;