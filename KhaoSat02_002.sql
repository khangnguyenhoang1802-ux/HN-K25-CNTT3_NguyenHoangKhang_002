-- PHẦN 1: Tạo CSDL và các bảng
create database cinema_management;
use cinema_management;

-- Mô tả cấu trúc các bảng:
-- 1. Bảng Movies (Phim)
create table movies (
    movie_id varchar(5) primary key,
    title varchar(150) not null unique,
    genre varchar(50) not null,
    duration int not null check (duration > 0),
    ticket_price decimal(10,2) not null,
    status varchar(20) default 'Coming Soon' not null
);

-- 2. Bảng Customers (Khách hàng)
create table customers (
    customer_id varchar(5) primary key,
    full_name varchar(100) not null,
    email varchar(100) not null unique,
    phone varchar(15) not null,
    customer_type varchar(50) not null
);

-- 3. Bảng Bookings (Đặt vé)
create table bookings (
    booking_id int primary key auto_increment,
    movie_id varchar(5) not null,
    customer_id varchar(5) not null,
    booking_date date not null,
    seat_number varchar(10),
    foreign key (movie_id) references movies(movie_id),
	foreign key (customer_id) references customers(customer_id)
);

-- 4. Bảng Payments (Thanh toán)
create table payments (
    payment_id int primary key auto_increment,
    booking_id int not null,
    amount decimal(10,2) not null,
    payment_method varchar(50) not null,
    foreign key (booking_id) references bookings(booking_id)
);

-- Thêm cột release_year (INT) vào bảng Movies.
alter table movies add release_year int;

-- PHẦN 2: Chèn dữ liệu và Thao tác
-- Chèn dữ liệu: 
-- 1. Bảng Movies 
insert into movies (movie_id, title, genre, duration, ticket_price, status, release_year) 
values	('V01', 'Lật Mặt 7', 'Gia đình', 138, 100000.00, 'Showing', 2024),
		('V02', 'Dune 2', 'Hành động', 166, 120000.00, 'Ended', 2024),
		('V03', 'Conan 27', 'Hoạt hình', 110, 90000.00, 'Showing', 2024),
		('V04', 'Mai', 'Tâm lý', 131, 100000.00, 'Ended', 2024),
		('V05', 'Joker 2', 'Tâm lý', 138, 150000.00, 'Showing', 2024);

-- 2. Bảng Customers
insert into customers (customer_id, full_name, email, phone, customer_type) 
values	('C01', 'Phạm Minh Tuấn', 'tuan.pm@gmail.com', '0912223344', 'VIP'),
		('C02', 'Nguyễn Thu Thủy', 'thuy.nt@gmail.com', '0987778899', 'Standard'),
		('C03', 'Trần Trung Kiên', 'kien.tt@gmail.com', '0944556677', 'Student'),
		('C04', 'Hoàng Bảo Yến', 'yen.hb@gmail.com', '0966112233', 'Standard'),
		('C05', 'Ngô Quang Huy', 'huy.nq@gmail.com', '0977889900', 'VIP');

-- 3. Bảng Bookings
insert into bookings (movie_id, customer_id, booking_date, seat_number) 
values	('V01', 'C01', '2025-11-10', 'A12'),
		('V03', 'C03', '2025-11-12', 'B05'),
		('V05', 'C05', '2025-11-15', 'F01'),
		('V01', 'C02', '2025-12-01', 'A13'),
		('V03', 'C01', '2025-12-05', 'C10'),
		('V05', 'C04', '2025-12-10', 'G08');

-- 4. Bảng Payments
insert into payments (booking_id, amount, payment_method) 
values	(1, 100000.00, 'Ví điện tử'),
		(2, 90000.00, 'Tiền mặt'),
		(3, 150000.00, 'Thẻ');

-- Thao tác:
-- Cập nhật customer_type của khách hàng 'C02' thành 'VIP'
update customers
set customer_type = 'VIP'
where customer_id = 'C02';

