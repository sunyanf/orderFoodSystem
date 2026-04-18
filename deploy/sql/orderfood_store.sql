/*
 Navicat MySQL Data Transfer

 Source Server         : orderfood
 Source Server Type    : MySQL
 Source Server Version : 80028
 Source Host           : 127.0.0.1:33069
 Source Schema         : orderfood_store

 Target Server Type    : MySQL
 Target Server Version : 80028
 File Encoding         : 65001

 Date: 10/03/2022 17:15:38
*/

SET NAMES utf8mb4;
SET FOREIGN_KEY_CHECKS = 0;

-- ----------------------------
-- 商家表 stores 结构
-- ----------------------------
DROP TABLE IF EXISTS `stores`;
CREATE TABLE stores (
    id BIGSERIAL PRIMARY KEY,
    uuid UUID DEFAULT gen_random_uuid() UNIQUE,
    name VARCHAR(100) NOT NULL,                  -- 商家名称
    password_hash VARCHAR(255) NOT NULL,         -- 登录密码哈希
    introduction TEXT,                           -- 商家简介
    phone VARCHAR(20),                           -- 联系电话
    province VARCHAR(30),                        -- 省
    city VARCHAR(30),                            -- 市
    district VARCHAR(30),                        -- 区
    longitude DECIMAL(10,7),                     -- 经度（用于LBS）
    latitude DECIMAL(10,7),                      -- 纬度
    address VARCHAR(200),                        -- 详细地址
    business_hours VARCHAR(100),                 -- 营业时间（如 09:00-21:00）
    queue_switch BOOLEAN DEFAULT false,          -- 排队开关：true开启
    avg_rating DECIMAL(2,1) DEFAULT 0,           -- 平均评分（0.0~5.0）
    avg_cost DECIMAL(10,2),                      -- 人均消费
    min_delivery_amount DECIMAL(10,2) DEFAULT 0, -- 起送价
    delivery_fee DECIMAL(10,2) DEFAULT 0,        -- 配送费
    photos TEXT[],                               -- 店铺照片数组
    is_takeout BOOLEAN DEFAULT true,             -- 外卖开关
    store_type SMALLINT DEFAULT 1,               -- 商家类型：1餐厅 2快餐 3奶茶店...
    status SMALLINT DEFAULT 1,                   -- 状态：1营业中 2暂停营业 3已关店
    created_at TIMESTAMPTZ DEFAULT NOW(),
    updated_at TIMESTAMPTZ DEFAULT NOW()
);

-- ----------------------------
-- 桌位表 tables 结构
-- ----------------------------
DROP TABLE IF EXISTS `tables`;
CREATE TABLE tables (
    id BIGSERIAL PRIMARY KEY,
    uuid UUID DEFAULT gen_random_uuid() UNIQUE,
    store_id BIGINT NOT NULL REFERENCES stores(id) ON DELETE CASCADE,
    name VARCHAR(50) NOT NULL,                   -- 桌号/名称
    description TEXT,                            -- 描述（如“靠窗”）
    people_number INT DEFAULT 4,                 -- 建议人数
    order_id BIGINT REFERENCES orders(id),       -- 当前占用订单ID（可选）
    qr_code TEXT,                                -- 二维码（用于扫码点餐）
    created_at TIMESTAMPTZ DEFAULT NOW(),
    updated_at TIMESTAMPTZ DEFAULT NOW()
);

SET FOREIGN_KEY_CHECKS = 1;
