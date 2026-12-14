-- =====================================================================
-- 任务日志表 task_record / task_record_his 建表脚本
-- 用途：专门记录 jobInfo 生成的任务运行日志
--   1) 未完成 taskInfo 的日志先写入 task_record
--   2) taskInfo 归档到 task_info_history 时，通过 recordHistory 同事务把
--      task_record 中 task_id = taskId 的日志迁入 task_record_his 并删除主表行
-- 字段说明：task_id 存 taskId 字符串（与 task_info.id 对应），并非 task_info.task_no
-- 目标库：deer_wcs_java（生产）/ deer_wcs_xj（开发）
-- 创建日期：2026-12-04
-- =====================================================================

-- ---------------------------------------------------------------------
-- 一、主表：任务日志表
-- ---------------------------------------------------------------------
DROP TABLE IF EXISTS `task_record`;
CREATE TABLE `task_record` (
  `task_record_id`   bigint(20) UNSIGNED NOT NULL AUTO_INCREMENT COMMENT '日志ID',
  `task_id`         varchar(50)  NOT NULL DEFAULT '' COMMENT '任务ID（关联 task_info.id，存 taskId 字符串）',
  `job_info_id`     bigint(20)   DEFAULT NULL COMMENT '生成该日志的 job_info 主键',
  `record_type`      varchar(50)  DEFAULT NULL COMMENT '日志类型：task_step 任务步骤 / job_run 调度运行 / task_error 异常',
  `content`         longtext     COMMENT '日志内容（异常堆栈/操作描述）',
  `create_time`     varchar(50)  DEFAULT NULL COMMENT '日志时间 yyyy-MM-dd HH:mm:ss（字符串存储，与 bill_record 一致）',
  `create_user_id`  bigint(20)   DEFAULT NULL COMMENT '操作人ID',
  `create_user_name` varchar(50) DEFAULT NULL COMMENT '操作人（系统写 SYS）',
  PRIMARY KEY (`task_record_id`) USING BTREE,
  KEY `idx_task_id`    (`task_id`),
  KEY `idx_job_info_id` (`job_info_id`),
  KEY `idx_create_time` (`create_time`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8 COLLATE=utf8_general_ci COMMENT='任务日志表（jobInfo 生成）';

-- ---------------------------------------------------------------------
-- 二、归档表：任务日志归档表（结构与主表一致）
-- 注意：主键不自增，取主表 task_record_id，避免 INSERT ... SELECT 冲突
-- ---------------------------------------------------------------------
DROP TABLE IF EXISTS `task_record_his`;
CREATE TABLE `task_record_his` (
  `task_record_id`   bigint(20) UNSIGNED NOT NULL COMMENT '日志ID（取自主表）',
  `task_id`         varchar(50)  NOT NULL DEFAULT '' COMMENT '任务ID',
  `job_info_id`     bigint(20)   DEFAULT NULL COMMENT 'job_info 主键',
  `record_type`     varchar(50)  DEFAULT NULL COMMENT '日志类型',
  `content`         longtext     COMMENT '日志内容',
  `create_time`     varchar(50)  DEFAULT NULL COMMENT '日志时间',
  `create_user_id`  bigint(20)   DEFAULT NULL COMMENT '操作人ID',
  `create_user_name` varchar(50) DEFAULT NULL COMMENT '操作人',
  PRIMARY KEY (`task_record_id`) USING BTREE,
  KEY `idx_task_id`    (`task_id`),
  KEY `idx_job_info_id` (`job_info_id`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8 COLLATE=utf8_general_ci COMMENT='任务日志归档表';

-- =====================================================================
-- 附：若目标库已存在旧版（含 task_no 列）表，改用以下增量变更脚本
-- =====================================================================
-- ALTER TABLE `task_record`
--   CHANGE COLUMN `task_no` `task_id` varchar(50) NOT NULL DEFAULT '' COMMENT '任务ID（关联 task_info.id，存 taskId 字符串）';
-- ALTER TABLE `task_record` DROP INDEX `idx_task_no`, ADD INDEX `idx_task_id` (`task_id`);
-- ALTER TABLE `task_record_his`
--   CHANGE COLUMN `task_no` `task_id` varchar(50) NOT NULL DEFAULT '' COMMENT '任务ID';
-- ALTER TABLE `task_record_his` DROP INDEX `idx_task_no`, ADD INDEX `idx_task_id` (`task_id`);
