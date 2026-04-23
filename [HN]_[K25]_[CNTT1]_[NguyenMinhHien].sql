DROP DATABASE IF EXISTS `BookStoreDB`;
CREATE DATABASE `BookStoreDB`;

USE `BookStoreDB`;

CREATE TABLE `Category`(
	`Category_Id` INT PRIMARY KEY AUTO_INCREMENT,
    `Category_name` VARCHAR(100) NOT NULL,
    `Description` VARCHAR(255)
);

CREATE TABLE `Book`(
	`Book_id` INT PRIMARY KEY AUTO_INCREMENT,
    `Title` VARCHAR(150) NOT NULL,
    `Status` INT DEFAULT 1,
    `Publish_Date` DATE,
    `Price` DECIMAL(18, 4),
    `Category_Id` INT,
    CONSTRAINT `fk_Category_Book`
    FOREIGN KEY (`Category_Id`) REFERENCES `Category`(`Category_Id`)
);

CREATE TABLE `BookOrder`(
	`Order_id` INT PRIMARY KEY AUTO_INCREMENT,
    `Customer_name` VARCHAR(100) NOT NULL,
    `book_id` INT,
    `Order_date` DATE DEFAULT (CURRENT_DATE),
    `delivery_date` DATE DEFAULT (CURRENT_DATE),
    CONSTRAINT `fk_Book_Order`
    FOREIGN KEY (`book_id`) REFERENCES `Book`(`Book_id`)
    ON DELETE CASCADE
);

-- DDL
-- THÊM CỘT
ALTER TABLE `Book`
ADD COLUMN `Author_name` VARCHAR(100) NOT NULL;
-- SỬA DỮ LIỆU
ALTER TABLE `BookOrder`
MODIFY `Customer_name` VARCHAR(200);
-- THÊM RẰNG BUỘC
ALTER TABLE `BookOrder` 
DROP COLUMN `delivery_date` ;

ALTER TABLE `BookOrder`
ADD COLUMN `delivery_date` DATE CHECK (`delivery_date` >= `Order_date`);
-- THÊM DỮ LIỆU

INSERT INTO `category`
VALUES
	(1, 'IT & Tech', 'Sách lập trình'),
    (2, 'Business', 'Sách kinh doanh'),
    (3, 'Novel', 'Tiểu thuyết');
    
INSERT INTO `Book`
VALUES
	(1, 'Clean Code', 1, '2020-05-10', 500000, 1, 'Robert C.Martin'),
    (2, 'Đắc Nhân Tâm', 0, '2018-08-20', 150000, 2, 'Dale Carnegie'),
    (3, 'JavaScript Nâng cao', 1, '2023-01-15', 350000, 1, 'Kyle Simpson'),
    (4, 'Nhà Giả Kim', 0, '2015-11-25', 120000, 3, 'Paulo Coelho');
    
INSERT INTO `bookorder`
VALUES
	(101, 'Nguyen Hai Nam', 1, '2025-01-10', '2025-01-15'),
    (102, 'Tran Bao Ngoc', 3, '2025-02-05', '2025-02-10'),
    (103, 'Le Hoang Yen', 4, '2025-03-12', NULL);
    
-- CÂP NHẬT
UPDATE `book`
SET `Price` = `Price` + 50000
WHERE `Category_Id` = 1;

SET SQL_SAFE_UPDATES = 0;

UPDATE `bookorder`
SET `delivery_date` = '2025-12-31'
WHERE `delivery_date` IS NULL;

-- XÓA
DELETE FROM `bookorder`
WHERE `Order_date` < '2025-02-01';

SELECT `Title`, `Author_name`,
							CASE 
								WHEN `Status` = 1 THEN 'Còn Hàng'
                                WHEN `Status` = 0 THEN 'Hết Hàng'
							END AS `status_name`
FROM `book`;
-- Lấy danh sách sách: title viết hoa toàn bộ và một cột tính số 
-- năm xuất bản (từ publish_date đến hiện tại).
SELECT UPPER(`Title`) AS `title`, (YEAR(NOW()) - YEAR(`Publish_Date`)) AS `Số năm xuất bản`
FROM `book`;

-- INNER JOIN: Hiển thị title, price và category_name của từng cuốn sách. 
SELECT B.`Title`, B.`Price`, C.`Category_name`
FROM `book` B
INNER JOIN `category` C ON C.`Category_Id` = B. `Category_Id`;


-- ORDER BY & LIMIT: Lấy thông tin 2 cuốn sách có giá (price) cao nhất, sắp 
-- xế p giảm dần.
SELECT * FROM `book`
ORDER BY `Price` DESC
LIMIT 2;

-- GROUP BY & HAVING: Thống kê số lượng sách theo từng thể loại, chỉ hiển 
-- thị thể loại có từ 2 cuốn sách trở lên.

SELECT B.`Category_Id`, COUNT(*) AS `Số lượng`
FROM `book` B
GROUP BY B.`Category_Id`
HAVING COUNT(*) >= 2;
-- Scalar Subquery: Tìm những cuốn sách có giá cao hơn mức giá trung bình 
-- của toàn bộ cửa hàng. 

SELECT `Book_id`, `Price` FROM `book`
WHERE `Price` > (SELECT AVG(`Price`) FROM `book`);

-- IN Operator Subquery: Liệt kê thông tin các cuốn sách đã từng được đặt 
-- hàng ít nhất một lần.

SELECT B.`Book_id` FROM `book`B
WHERE B. `Book_id` IN (SELECT `Book_id` FROM `bookorder`);


-- Correlated Subquery: Tìm những cuốn sách có mức giá cao nhất trong chính 
-- thể loại của chúng.

SELECT B.`Title`, B. `Price`
FROM `book` B
WHERE `Price` = (SELECT MAX(`Price`)
				 FROM `book` B1
                 WHERE B1. `Category_Id` = B.`Category_Id`)
GROUP BY B.`Title`, B. `Price`;