-- Giảm giá vé (ticket_price) đi 5% cho các phim thuộc thể loại 'Tâm lý'.
set sql_safe_updates = 0;
update movies
set ticket_price = ticket_price - (ticket_price * 0.05)
where genre = 'Tâm lý';

-- Xóa các thanh toán (Payments) có số tiền nhỏ hơn 100,000.
delete from payments
where amount < 100000;

-- Cập nhật status của các phim sản xuất trước năm 2024 thành 'Ended'.
update movies
set status = 'Ended'
where release_year < 2024;

-- Cập nhật seat_number thành 'S00' cho khách 'C01' mượn trong tháng 11/2025 mà chưa có số ghế.
update bookings 
set seat_number = 'S00' 
where 	customer_id = 'C01' 
		and booking_date between '2025-11-01' and '2025-11-30' 
		and seat_number is null or seat_number = '';
        
-- PHẦN 3: Truy vấn dữ liệu
-- Cơ bản:
-- 1. Liệt kê phim có giá vé từ 80,000 đến 120,000
select movie_id, title, genre, duration, ticket_price, status, release_year 
from movies
where ticket_price between 80000 and 120000;

-- 2. Lấy full_name, email của khách hàng họ 'Nguyễn'.
select full_name, email
from customers
where full_name like 'Nguyễn%';

-- 3. Hiển thị title, genre, sắp xếp theo duration giảm dần.
select title, genre
from movies
order by duration desc;

-- 4. Lấy ra 3 bộ phim mới nhất (theo release_year).
select movie_id, title, genre, duration, ticket_price, status, release_year 
from movies 
order by release_year desc 
limit 3;

-- 5. Hiển thị đơn đặt vé diễn ra trong tháng 11/2025.
select movie_id, customer_id, booking_date, seat_number 
from bookings
where booking_date LIKE '2025-11%';

-- 6. Tìm phim có tên bắt đầu bằng 'L' hoặc kết thúc bằng 'i'.
select movie_id, title, genre, duration, ticket_price, status, release_year 
from movies
where title like 'L%' or title like '%i';

-- 7. Lấy đơn đặt vé từ ngày '2025-11-01' đến '2025-12-15'.
select movie_id, customer_id, booking_date, seat_number 
from bookings 
where booking_date between '2025-11-01' and '2025-12-15';

-- 8. Sắp xếp danh sách khách hàng theo tên (A-Z).
select customer_id, full_name, email, phone, customer_type
from customers
order by full_name asc;

-- Nâng cao:
-- 1. Hiển thị thông tin đặt vé của khách hàng loại 'VIP'
select b.movie_id, c.customer_id, b.booking_date, b.seat_number
from bookings b
join customers c on b.customer_id = c.customer_id
where customer_type = 'VIP';

-- 2. Thống kê mỗi thể loại có bao nhiêu bộ phim.
select genre, count(genre) as movie_count 
from movies 
group by genre;

-- 3. Liệt kê khách hàng và tổng số lần đặt vé (hiển thị cả người chưa đặt).
select c.full_name, count(b.booking_id) as total_bookings 
from customers c 
left join bookings b on c.customer_id = b.customer_id 
group by c.customer_id, c.full_name;

-- 4. Tìm các bộ phim chưa từng được đặt vé.
select movie_id, title, genre, duration, ticket_price, status, release_year 
from movies 
where movie_id not in (
	select movie_id 
    from bookings
    );

-- 5. Tính tổng số tiền mỗi khách đã thanh toán.


-- 6. Hiển thị tên khách đã đặt trên 2 bộ phim khác nhau.


-- 7. Tìm khách đã đặt phim có giá vé cao nhất.
select c.full_name 
from customers c 
join bookings b on c.customer_id = b.customer_id 
join movies m on b.movie_id = m.movie_id 
where m.ticket_price = (
	select max(ticket_price) 
    from movies
    );

-- 8. Liệt kê phim 'Hành động' đã được đặt vé ít nhất 1 lần. 
select m.movie_id, m.title, m.genre, m.duration, m.ticket_price, m.status, m.release_year
from movies m 
join bookings b on m.movie_id = b.movie_id 
where m.genre = 'Hành động';
