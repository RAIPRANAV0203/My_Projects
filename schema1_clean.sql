select order_id,order_item_id,count(*) from ecommerce.clean_orders group by order_id,order_item_id having count(*)>1;
alter table ecommerce.olist_order_items_dataset modify order_id varchar(40);
alter table ecommerce.olist_order_items_dataset modify order_item_id varchar(40);
alter table ecommerce.olist_order_items_dataset add primary key(order_id,order_item_id);
SHOW CREATE TABLE ecommerce.olist_order_items_dataset;
alter table ecommerce.olist_order_items_dataset modify order_item_id int not null;
alter table ecommerce.olist_order_payments_dataset modify order_id varchar(40);
show create table ecommerce.olist_order_payments_dataset;
alter table ecommerce.olist_order_payments_dataset modify order_id varchar(40) not null;
alter table ecommerce.olist_order_payments_dataset modify payment_value decimal(10,2);
alter table ecommerce.olist_order_payments_dataset modify payment_type varchar(40);
select order_id,payment_sequential,count(*) from ecommerce.olist_order_payments_dataset group by order_id,payment_sequential having count(*)>1;
alter table ecommerce.olist_order_payments_dataset add primary key(order_id,payment_sequential);
show create table ecommerce.olist_order_reviews_dataset;
alter table ecommerce.olist_order_reviews_dataset modify review_id varchar(40) not null;
alter table ecommerce.olist_order_reviews_dataset modify order_id varchar(40) not null;
alter table ecommerce.olist_order_reviews_dataset add primary key(review_id);
show create table ecommerce.olist_order_reviews_dataset