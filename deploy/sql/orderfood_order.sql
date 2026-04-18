/*
    Source Server Type    : MySQL
    Source Server Version : 80028
    Source Host           : 127.0.0.1:33069
    Source Schema         : orderfood_order

    Target Server Type    : MySQL
    Target Server Version : 80028
    File Encoding         : 65001

    Date: 03/30/2026 17:15:38
*/

SET NAMES utf8mb4;
SET FOREIGN_KEY_CHECKS = 0;

-- ----------------------------
-- 订单表 orders 结构
-- ----------------------------
DROP TABLE IF EXISTS `orders`;
CREATE TABLE orders (
    id BIGSERIAL PRIMARY KEY,
    uuid UUID DEFAULT gen_random_uuid() UNIQUE,
    order_no VARCHAR(32) UNIQUE NOT NULL,        -- 业务订单号（如 DD202603290001）
    user_id BIGINT NOT NULL REFERENCES users(id),
    store_id BIGINT NOT NULL REFERENCES stores(id),
    table_number VARCHAR(20),                    -- 桌号（堂食时使用）
    order_type SMALLINT NOT NULL,                -- 类型：1外卖 2堂食 3到店自取
    order_status SMALLINT NOT NULL DEFAULT 1,    -- 状态码：1:待支付 2:待接单（已支付） 3:备餐中 4:待取餐/配送中 5:已完成 6:已取消 7:退款中 8:已退款
    people_count INT DEFAULT 1,                  -- 就餐人数（堂食）
    total_amount DECIMAL(10,2) NOT NULL,         -- 订单原总金额（菜品原价总和）
    promotion_detail JSONB,                      -- 优惠详情（优惠券ID、活动等）
    discount_amount DECIMAL(10,2) DEFAULT 0,     -- 优惠总金额
    actual_amount DECIMAL(10,2) NOT NULL,        -- 实付金额 = total_amount - discount_amount
    paid_time TIMESTAMPTZ,                       -- 支付时间
    payment_method SMALLINT,                     -- 支付方式：1微信 2支付宝 3余额 4现金
    order_time TIMESTAMPTZ NOT NULL DEFAULT NOW(),-- 下单时间
    accept_time TIMESTAMPTZ,                     -- 商家接单时间
    ready_time TIMESTAMPTZ,                      -- 备餐完成时间
    delivery_time TIMESTAMPTZ,                   -- 配送/取餐时间
    complete_time TIMESTAMPTZ,                   -- 订单完成时间
    cancel_time TIMESTAMPTZ,                     -- 取消时间
    cancel_reason VARCHAR(255),                  -- 取消原因
    remark VARCHAR(255),                         -- 用户备注
    delivery_address_id BIGINT REFERENCES addresses(id), -- 配送地址ID
    delivery_address_snapshot JSONB,             -- 地址快照（防止修改）
    pickup_code VARCHAR(20),                     -- 取餐码（自取/堂食）
    estimated_wait_time INT,                     -- 预计等待分钟数
    created_at TIMESTAMPTZ DEFAULT NOW(),
    updated_at TIMESTAMPTZ DEFAULT NOW()
);

-- ----------------------------
-- 订单项表 order_items 结构
-- ----------------------------
DROP TABLE IF EXISTS `order_items`;
CREATE TABLE order_items (
    id BIGSERIAL PRIMARY KEY,
    uuid UUID DEFAULT gen_random_uuid() UNIQUE,
    order_id BIGINT NOT NULL REFERENCES orders(id) ON DELETE CASCADE,
    dish_id BIGINT NOT NULL REFERENCES dishes(id),    -- 关联菜品ID（用于统计）
    dish_name VARCHAR(100) NOT NULL,                  -- 菜品名称快照
    quantity INT NOT NULL,                            -- 数量
    unit_price DECIMAL(10,2) NOT NULL,                -- 下单时单价
    subtotal DECIMAL(10,2) NOT NULL,                  -- 小计 = unit_price * quantity
    specifications JSONB,                             -- 规格快照（如 {"辣度":"中辣"}）
    created_at TIMESTAMPTZ DEFAULT NOW()
);

SET FOREIGN_KEY_CHECKS = 1;
