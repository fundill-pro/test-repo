-- ===== TPM 预算一期：建表 + 初始数据 + 菜单 =====

CREATE TABLE `budget_pool` (
    `id` BIGINT NOT NULL AUTO_INCREMENT,
    `name` VARCHAR(200) NOT NULL COMMENT '池名称',
    `brand_name` VARCHAR(100) DEFAULT NULL COMMENT '品牌',
    `region_name` VARCHAR(100) DEFAULT NULL COMMENT '区域',
    `channel_name` VARCHAR(100) DEFAULT NULL COMMENT '渠道',
    `expense_name` VARCHAR(200) DEFAULT NULL COMMENT '费用科目',
    `period_type` VARCHAR(20) NOT NULL COMMENT 'YEAR/QUARTER/MONTH',
    `period_value` VARCHAR(20) NOT NULL COMMENT '周期值',
    `total_amount` DECIMAL(20,4) NOT NULL COMMENT '总预算',
    `used_amount` DECIMAL(20,4) DEFAULT 0 COMMENT '已使用',
    `frozen_amount` DECIMAL(20,4) DEFAULT 0 COMMENT '已冻结',
    `over_ratio` DECIMAL(5,2) DEFAULT 10 COMMENT '可超预算%',
    `is_active` TINYINT(1) DEFAULT 1 COMMENT '是否启用',
    `created_time` DATETIME DEFAULT CURRENT_TIMESTAMP,
    `updated_time` DATETIME DEFAULT NULL ON UPDATE CURRENT_TIMESTAMP,
    PRIMARY KEY (`id`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COMMENT='预算池表';

CREATE TABLE `budget_log` (
    `id` BIGINT NOT NULL AUTO_INCREMENT,
    `pool_id` BIGINT NOT NULL COMMENT '预算池ID',
    `activity_id` BIGINT DEFAULT NULL COMMENT '活动ID',
    `type` VARCHAR(20) NOT NULL COMMENT 'FREEZE/UNFREEZE/DEDUCT/RELEASE',
    `amount` DECIMAL(20,4) NOT NULL,
    `before_amount` DECIMAL(20,4) NOT NULL COMMENT '操作前余额',
    `after_amount` DECIMAL(20,4) NOT NULL COMMENT '操作后余额',
    `created_time` DATETIME DEFAULT CURRENT_TIMESTAMP,
    PRIMARY KEY (`id`),
    KEY `idx_pool_id` (`pool_id`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COMMENT='预算流水表';

INSERT INTO `budget_pool` (`name`, `brand_name`, `region_name`, `channel_name`, `expense_name`, `period_type`, `period_value`, `total_amount`) VALUES
('华东-百威-KA-折扣费-Q1', '百威', '华东', 'KA商超', '折扣费', 'QUARTER', '2026-Q1', 5000000),
('华东-百威-KA-折扣费-Q2', '百威', '华东', 'KA商超', '折扣费', 'QUARTER', '2026-Q2', 4000000),
('华南-科罗娜-餐饮-促销费-Q2', '科罗娜', '华南', '餐饮', '促销费', 'QUARTER', '2026-Q2', 3000000),
('华北-哈尔滨-全渠道-陈列费-全年', '哈尔滨', '华北', NULL, '陈列费', 'YEAR', '2026', 8000000);

INSERT INTO `menu` (`name`, `path`, `icon`, `sort_order`)
SELECT '预算管理', '/budget', 'el-icon-money', 7
WHERE NOT EXISTS (SELECT 1 FROM `menu` WHERE `path` = '/budget');

INSERT INTO `role_menu` (`role_id`, `menu_id`)
SELECT r.id, m.id FROM `role` r, `menu` m
WHERE r.`code` = 'admin' AND m.`path` = '/budget'
AND NOT EXISTS (SELECT 1 FROM `role_menu` rm WHERE rm.`role_id` = r.id AND rm.`menu_id` = m.id);