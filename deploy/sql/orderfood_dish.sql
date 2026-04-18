/*
 Navical MySQL Data Transfer

    Source Server         : orderfood
    Source Server Type    : MySQL
    Source Server Version : 80028
    Source Host           : 127.0.0.1:33069
    Source Schema         : orderfood_dish

    Target Server Type    : MySQL
    Target Server Version : 80028
    File Encoding         : 65001

    Date: 03/30/2026 17:15:38
*/

SET NAMES utf8mb4;
SET FOREIGN_KEY_CHECKS = 0;

-- ----------------------------
-- 菜品表 dishes 结构
-- ----------------------------
DROP TABLE IF EXISTS `dishes`;
CREATE TABLE `dishes` (
    `id` BIGSERIAL PRIMARY KEY,
    `uuid` UUID DEFAULT gen_random_uuid() UNIQUE,
    `store_id` BIGINT NOT NULL REFERENCES stores(id) ON DELETE CASCADE,
    `name` VARCHAR(100) NOT NULL COMMENT `菜品名称`
    `type` SMALLINT DEFAULT 1 COMMENT `预留类型（1普通，套餐已独立表）`
    `description` TEXT COMMENT `菜品描述`
    `inventory` INT DEFAULT -1 COMMENT `库存（-1表示无限）`
    `main_image` VARCHAR(255) COMMENT `主图URL`
    `images` TEXT[] COMMENT `多张详情图`
    `sales_count` INT DEFAULT 0 COMMENT `总销量`
    `monthly_sales` INT DEFAULT 0 COMMENT `月销量`
    `weight` VARCHAR(50) COMMENT `分量描述（如 约500g）`
    `price` DECIMAL(10,2) NOT NULL COMMENT `原价`
    `discount_price` DECIMAL(10,2) COMMENT `折扣价（为空则无折扣）`
    `unit` VARCHAR(10) DEFAULT '份' COMMENT `单位`
    `min_purchase` INT DEFAULT 1 COMMENT `最小起购量`
    `max_purchase` INT DEFAULT 0 COMMENT `限购量（0不限购）`
    `tags` TEXT[] COMMENT `标签数组（如 ['辣','推荐']）`
    `is_hidden` BOOLEAN DEFAULT false COMMENT `是否隐藏（管理端手动隐藏）`
    `status` SMALLINT DEFAULT 1 COMMENT `状态：1上架 2下架 3售罄`
    `sort_order` INT DEFAULT 0 COMMENT `排序权重（小值靠前）`
    `created_at` TIMESTAMPTZ DEFAULT NOW(),
    `updated_at` TIMESTAMPTZ DEFAULT NOW()
);ENGINE=InnoDB AUTO_INCREMENT=42 DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_general_ci COMMENT='菜品表';

-- ----------------------------
-- 菜品分类表 dish_categories 结构
-- ----------------------------
DROP TABLE IF EXISTS `dish_categories`;
CREATE TABLE dish_categories (
    id BIGSERIAL PRIMARY KEY,
    uuid UUID DEFAULT gen_random_uuid() UNIQUE,
    store_id BIGINT NOT NULL REFERENCES stores(id) ON DELETE CASCADE,
    name VARCHAR(50) NOT NULL,                   -- 分类名称
    description TEXT,                            -- 描述
    sort_order INT DEFAULT 0,
    created_at TIMESTAMPTZ DEFAULT NOW(),
    updated_at TIMESTAMPTZ DEFAULT NOW()
);

-- ----------------------------
-- 菜品规格表 specs 结构
-- ----------------------------
DROP TABLE IF EXISTS `specs`;
CREATE TABLE specs (
    id BIGSERIAL PRIMARY KEY,
    uuid UUID DEFAULT gen_random_uuid() UNIQUE,
    store_id BIGINT NOT NULL REFERENCES stores(id) ON DELETE CASCADE,
    spec_name VARCHAR(50) NOT NULL,               -- 规格名称（如“份量”）
    sort_order INT DEFAULT 0,                     -- 排序
    created_at TIMESTAMPTZ DEFAULT NOW(),
    updated_at TIMESTAMPTZ DEFAULT NOW()
);

-- ----------------------------
-- 菜品规格值表 spec_values 结构
-- ----------------------------
DROP TABLE IF EXISTS `spec_values`;
CREATE TABLE spec_values (
    id BIGSERIAL PRIMARY KEY,
    uuid UUID DEFAULT gen_random_uuid() UNIQUE,
    spec_id BIGINT NOT NULL REFERENCES specs(id) ON DELETE CASCADE,
    value_name VARCHAR(50) NOT NULL,              -- 规格值（如“大份”）
    extra_price DECIMAL(10,2) DEFAULT 0,          -- 全局加价（可被商品覆盖）
    stock_factor DECIMAL(5,2) DEFAULT 1,          -- 库存消耗因子（如大份消耗2）
    sort_order INT DEFAULT 0,
    created_at TIMESTAMPTZ DEFAULT NOW(),
    updated_at TIMESTAMPTZ DEFAULT NOW()
);

-- ----------------------------
-- 菜品规格关联表 dish_specs 结构
-- ----------------------------
DROP TABLE IF EXISTS `dish_specs`;
CREATE TABLE dish_specs (
    id BIGSERIAL PRIMARY KEY,
    uuid UUID DEFAULT gen_random_uuid() UNIQUE,
    dish_id BIGINT NOT NULL REFERENCES dishes(id) ON DELETE CASCADE,
    spec_value_id BIGINT NOT NULL REFERENCES spec_values(id) ON DELETE CASCADE,
    extra_price DECIMAL(10,2) DEFAULT 0,          -- 该商品下此规格的额外加价
    stock_factor DECIMAL(5,2) DEFAULT 1,          -- 该商品下此规格的库存消耗因子
    UNIQUE(dish_id, spec_value_id)
);

-- ----------------------------
-- 菜品套餐表 combos 结构
-- ----------------------------
DROP TABLE IF EXISTS `combos`;
CREATE TABLE combos (
    id BIGSERIAL PRIMARY KEY,
    uuid UUID DEFAULT gen_random_uuid() UNIQUE,
    store_id BIGINT NOT NULL REFERENCES stores(id) ON DELETE CASCADE,
    name VARCHAR(100) NOT NULL,                   -- 套餐名称
    price DECIMAL(10,2) NOT NULL,                 -- 套餐售价
    description TEXT,                             -- 套餐描述
    photos TEXT[],                                -- 套餐图片数组
    status SMALLINT DEFAULT 1,                    -- 状态：1上架 2下架
    sort_order INT DEFAULT 0,
    created_at TIMESTAMPTZ DEFAULT NOW(),
    updated_at TIMESTAMPTZ DEFAULT NOW()
);

-- ----------------------------
-- 菜品套餐关联表 combo_items 结构
-- ----------------------------
DROP TABLE IF EXISTS `combo_items`;
CREATE TABLE combo_items (
    id BIGSERIAL PRIMARY KEY,
    uuid UUID DEFAULT gen_random_uuid() UNIQUE,
    combo_id BIGINT NOT NULL REFERENCES combos(id) ON DELETE CASCADE,
    dish_id BIGINT NOT NULL REFERENCES dishes(id),
    spec_value_id BIGINT REFERENCES spec_values(id), -- 指定该商品使用的规格（可选）
    quantity INT NOT NULL,                            -- 该商品在套餐中的份数
    sort_order INT DEFAULT 0,
    created_at TIMESTAMPTZ DEFAULT NOW(),
    UNIQUE(combo_id, dish_id, spec_value_id)
);

SET FOREIGN_KEY_CHECKS = 1;
