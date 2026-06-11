create database Session11;
create schema s11;
-- Tạo bảng products
create table s11.products (
      product_id SERIAL PRIMARY KEY,
      product_name VARCHAR(100),
      stock INT,
      price NUMERIC(10,2)
);

-- Tạo bảng orders
create table s11.orders (
        order_id SERIAL PRIMARY KEY,
        customer_name VARCHAR(100),
        total_amount NUMERIC(10,2),
        created_at TIMESTAMP DEFAULT NOW()
);

-- Tạo bảng order_items
create table s11.order_items (
         order_item_id SERIAL PRIMARY KEY,
         order_id INT REFERENCES s11.orders(order_id),
         product_id INT REFERENCES s11.products(product_id),
         quantity INT,
         subtotal NUMERIC(10,2)
);


insert into s11.products (product_name, stock, price)
values ('Laptop',3,500),
        ('Mouse',4,100);

TRUNCATE TABLE s11.order_items RESTART IDENTITY CASCADE;
TRUNCATE TABLE s11.orders RESTART IDENTITY CASCADE;
TRUNCATE TABLE s11.products RESTART IDENTITY CASCADE;

select *
from s11.products;

begin;

do
$$
    declare v_order_id int;
            v_stock_v1 int;
            v_stock_v2 int;
            v_price1 numeric;
            v_price2 numeric;
    begin
        -- Lấy giá và kiểm tra tồn kho
        select stock, price into v_stock_v1, v_price1
        from s11.products where product_id = 1;
        if v_stock_v1 < 2 then
            raise exception 'Sản phẩm ID=1 không đủ. Số lượng chỉ còn %', v_stock_v1;
        end if;

        select stock, price into v_stock_v2, v_price2
        from s11.products where product_id = 2;
        if v_stock_v2 < 1 then
            raise exception 'Sản phẩm ID=2 không đủ. Số lượng chỉ còn %', v_stock_v2;
        end if;

        -- Tạo đơn hàng với total_amount đúng ngay từ đầu
        insert into s11.orders (customer_name, total_amount, created_at)
        values ('Nguyen Van A', (v_price1 * 2 + v_price2 * 1), NOW())
        returning order_id INTO v_order_id;

        -- Thêm chi tiết đơn hàng
        insert into s11.order_items (order_id, product_id, quantity, subtotal)
        values (v_order_id, 1, 2, v_price1 * 2),
               (v_order_id, 2, 1, v_price2 * 1);  -- Sửa quantity từ 3 thành 1

        -- Cập nhật tồn kho
        update s11.products set stock = stock - 2 where product_id = 1;
        update s11.products set stock = stock - 1 where product_id = 2;

        -- Nếu thành công
        RAISE NOTICE 'Đặt hàng thành công! Order ID: %, Tổng tiền: %', v_order_id, (v_price1*2 + v_price2*1);
    end;

$$;

commit;

-- Kiểm tra kết quả
select * from s11.orders order by order_id desc limit 1;
select * from s11.order_items;

---------- giảm tồn kho xuống 0
-- Giảm tồn kho sản phẩm 1 xuống 0 (thiếu hàng)
UPDATE s11.products SET stock = 0 WHERE product_id = 1;

-- Kiểm tra lại tồn kho sau khi giảm
SELECT * FROM s11.products;

--- Nếu không có transaction. Khi không đủ hàng kết quả stock chạy về âm. Ngược lại chương trình sẽ dừng hiển thị thông báo