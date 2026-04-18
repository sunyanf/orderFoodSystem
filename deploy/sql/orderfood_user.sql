/*
 Navicat MySQL Data Transfer

 Source Server         : orderfood
 Source Server Type    : MySQL
 Source Server Version : 80028
 Source Host           : 127.0.0.1:33069
 Source Schema         : orderfood_user

 Target Server Type    : MySQL
 Target Server Version : 80028
 File Encoding         : 65001

 Date: 10/03/2022 17:15:38
*/

SET NAMES utf8mb4;
SET FOREIGN_KEY_CHECKS = 0;

-- ----------------------------
-- 用户表 users 结构
-- ----------------------------
DROP TABLE IF EXISTS `users`;
CREATE TABLE users (
    id BIGSERIAL PRIMARY KEY,                    -- 内部自增主键
    uuid UUID DEFAULT gen_random_uuid() UNIQUE,  -- 对外唯一标识
    username VARCHAR(50) UNIQUE NOT NULL,        -- 登录用户名
    password_hash VARCHAR(255) NOT NULL,         -- 密码哈希（bcrypt）
    nickname VARCHAR(100),                       -- 昵称（显示用）
    phone VARCHAR(20) UNIQUE,                    -- 手机号（可用于登录）
    wechat_openid VARCHAR(100) UNIQUE,           -- 微信 OpenID（用于一键登录）
    user_type SMALLINT DEFAULT 1,                -- 用户类型：1普通用户 2商家 3管理员
    gender SMALLINT DEFAULT 0,                   -- 性别：0未知 1男 2女
    birthday DATE,                               -- 生日
    balance DECIMAL(10,2) DEFAULT 0,             -- 账户余额
    points INT DEFAULT 0,                        -- 积分
    member_tier SMALLINT DEFAULT 1,              -- 会员等级：1普通 2白银 3黄金 4钻石
    invoice_address JSONB,                       -- 发票地址（JSON存储）
    avatar_url TEXT,                             -- 头像URL
    status SMALLINT DEFAULT 1,                   -- 状态：1正常 2冻结 3注销
    created_at TIMESTAMPTZ DEFAULT NOW(),        -- 创建时间
    updated_at TIMESTAMPTZ DEFAULT NOW()         -- 更新时间
);

-- ----------------------------
-- 地址表 addresses 结构
-- ----------------------------
DROP TABLE IF EXISTS `addresses`;
CREATE TABLE addresses (
    id BIGSERIAL PRIMARY KEY,
    uuid UUID DEFAULT gen_random_uuid() UNIQUE,
    user_id BIGINT NOT NULL REFERENCES users(id) ON DELETE CASCADE,
    receiver VARCHAR(50) NOT NULL,               -- 收货人姓名
    phone VARCHAR(20) NOT NULL,                  -- 收货人电话
    province VARCHAR(30),                        -- 省
    city VARCHAR(30),                            -- 市
    district VARCHAR(30),                        -- 区
    longitude DECIMAL(10,7),                     -- 经度
    latitude DECIMAL(10,7),                      -- 纬度
    detail VARCHAR(100),                         -- 详细地址
    is_default BOOLEAN DEFAULT false,            -- 是否默认地址
    address_type SMALLINT DEFAULT 1,             -- 类型：1收货地址 2发票地址
    created_at TIMESTAMPTZ DEFAULT NOW(),
    updated_at TIMESTAMPTZ DEFAULT NOW()
);

-- -----------------------------
-- 收藏店铺 favorite_restaurants 结构
-- -----------------------------
DROP TABLE IF EXISTS `favorite_restaurants`;
CREATE TABLE favorite_restaurants (
    id BIGSERIAL PRIMARY KEY,
    uuid UUID DEFAULT gen_random_uuid() UNIQUE,
    user_id BIGINT NOT NULL REFERENCES users(id) ON DELETE CASCADE,
    store_id BIGINT NOT NULL REFERENCES stores(id) ON DELETE CASCADE,
    created_at TIMESTAMPTZ DEFAULT NOW(),
    UNIQUE(user_id, store_id)
);

-- ----------------------------
-- 收藏菜品 favorite_dishes 结构
-- ----------------------------
DROP TABLE IF EXISTS `favorite_dishes`;
CREATE TABLE favorite_dishes (
    id BIGSERIAL PRIMARY KEY,
    uuid UUID DEFAULT gen_random_uuid() UNIQUE,
    user_id BIGINT NOT NULL REFERENCES users(id) ON DELETE CASCADE,
    dish_id BIGINT NOT NULL REFERENCES dishes(id) ON DELETE CASCADE,
    store_id BIGINT NOT NULL,                    -- 冗余字段，方便查询
    created_at TIMESTAMPTZ DEFAULT NOW(),
    UNIQUE(user_id, dish_id)
);

SET FOREIGN_KEY_CHECKS = 1;
