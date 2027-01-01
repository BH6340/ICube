USE `icube_db`;
-- MySQL dump 10.13  Distrib 8.0.46, for Linux (x86_64)
--
-- Host: localhost    Database: icube_db
-- ------------------------------------------------------
-- Server version	8.0.46

/*!40101 SET @OLD_CHARACTER_SET_CLIENT=@@CHARACTER_SET_CLIENT */;
/*!40101 SET @OLD_CHARACTER_SET_RESULTS=@@CHARACTER_SET_RESULTS */;
/*!40101 SET @OLD_COLLATION_CONNECTION=@@COLLATION_CONNECTION */;
/*!50503 SET NAMES utf8mb4 */;
/*!40103 SET @OLD_TIME_ZONE=@@TIME_ZONE */;
/*!40103 SET TIME_ZONE='+00:00' */;
/*!40014 SET @OLD_UNIQUE_CHECKS=@@UNIQUE_CHECKS, UNIQUE_CHECKS=0 */;
/*!40014 SET @OLD_FOREIGN_KEY_CHECKS=@@FOREIGN_KEY_CHECKS, FOREIGN_KEY_CHECKS=0 */;
/*!40101 SET @OLD_SQL_MODE=@@SQL_MODE, SQL_MODE='NO_AUTO_VALUE_ON_ZERO' */;
/*!40111 SET @OLD_SQL_NOTES=@@SQL_NOTES, SQL_NOTES=0 */;

--
-- Table structure for table `accounts_user`
--

DROP TABLE IF EXISTS `accounts_user`;
/*!40101 SET @saved_cs_client     = @@character_set_client */;
/*!50503 SET character_set_client = utf8mb4 */;
CREATE TABLE `accounts_user` (
  `id` bigint NOT NULL AUTO_INCREMENT,
  `password` varchar(128) NOT NULL,
  `last_login` datetime(6) DEFAULT NULL,
  `is_superuser` tinyint(1) NOT NULL,
  `is_staff` tinyint(1) NOT NULL,
  `is_active` tinyint(1) NOT NULL,
  `date_joined` datetime(6) NOT NULL,
  `email` varchar(254) NOT NULL,
  `username` varchar(60) NOT NULL,
  `bio` longtext NOT NULL,
  `image` varchar(100) DEFAULT NULL,
  PRIMARY KEY (`id`),
  UNIQUE KEY `email` (`email`),
  UNIQUE KEY `accounts_user_username_6088629e_uniq` (`username`)
) ENGINE=InnoDB AUTO_INCREMENT=18 DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_0900_ai_ci;
/*!40101 SET character_set_client = @saved_cs_client */;

--
-- Dumping data for table `accounts_user`
--

LOCK TABLES `accounts_user` WRITE;
/*!40000 ALTER TABLE `accounts_user` DISABLE KEYS */;
INSERT INTO `accounts_user` VALUES (1,'pbkdf2_sha256$1200000$wwSqWroPaylmBPEEypn13v$wsXa3FcTXGAixXKlWvBK41XawV/8PlRan8Ikg/M8UgE=',NULL,0,0,1,'2026-05-11 13:04:43.160321','bh01@qq.com','bh01','这是bh01的测试简介','/media/avatars/admin_TvFlaQx.png'),(2,'pbkdf2_sha256$1200000$r3OXdjnkCUkkD8dsYwKvYI$tVLlEmIIgIzLbEuuQK2DNcQADpHDx2dNLaFx0jBC978=',NULL,0,0,1,'2026-05-11 14:58:32.159835','bh02@qq.com','bh02','这是bh02的简介','avatars/avatar_2_d43037d8_kARyCpc.svg'),(3,'pbkdf2_sha256$1200000$cJ7IS2DNMwk53YoArSUDWB$09KSEoIzAND7FptTUGF69r9Wfvn58LXDiUOYaa8Uq3U=',NULL,0,0,1,'2026-05-11 14:58:56.644541','bh03@qq.com','bh03','这是bh03的简介','avatars/avatar_3_599f7828_JWU26XE.svg'),(4,'pbkdf2_sha256$1200000$1U3JbJi7IJmftkdvH2cafI$KnEY+mhMfb+DHo9EadnmWPWuVq28sDswnhG/Ixxit8s=',NULL,0,0,1,'2026-05-11 14:59:20.745717','bh04@qq.com','bh04','这是bh04的简介','avatars/avatar_4_07eddaaf_WeeKHJx.svg'),(5,'pbkdf2_sha256$1200000$WRHGASrWYmCTFXQaZUwadz$N5eocKcaXp0pYcZnT07NhKqhsvi6OFje6EPCUWnO7uk=',NULL,0,0,1,'2026-05-11 19:11:36.539452','bh05@qq.com','bh05','魔方爱好者','avatars/avatar_5_42c5b22d_JMH7ua4.svg'),(6,'pbkdf2_sha256$1200000$okkHb5GNQKwfvBOnAQJ5de$oTBOGz7ODepDV/+iQKHXc8wnGcmzwO0FtbbmGwdt4I8=','2026-09-12 20:34:01.025637',1,1,1,'2026-05-12 08:26:47.622264','baihao6340@163.com','BH6340','ICube管理员','avatars/upload_avatar_91w1bkD.webp'),(7,'pbkdf2_sha256$1200000$RYFGlCvA1CDRxSNdklva6T$kXTRELt9ADjwvXRzQ7vBw4qlYiKkYsHbLDMtsdqHy7c=',NULL,0,0,1,'2026-05-12 10:31:45.718088','bh06@qq.com','bh06','','avatars/avatar_7_4a4a872f_GADdPGB.svg'),(8,'pbkdf2_sha256$1200000$DnUCKmEqnGwe6dgpusKgbv$dWypTxpzl3XsLQTHMtP2kVzzgSlZGrPXhDQvoFrI04I=',NULL,0,0,1,'2026-06-03 10:52:12.092033','bh06@163.com','bh06_1','','avatars/avatar_8_539a8195_i4KcIT3.svg'),(9,'pbkdf2_sha256$1200000$ftzQsmKyRLAeMfinPTKybA$HhvTRYfZhcto+EM0AkQcrw40kW595wOvrUz9i6d0/dY=',NULL,0,0,1,'2026-06-03 14:36:26.343585','bh07@qq.com','bh07','','avatars/avatar_9_f143219d_ZijIf6X.svg'),(10,'pbkdf2_sha256$1200000$jp60Dr1nt6eO4OfAqfD5Qv$yGPq7Od8NvPd5UZXv/PytTyviaCqWLBGPZFgB5vR06E=',NULL,0,0,1,'2026-06-03 14:54:47.046829','bh08@qq.com','bh08','新的个人介绍0817','avatars/upload_avatar_hmPz9pO.webp'),(11,'pbkdf2_sha256$1200000$HnHuO67UPNA3KGzqrdciHY$BEGRtyOatdrHIGDWKfQyC8zc2gE9HkTmxTtSBUUMtAM=',NULL,0,0,1,'2026-06-05 09:55:05.648601','user1@example.com','魔方小白','魔方爱好者，欢迎交流！','avatars/avatar_11_50d05158_tAG2QVH.svg'),(12,'pbkdf2_sha256$1200000$K4RZs6x8mUSPOBiwKYSfpG$m1sUeywn5sSlmRjpG9NYv9v/CLItOlun+BLJpCPab9M=',NULL,0,0,1,'2026-06-05 09:55:07.421317','user2@example.com','速拧大神','魔方爱好者，欢迎交流！','avatars/avatar_12_23b2b646_RidBlom.svg'),(13,'pbkdf2_sha256$1200000$NUI8BH6NjcYEnrSe8l5O4V$PR0PnTdasbMdgc3gewGRKWuk6CRdEaEkyoXrzhpLxSc=',NULL,0,0,1,'2026-06-05 09:55:09.104099','user3@example.com','公式收藏家','魔方爱好者，欢迎交流！','avatars/avatar_13_61701999_4yQ9tw8.svg'),(15,'pbkdf2_sha256$1200000$AWyslHhILW6eJAhu7XQPXC$HrQbn7QsET2D7UZvcwIY3sipNk/CDeMV8lIzNnAR1+M=',NULL,0,0,1,'2026-07-24 17:37:27.677024','test@test.com','testuser','',''),(16,'pbkdf2_sha256$1200000$Tiy7ilP3yPpw9fw0GJk0AQ$g1fcszaIBUFeZeSNCv4txXz/b20cpN1oaiOG3f/uOvE=',NULL,0,0,1,'2026-07-25 11:19:24.352279','testapi@test.com','testapi','','avatars/哲风壁纸卡通羊-可爱小羊.png'),(17,'pbkdf2_sha256$1200000$4eYotvsLOUT6KceXwGcLVX$HsB7VEl/kcMbvGhgJxxZE6vBlDWq0XecdYHgW576jog=',NULL,0,0,1,'2026-08-17 10:54:44.388962','bh007@qq.com','bh007','','avatars/upload_avatar.webp');
/*!40000 ALTER TABLE `accounts_user` ENABLE KEYS */;
UNLOCK TABLES;

--
-- Table structure for table `accounts_user_followers`
--

DROP TABLE IF EXISTS `accounts_user_followers`;
/*!40101 SET @saved_cs_client     = @@character_set_client */;
/*!50503 SET character_set_client = utf8mb4 */;
CREATE TABLE `accounts_user_followers` (
  `id` bigint NOT NULL AUTO_INCREMENT,
  `from_user_id` bigint NOT NULL,
  `to_user_id` bigint NOT NULL,
  PRIMARY KEY (`id`),
  UNIQUE KEY `accounts_user_followers_from_user_id_to_user_id_ad929616_uniq` (`from_user_id`,`to_user_id`),
  KEY `accounts_user_followers_to_user_id_6dddd47f_fk_accounts_user_id` (`to_user_id`),
  CONSTRAINT `accounts_user_follow_from_user_id_1e8ec42b_fk_accounts_` FOREIGN KEY (`from_user_id`) REFERENCES `accounts_user` (`id`),
  CONSTRAINT `accounts_user_followers_to_user_id_6dddd47f_fk_accounts_user_id` FOREIGN KEY (`to_user_id`) REFERENCES `accounts_user` (`id`)
) ENGINE=InnoDB AUTO_INCREMENT=14 DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_0900_ai_ci;
/*!40101 SET character_set_client = @saved_cs_client */;

--
-- Dumping data for table `accounts_user_followers`
--

LOCK TABLES `accounts_user_followers` WRITE;
/*!40000 ALTER TABLE `accounts_user_followers` DISABLE KEYS */;
INSERT INTO `accounts_user_followers` VALUES (3,2,1),(10,2,10),(2,3,1),(11,3,10),(8,5,1),(12,10,6);
/*!40000 ALTER TABLE `accounts_user_followers` ENABLE KEYS */;
UNLOCK TABLES;

--
-- Table structure for table `accounts_user_groups`
--

DROP TABLE IF EXISTS `accounts_user_groups`;
/*!40101 SET @saved_cs_client     = @@character_set_client */;
/*!50503 SET character_set_client = utf8mb4 */;
CREATE TABLE `accounts_user_groups` (
  `id` bigint NOT NULL AUTO_INCREMENT,
  `user_id` bigint NOT NULL,
  `group_id` int NOT NULL,
  PRIMARY KEY (`id`),
  UNIQUE KEY `accounts_user_groups_user_id_group_id_59c0b32f_uniq` (`user_id`,`group_id`),
  KEY `accounts_user_groups_group_id_bd11a704_fk_auth_group_id` (`group_id`),
  CONSTRAINT `accounts_user_groups_group_id_bd11a704_fk_auth_group_id` FOREIGN KEY (`group_id`) REFERENCES `auth_group` (`id`),
  CONSTRAINT `accounts_user_groups_user_id_52b62117_fk_accounts_user_id` FOREIGN KEY (`user_id`) REFERENCES `accounts_user` (`id`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_0900_ai_ci;
/*!40101 SET character_set_client = @saved_cs_client */;

--
-- Dumping data for table `accounts_user_groups`
--

LOCK TABLES `accounts_user_groups` WRITE;
/*!40000 ALTER TABLE `accounts_user_groups` DISABLE KEYS */;
/*!40000 ALTER TABLE `accounts_user_groups` ENABLE KEYS */;
UNLOCK TABLES;

--
-- Table structure for table `accounts_user_user_permissions`
--

DROP TABLE IF EXISTS `accounts_user_user_permissions`;
/*!40101 SET @saved_cs_client     = @@character_set_client */;
/*!50503 SET character_set_client = utf8mb4 */;
CREATE TABLE `accounts_user_user_permissions` (
  `id` bigint NOT NULL AUTO_INCREMENT,
  `user_id` bigint NOT NULL,
  `permission_id` int NOT NULL,
  PRIMARY KEY (`id`),
  UNIQUE KEY `accounts_user_user_permi_user_id_permission_id_2ab516c2_uniq` (`user_id`,`permission_id`),
  KEY `accounts_user_user_p_permission_id_113bb443_fk_auth_perm` (`permission_id`),
  CONSTRAINT `accounts_user_user_p_permission_id_113bb443_fk_auth_perm` FOREIGN KEY (`permission_id`) REFERENCES `auth_permission` (`id`),
  CONSTRAINT `accounts_user_user_p_user_id_e4f0a161_fk_accounts_` FOREIGN KEY (`user_id`) REFERENCES `accounts_user` (`id`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_0900_ai_ci;
/*!40101 SET character_set_client = @saved_cs_client */;

--
-- Dumping data for table `accounts_user_user_permissions`
--

LOCK TABLES `accounts_user_user_permissions` WRITE;
/*!40000 ALTER TABLE `accounts_user_user_permissions` DISABLE KEYS */;
/*!40000 ALTER TABLE `accounts_user_user_permissions` ENABLE KEYS */;
UNLOCK TABLES;

--
-- Table structure for table `auth_group`
--

DROP TABLE IF EXISTS `auth_group`;
/*!40101 SET @saved_cs_client     = @@character_set_client */;
/*!50503 SET character_set_client = utf8mb4 */;
CREATE TABLE `auth_group` (
  `id` int NOT NULL AUTO_INCREMENT,
  `name` varchar(150) NOT NULL,
  PRIMARY KEY (`id`),
  UNIQUE KEY `name` (`name`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_0900_ai_ci;
/*!40101 SET character_set_client = @saved_cs_client */;

--
-- Dumping data for table `auth_group`
--

LOCK TABLES `auth_group` WRITE;
/*!40000 ALTER TABLE `auth_group` DISABLE KEYS */;
/*!40000 ALTER TABLE `auth_group` ENABLE KEYS */;
UNLOCK TABLES;

--
-- Table structure for table `auth_group_permissions`
--

DROP TABLE IF EXISTS `auth_group_permissions`;
/*!40101 SET @saved_cs_client     = @@character_set_client */;
/*!50503 SET character_set_client = utf8mb4 */;
CREATE TABLE `auth_group_permissions` (
  `id` bigint NOT NULL AUTO_INCREMENT,
  `group_id` int NOT NULL,
  `permission_id` int NOT NULL,
  PRIMARY KEY (`id`),
  UNIQUE KEY `auth_group_permissions_group_id_permission_id_0cd325b0_uniq` (`group_id`,`permission_id`),
  KEY `auth_group_permissio_permission_id_84c5c92e_fk_auth_perm` (`permission_id`),
  CONSTRAINT `auth_group_permissio_permission_id_84c5c92e_fk_auth_perm` FOREIGN KEY (`permission_id`) REFERENCES `auth_permission` (`id`),
  CONSTRAINT `auth_group_permissions_group_id_b120cbf9_fk_auth_group_id` FOREIGN KEY (`group_id`) REFERENCES `auth_group` (`id`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_0900_ai_ci;
/*!40101 SET character_set_client = @saved_cs_client */;

--
-- Dumping data for table `auth_group_permissions`
--

LOCK TABLES `auth_group_permissions` WRITE;
/*!40000 ALTER TABLE `auth_group_permissions` DISABLE KEYS */;
/*!40000 ALTER TABLE `auth_group_permissions` ENABLE KEYS */;
UNLOCK TABLES;

--
-- Table structure for table `auth_permission`
--

DROP TABLE IF EXISTS `auth_permission`;
/*!40101 SET @saved_cs_client     = @@character_set_client */;
/*!50503 SET character_set_client = utf8mb4 */;
CREATE TABLE `auth_permission` (
  `id` int NOT NULL AUTO_INCREMENT,
  `name` varchar(255) NOT NULL,
  `content_type_id` int NOT NULL,
  `codename` varchar(100) NOT NULL,
  PRIMARY KEY (`id`),
  UNIQUE KEY `auth_permission_content_type_id_codename_01ab375a_uniq` (`content_type_id`,`codename`),
  CONSTRAINT `auth_permission_content_type_id_2f476e4b_fk_django_co` FOREIGN KEY (`content_type_id`) REFERENCES `django_content_type` (`id`)
) ENGINE=InnoDB AUTO_INCREMENT=149 DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_0900_ai_ci;
/*!40101 SET character_set_client = @saved_cs_client */;

--
-- Dumping data for table `auth_permission`
--

LOCK TABLES `auth_permission` WRITE;
/*!40000 ALTER TABLE `auth_permission` DISABLE KEYS */;
INSERT INTO `auth_permission` VALUES (1,'Can add log entry',1,'add_logentry'),(2,'Can change log entry',1,'change_logentry'),(3,'Can delete log entry',1,'delete_logentry'),(4,'Can view log entry',1,'view_logentry'),(5,'Can add permission',3,'add_permission'),(6,'Can change permission',3,'change_permission'),(7,'Can delete permission',3,'delete_permission'),(8,'Can view permission',3,'view_permission'),(9,'Can add group',2,'add_group'),(10,'Can change group',2,'change_group'),(11,'Can delete group',2,'delete_group'),(12,'Can view group',2,'view_group'),(13,'Can add content type',4,'add_contenttype'),(14,'Can change content type',4,'change_contenttype'),(15,'Can delete content type',4,'delete_contenttype'),(16,'Can view content type',4,'view_contenttype'),(17,'Can add session',5,'add_session'),(18,'Can change session',5,'change_session'),(19,'Can delete session',5,'delete_session'),(20,'Can view session',5,'view_session'),(21,'Can add 用户',6,'add_user'),(22,'Can change 用户',6,'change_user'),(23,'Can delete 用户',6,'delete_user'),(24,'Can view 用户',6,'view_user'),(25,'Can add 标签',13,'add_tag'),(26,'Can change 标签',13,'change_tag'),(27,'Can delete 标签',13,'delete_tag'),(28,'Can view 标签',13,'view_tag'),(29,'Can add 帖子',9,'add_post'),(30,'Can change 帖子',9,'change_post'),(31,'Can delete 帖子',9,'delete_post'),(32,'Can view 帖子',9,'view_post'),(33,'Can add 评论',7,'add_comment'),(34,'Can change 评论',7,'change_comment'),(35,'Can delete 评论',7,'delete_comment'),(36,'Can view 评论',7,'view_comment'),(37,'Can add comment like',8,'add_commentlike'),(38,'Can change comment like',8,'change_commentlike'),(39,'Can delete comment like',8,'delete_commentlike'),(40,'Can view comment like',8,'view_commentlike'),(41,'Can add post collect',10,'add_postcollect'),(42,'Can change post collect',10,'change_postcollect'),(43,'Can delete post collect',10,'delete_postcollect'),(44,'Can view post collect',10,'view_postcollect'),(45,'Can add post like',11,'add_postlike'),(46,'Can change post like',11,'change_postlike'),(47,'Can delete post like',11,'delete_postlike'),(48,'Can view post like',11,'view_postlike'),(49,'Can add 举报',12,'add_report'),(50,'Can change 举报',12,'change_report'),(51,'Can delete 举报',12,'delete_report'),(52,'Can view 举报',12,'view_report'),(53,'Can add 帖子标签',14,'add_posttag'),(54,'Can change 帖子标签',14,'change_posttag'),(55,'Can delete 帖子标签',14,'delete_posttag'),(56,'Can view 帖子标签',14,'view_posttag'),(57,'Can add 导航菜单',15,'add_navigationmenu'),(58,'Can change 导航菜单',15,'change_navigationmenu'),(59,'Can delete 导航菜单',15,'delete_navigationmenu'),(60,'Can view 导航菜单',15,'view_navigationmenu'),(61,'Can add formula collection',19,'add_formulacollection'),(62,'Can change formula collection',19,'change_formulacollection'),(63,'Can delete formula collection',19,'delete_formulacollection'),(64,'Can view formula collection',19,'view_formulacollection'),(65,'Can add cube category',16,'add_cubecategory'),(66,'Can change cube category',16,'change_cubecategory'),(67,'Can delete cube category',16,'delete_cubecategory'),(68,'Can view cube category',16,'view_cubecategory'),(69,'Can add formula tag',20,'add_formulatag'),(70,'Can change formula tag',20,'change_formulatag'),(71,'Can delete formula tag',20,'delete_formulatag'),(72,'Can view formula tag',20,'view_formulatag'),(73,'Can add formula tag relation',21,'add_formulatagrelation'),(74,'Can change formula tag relation',21,'change_formulatagrelation'),(75,'Can delete formula tag relation',21,'delete_formulatagrelation'),(76,'Can view formula tag relation',21,'view_formulatagrelation'),(77,'Can add formula',18,'add_formula'),(78,'Can change formula',18,'change_formula'),(79,'Can delete formula',18,'delete_formula'),(80,'Can view formula',18,'view_formula'),(81,'Can add cube state',17,'add_cubestate'),(82,'Can change cube state',17,'change_cubestate'),(83,'Can delete cube state',17,'delete_cubestate'),(84,'Can view cube state',17,'view_cubestate'),(85,'Can add product',25,'add_product'),(86,'Can change product',25,'change_product'),(87,'Can delete product',25,'delete_product'),(88,'Can view product',25,'view_product'),(89,'Can add order item',24,'add_orderitem'),(90,'Can change order item',24,'change_orderitem'),(91,'Can delete order item',24,'delete_orderitem'),(92,'Can view order item',24,'view_orderitem'),(93,'Can add order',23,'add_order'),(94,'Can change order',23,'change_order'),(95,'Can delete order',23,'delete_order'),(96,'Can view order',23,'view_order'),(97,'Can add cart',22,'add_cart'),(98,'Can change cart',22,'change_cart'),(99,'Can delete cart',22,'delete_cart'),(100,'Can view cart',22,'view_cart'),(101,'Can add product category',26,'add_productcategory'),(102,'Can change product category',26,'change_productcategory'),(103,'Can delete product category',26,'delete_productcategory'),(104,'Can view product category',26,'view_productcategory'),(105,'Can add 帖子图片',27,'add_postimage'),(106,'Can change 帖子图片',27,'change_postimage'),(107,'Can delete 帖子图片',27,'delete_postimage'),(108,'Can view 帖子图片',27,'view_postimage'),(109,'Can add timer record',28,'add_timerrecord'),(110,'Can change timer record',28,'change_timerrecord'),(111,'Can delete timer record',28,'delete_timerrecord'),(112,'Can view timer record',28,'view_timerrecord'),(113,'Can add 轮播图',29,'add_banner'),(114,'Can change 轮播图',29,'change_banner'),(115,'Can delete 轮播图',29,'delete_banner'),(116,'Can view 轮播图',29,'view_banner'),(117,'Can add 收货地址',30,'add_address'),(118,'Can change 收货地址',30,'change_address'),(119,'Can delete 收货地址',30,'delete_address'),(120,'Can view 收货地址',30,'view_address'),(121,'Can add 智能魔方设备',31,'add_smartcubedevice'),(122,'Can change 智能魔方设备',31,'change_smartcubedevice'),(123,'Can delete 智能魔方设备',31,'delete_smartcubedevice'),(124,'Can view 智能魔方设备',31,'view_smartcubedevice'),(125,'Can add 通知',32,'add_notification'),(126,'Can change 通知',32,'change_notification'),(127,'Can delete 通知',32,'delete_notification'),(128,'Can view 通知',32,'view_notification'),(129,'Can add 售后单',33,'add_aftersale'),(130,'Can change 售后单',33,'change_aftersale'),(131,'Can delete 售后单',33,'delete_aftersale'),(132,'Can view 售后单',33,'view_aftersale'),(133,'Can add 订单状态日志',34,'add_orderstatuslog'),(134,'Can change 订单状态日志',34,'change_orderstatuslog'),(135,'Can delete 订单状态日志',34,'delete_orderstatuslog'),(136,'Can view 订单状态日志',34,'view_orderstatuslog'),(137,'Can add 支付流水',35,'add_paymentrecord'),(138,'Can change 支付流水',35,'change_paymentrecord'),(139,'Can delete 支付流水',35,'delete_paymentrecord'),(140,'Can view 支付流水',35,'view_paymentrecord'),(141,'Can add 商品评价',36,'add_review'),(142,'Can change 商品评价',36,'change_review'),(143,'Can delete 商品评价',36,'delete_review'),(144,'Can view 商品评价',36,'view_review'),(145,'Can add 物流发货记录',37,'add_shipment'),(146,'Can change 物流发货记录',37,'change_shipment'),(147,'Can delete 物流发货记录',37,'delete_shipment'),(148,'Can view 物流发货记录',37,'view_shipment');
/*!40000 ALTER TABLE `auth_permission` ENABLE KEYS */;
UNLOCK TABLES;

--
-- Table structure for table `django_admin_log`
--

DROP TABLE IF EXISTS `django_admin_log`;
/*!40101 SET @saved_cs_client     = @@character_set_client */;
/*!50503 SET character_set_client = utf8mb4 */;
CREATE TABLE `django_admin_log` (
  `id` int NOT NULL AUTO_INCREMENT,
  `action_time` datetime(6) NOT NULL,
  `object_id` longtext,
  `object_repr` varchar(200) NOT NULL,
  `action_flag` smallint unsigned NOT NULL,
  `change_message` longtext NOT NULL,
  `content_type_id` int DEFAULT NULL,
  `user_id` bigint NOT NULL,
  PRIMARY KEY (`id`),
  KEY `django_admin_log_content_type_id_c4bce8eb_fk_django_co` (`content_type_id`),
  KEY `django_admin_log_user_id_c564eba6_fk_accounts_user_id` (`user_id`),
  CONSTRAINT `django_admin_log_content_type_id_c4bce8eb_fk_django_co` FOREIGN KEY (`content_type_id`) REFERENCES `django_content_type` (`id`),
  CONSTRAINT `django_admin_log_user_id_c564eba6_fk_accounts_user_id` FOREIGN KEY (`user_id`) REFERENCES `accounts_user` (`id`),
  CONSTRAINT `django_admin_log_chk_1` CHECK ((`action_flag` >= 0))
) ENGINE=InnoDB AUTO_INCREMENT=17 DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_0900_ai_ci;
/*!40101 SET character_set_client = @saved_cs_client */;

--
-- Dumping data for table `django_admin_log`
--

LOCK TABLES `django_admin_log` WRITE;
/*!40000 ALTER TABLE `django_admin_log` DISABLE KEYS */;
INSERT INTO `django_admin_log` VALUES (1,'2026-07-24 14:16:06.395001','4','CFOP复原步骤',1,'[{\"added\": {}}]',29,6),(2,'2026-07-24 14:27:41.737832','4','CFOP复原步骤',3,'',29,6),(3,'2026-08-23 17:35:41.984026','14','这是一个标题',2,'[{\"changed\": {\"fields\": [\"\\u72b6\\u6001\"]}}]',9,6),(4,'2026-08-23 17:37:15.844344','4','三阶魔方CFOP教程新标题',2,'[{\"changed\": {\"fields\": [\"\\u72b6\\u6001\"]}}]',9,6),(5,'2026-08-23 18:08:09.225647','5','bh08@qq.com 评论 CFOP速拧教程 - F2L理解法',3,'',7,6),(6,'2026-08-23 18:08:09.225728','6','bh08@qq.com 评论 CFOP速拧教程 - F2L理解法',3,'',7,6),(7,'2026-08-23 18:08:09.225748','7','bh08@qq.com 评论 CFOP速拧教程 - F2L理解法',3,'',7,6),(8,'2026-08-23 18:08:09.225764','8','bh08@qq.com 评论 CFOP速拧教程 - F2L理解法',3,'',7,6),(9,'2026-08-23 18:08:09.225780','9','bh08@qq.com 评论 三阶魔方CFOP教程新标题',3,'',7,6),(10,'2026-08-23 18:08:09.225796','10','bh08@qq.com 评论 CFOP速拧教程 - F2L理解法',3,'',7,6),(11,'2026-08-23 18:08:09.225811','11','bh08@qq.com 评论 CFOP速拧教程 - F2L理解法',3,'',7,6),(12,'2026-08-23 18:08:09.225826','12','bh08@qq.com 评论 CFOP速拧教程 - F2L理解法',3,'',7,6),(13,'2026-08-23 18:08:09.225841','13','bh08@qq.com 评论 CFOP速拧教程 - F2L理解法',3,'',7,6),(14,'2026-08-23 18:08:09.225856','14','bh08@qq.com 评论 魔方公式记忆技巧分享',3,'',7,6),(15,'2026-08-23 18:08:09.225870','15','bh08@qq.com 评论 魔方公式记忆技巧分享',3,'',7,6),(16,'2026-08-31 11:15:11.133390','16','testapi@test.com',2,'[{\"changed\": {\"fields\": [\"\\u5934\\u50cf\"]}}]',6,6);
/*!40000 ALTER TABLE `django_admin_log` ENABLE KEYS */;
UNLOCK TABLES;

--
-- Table structure for table `django_content_type`
--

DROP TABLE IF EXISTS `django_content_type`;
/*!40101 SET @saved_cs_client     = @@character_set_client */;
/*!50503 SET character_set_client = utf8mb4 */;
CREATE TABLE `django_content_type` (
  `id` int NOT NULL AUTO_INCREMENT,
  `app_label` varchar(100) NOT NULL,
  `model` varchar(100) NOT NULL,
  PRIMARY KEY (`id`),
  UNIQUE KEY `django_content_type_app_label_model_76bd3d3b_uniq` (`app_label`,`model`)
) ENGINE=InnoDB AUTO_INCREMENT=38 DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_0900_ai_ci;
/*!40101 SET character_set_client = @saved_cs_client */;

--
-- Dumping data for table `django_content_type`
--

LOCK TABLES `django_content_type` WRITE;
/*!40000 ALTER TABLE `django_content_type` DISABLE KEYS */;
INSERT INTO `django_content_type` VALUES (6,'accounts','user'),(1,'admin','logentry'),(2,'auth','group'),(3,'auth','permission'),(4,'contenttypes','contenttype'),(16,'formula','cubecategory'),(17,'formula','cubestate'),(18,'formula','formula'),(19,'formula','formulacollection'),(20,'formula','formulatag'),(21,'formula','formulatagrelation'),(7,'forum','comment'),(8,'forum','commentlike'),(9,'forum','post'),(10,'forum','postcollect'),(27,'forum','postimage'),(11,'forum','postlike'),(14,'forum','posttag'),(12,'forum','report'),(13,'forum','tag'),(29,'home','banner'),(15,'home','navigationmenu'),(32,'notifications','notification'),(5,'sessions','session'),(30,'shop','address'),(33,'shop','aftersale'),(22,'shop','cart'),(23,'shop','order'),(24,'shop','orderitem'),(34,'shop','orderstatuslog'),(35,'shop','paymentrecord'),(25,'shop','product'),(26,'shop','productcategory'),(36,'shop','review'),(37,'shop','shipment'),(31,'timer','smartcubedevice'),(28,'timer','timerrecord');
/*!40000 ALTER TABLE `django_content_type` ENABLE KEYS */;
UNLOCK TABLES;

--
-- Table structure for table `django_migrations`
--

DROP TABLE IF EXISTS `django_migrations`;
/*!40101 SET @saved_cs_client     = @@character_set_client */;
/*!50503 SET character_set_client = utf8mb4 */;
CREATE TABLE `django_migrations` (
  `id` bigint NOT NULL AUTO_INCREMENT,
  `app` varchar(255) NOT NULL,
  `name` varchar(255) NOT NULL,
  `applied` datetime(6) NOT NULL,
  PRIMARY KEY (`id`)
) ENGINE=InnoDB AUTO_INCREMENT=43 DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_0900_ai_ci;
/*!40101 SET character_set_client = @saved_cs_client */;

--
-- Dumping data for table `django_migrations`
--

LOCK TABLES `django_migrations` WRITE;
/*!40000 ALTER TABLE `django_migrations` DISABLE KEYS */;
INSERT INTO `django_migrations` VALUES (1,'contenttypes','0001_initial','2026-05-11 11:09:50.047858'),(2,'contenttypes','0002_remove_content_type_name','2026-05-11 11:09:50.165399'),(3,'auth','0001_initial','2026-05-11 11:09:50.642447'),(4,'auth','0002_alter_permission_name_max_length','2026-05-11 11:09:50.731748'),(5,'auth','0003_alter_user_email_max_length','2026-05-11 11:09:50.740862'),(6,'auth','0004_alter_user_username_opts','2026-05-11 11:09:50.751689'),(7,'auth','0005_alter_user_last_login_null','2026-05-11 11:09:50.759935'),(8,'auth','0006_require_contenttypes_0002','2026-05-11 11:09:50.764363'),(9,'auth','0007_alter_validators_add_error_messages','2026-05-11 11:09:50.773620'),(10,'auth','0008_alter_user_username_max_length','2026-05-11 11:09:50.783168'),(11,'auth','0009_alter_user_last_name_max_length','2026-05-11 11:09:50.792065'),(12,'auth','0010_alter_group_name_max_length','2026-05-11 11:09:50.816275'),(13,'auth','0011_update_proxy_permissions','2026-05-11 11:09:50.826561'),(14,'auth','0012_alter_user_first_name_max_length','2026-05-11 11:09:50.836370'),(15,'accounts','0001_initial','2026-05-11 11:09:51.547459'),(16,'admin','0001_initial','2026-05-11 11:09:51.773729'),(17,'admin','0002_logentry_remove_auto_add','2026-05-11 11:09:51.786071'),(18,'admin','0003_logentry_add_action_flag_choices','2026-05-11 11:09:51.798346'),(19,'sessions','0001_initial','2026-05-11 11:09:51.860395'),(20,'accounts','0002_alter_user_username','2026-06-01 16:33:42.839793'),(22,'forum','0001_initial','2026-06-05 09:42:36.058648'),(23,'home','0001_initial','2026-06-12 08:55:10.574877'),(24,'formula','0001_initial','2026-07-07 10:04:53.917022'),(25,'shop','0001_initial','2026-07-08 15:18:25.853418'),(26,'forum','0002_postimage','2026-07-19 15:05:26.253983'),(27,'forum','0003_alter_postimage_post','2026-07-19 15:20:50.664031'),(28,'timer','0001_initial','2026-07-19 18:40:31.903171'),(29,'formula','0002_formula_view_count','2026-07-19 23:46:56.922994'),(30,'accounts','0003_alter_user_image','2026-07-24 09:18:38.642147'),(31,'formula','0003_alter_cubecategory_options_alter_cubestate_options_and_more','2026-07-24 14:05:10.586162'),(32,'forum','0004_alter_commentlike_options_alter_postcollect_options_and_more','2026-07-24 14:05:10.719662'),(33,'home','0002_banner','2026-07-24 14:05:11.091319'),(34,'shop','0002_alter_cart_options_alter_order_options_and_more','2026-07-24 14:05:11.168692'),(35,'timer','0002_alter_timerrecord_options','2026-07-24 14:05:11.194775'),(36,'shop','0003_address','2026-07-24 16:24:47.401734'),(37,'formula','0004_add_custom_category_fields','2026-07-29 09:25:48.148352'),(38,'accounts','0004_alter_user_username','2026-08-10 17:19:48.593559'),(39,'home','0003_add_user_navigation','2026-08-10 17:19:48.619320'),(40,'timer','0003_timerrecord_is_dnf_timerrecord_move_count_and_more','2026-09-10 23:54:55.680090'),(41,'notifications','0001_initial','2026-12-05 17:37:06.771336'),(42,'shop','0004_aftersale_orderstatuslog_paymentrecord_review_and_more','2026-12-17 11:31:57.622157');
/*!40000 ALTER TABLE `django_migrations` ENABLE KEYS */;
UNLOCK TABLES;

--
-- Table structure for table `django_session`
--

DROP TABLE IF EXISTS `django_session`;
/*!40101 SET @saved_cs_client     = @@character_set_client */;
/*!50503 SET character_set_client = utf8mb4 */;
CREATE TABLE `django_session` (
  `session_key` varchar(40) NOT NULL,
  `session_data` longtext NOT NULL,
  `expire_date` datetime(6) NOT NULL,
  PRIMARY KEY (`session_key`),
  KEY `django_session_expire_date_a5c62663` (`expire_date`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_0900_ai_ci;
/*!40101 SET character_set_client = @saved_cs_client */;

--
-- Dumping data for table `django_session`
--

LOCK TABLES `django_session` WRITE;
/*!40000 ALTER TABLE `django_session` DISABLE KEYS */;
/*!40000 ALTER TABLE `django_session` ENABLE KEYS */;
UNLOCK TABLES;

--
-- Table structure for table `formula_cube_category`
--

DROP TABLE IF EXISTS `formula_cube_category`;
/*!40101 SET @saved_cs_client     = @@character_set_client */;
/*!50503 SET character_set_client = utf8mb4 */;
CREATE TABLE `formula_cube_category` (
  `id` bigint NOT NULL AUTO_INCREMENT,
  `order` int NOT NULL,
  `method` varchar(50) NOT NULL,
  `phase` varchar(50) NOT NULL,
  `name` varchar(100) NOT NULL,
  `description` longtext NOT NULL,
  `sort_order` int NOT NULL,
  `created_at` datetime(6) NOT NULL,
  `created_by_id` bigint DEFAULT NULL,
  `is_custom` tinyint(1) NOT NULL,
  PRIMARY KEY (`id`),
  KEY `formula_cube_category_created_by_id_f4fc7195_fk_accounts_user_id` (`created_by_id`),
  CONSTRAINT `formula_cube_category_created_by_id_f4fc7195_fk_accounts_user_id` FOREIGN KEY (`created_by_id`) REFERENCES `accounts_user` (`id`)
) ENGINE=InnoDB AUTO_INCREMENT=10 DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_0900_ai_ci;
/*!40101 SET character_set_client = @saved_cs_client */;

--
-- Dumping data for table `formula_cube_category`
--

LOCK TABLES `formula_cube_category` WRITE;
/*!40000 ALTER TABLE `formula_cube_category` DISABLE KEYS */;
INSERT INTO `formula_cube_category` VALUES (4,3,'CFOP','F2L','F2L','三阶魔方 CFOP 方法的 F2L 阶段',1,'2026-07-07 11:06:37.916198',NULL,0),(5,3,'CFOP','OLL','OLL','三阶魔方 CFOP 方法的 OLL 阶段',2,'2026-07-07 11:06:38.954387',NULL,0),(6,3,'CFOP','PLL','PLL','三阶魔方 CFOP 方法的 PLL 阶段',3,'2026-07-07 11:06:40.360197',NULL,0),(7,3,'CFOP','F2L','四向F2L','',0,'2026-07-29 09:46:27.782964',10,1),(9,3,'CFOP','F2L','四向F2L','',0,'2026-09-19 08:31:58.393554',6,1);
/*!40000 ALTER TABLE `formula_cube_category` ENABLE KEYS */;
UNLOCK TABLES;

--
-- Table structure for table `formula_cube_state`
--

DROP TABLE IF EXISTS `formula_cube_state`;
/*!40101 SET @saved_cs_client     = @@character_set_client */;
/*!50503 SET character_set_client = utf8mb4 */;
CREATE TABLE `formula_cube_state` (
  `id` bigint NOT NULL AUTO_INCREMENT,
  `name` varchar(100) NOT NULL,
  `state_definition` json NOT NULL,
  `description` longtext NOT NULL,
  `created_at` datetime(6) NOT NULL,
  `category_id` bigint DEFAULT NULL,
  PRIMARY KEY (`id`),
  UNIQUE KEY `name` (`name`),
  KEY `formula_cube_state_category_id_cfeae333_fk_formula_c` (`category_id`),
  CONSTRAINT `formula_cube_state_category_id_cfeae333_fk_formula_c` FOREIGN KEY (`category_id`) REFERENCES `formula_cube_category` (`id`)
) ENGINE=InnoDB AUTO_INCREMENT=4 DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_0900_ai_ci;
/*!40101 SET character_set_client = @saved_cs_client */;

--
-- Dumping data for table `formula_cube_state`
--

LOCK TABLES `formula_cube_state` WRITE;
/*!40000 ALTER TABLE `formula_cube_state` DISABLE KEYS */;
INSERT INTO `formula_cube_state` VALUES (1,'F2L完成状态','{\"faces\": {\"B\": [[\"gray\", \"gray\", \"gray\"], [\"green\", \"green\", \"green\"], [\"green\", \"green\", \"green\"]], \"D\": [[\"white\", \"white\", \"white\"], [\"white\", \"white\", \"white\"], [\"white\", \"white\", \"white\"]], \"F\": [[\"gray\", \"gray\", \"gray\"], [\"blue\", \"blue\", \"blue\"], [\"blue\", \"blue\", \"blue\"]], \"L\": [[\"gray\", \"gray\", \"gray\"], [\"orange\", \"orange\", \"orange\"], [\"orange\", \"orange\", \"orange\"]], \"R\": [[\"gray\", \"gray\", \"gray\"], [\"red\", \"red\", \"red\"], [\"red\", \"red\", \"red\"]], \"U\": [[\"gray\", \"gray\", \"gray\"], [\"gray\", \"gray\", \"gray\"], [\"gray\", \"gray\", \"gray\"]]}, \"description\": \"底层和前两层已完成，第三层和顶面为灰色\"}','底层和前两层已完成，顶层和第三层为灰色（未完成状态）','2026-07-08 09:24:25.364211',4),(2,'OLL完成状态','{\"faces\": {\"B\": [[\"gray\", \"gray\", \"gray\"], [\"green\", \"green\", \"green\"], [\"green\", \"green\", \"green\"]], \"D\": [[\"white\", \"white\", \"white\"], [\"white\", \"white\", \"white\"], [\"white\", \"white\", \"white\"]], \"F\": [[\"gray\", \"gray\", \"gray\"], [\"blue\", \"blue\", \"blue\"], [\"blue\", \"blue\", \"blue\"]], \"L\": [[\"gray\", \"gray\", \"gray\"], [\"orange\", \"orange\", \"orange\"], [\"orange\", \"orange\", \"orange\"]], \"R\": [[\"gray\", \"gray\", \"gray\"], [\"red\", \"red\", \"red\"], [\"red\", \"red\", \"red\"]], \"U\": [[\"yellow\", \"yellow\", \"yellow\"], [\"yellow\", \"yellow\", \"yellow\"], [\"yellow\", \"yellow\", \"yellow\"]]}, \"description\": \"底层、下面两层、顶面方向已完成，第三层待调整\"}','底层、前两层、顶面方向已完成，角块位置可能不正确','2026-07-08 09:24:25.420154',5),(3,'PLL完成状态','{\"faces\": {\"B\": [[\"green\", \"green\", \"green\"], [\"green\", \"green\", \"green\"], [\"green\", \"green\", \"green\"]], \"D\": [[\"white\", \"white\", \"white\"], [\"white\", \"white\", \"white\"], [\"white\", \"white\", \"white\"]], \"F\": [[\"blue\", \"blue\", \"blue\"], [\"blue\", \"blue\", \"blue\"], [\"blue\", \"blue\", \"blue\"]], \"L\": [[\"orange\", \"orange\", \"orange\"], [\"orange\", \"orange\", \"orange\"], [\"orange\", \"orange\", \"orange\"]], \"R\": [[\"red\", \"red\", \"red\"], [\"red\", \"red\", \"red\"], [\"red\", \"red\", \"red\"]], \"U\": [[\"yellow\", \"yellow\", \"yellow\"], [\"yellow\", \"yellow\", \"yellow\"], [\"yellow\", \"yellow\", \"yellow\"]]}, \"description\": \"完全还原的魔方状态\"}','完全还原的魔方状态','2026-07-08 09:24:25.431265',6);
/*!40000 ALTER TABLE `formula_cube_state` ENABLE KEYS */;
UNLOCK TABLES;

--
-- Table structure for table `formula_formula`
--

DROP TABLE IF EXISTS `formula_formula`;
/*!40101 SET @saved_cs_client     = @@character_set_client */;
/*!50503 SET character_set_client = utf8mb4 */;
CREATE TABLE `formula_formula` (
  `id` bigint NOT NULL AUTO_INCREMENT,
  `name` varchar(200) NOT NULL,
  `notation` longtext NOT NULL,
  `inverse_notation` longtext NOT NULL,
  `pre_state_definition` json DEFAULT NULL,
  `thumbnail` varchar(100) DEFAULT NULL,
  `difficulty` int NOT NULL,
  `description` longtext NOT NULL,
  `is_custom` tinyint(1) NOT NULL,
  `created_at` datetime(6) NOT NULL,
  `category_id` bigint DEFAULT NULL,
  `created_by_id` bigint DEFAULT NULL,
  `target_state_id` bigint DEFAULT NULL,
  `view_count` int NOT NULL,
  PRIMARY KEY (`id`),
  KEY `formula_formula_category_id_2d7b2936_fk_formula_cube_category_id` (`category_id`),
  KEY `formula_formula_created_by_id_8d6b77d2_fk_accounts_user_id` (`created_by_id`),
  KEY `formula_formula_target_state_id_8022afe7_fk_formula_c` (`target_state_id`),
  CONSTRAINT `formula_formula_category_id_2d7b2936_fk_formula_cube_category_id` FOREIGN KEY (`category_id`) REFERENCES `formula_cube_category` (`id`),
  CONSTRAINT `formula_formula_created_by_id_8d6b77d2_fk_accounts_user_id` FOREIGN KEY (`created_by_id`) REFERENCES `accounts_user` (`id`),
  CONSTRAINT `formula_formula_target_state_id_8022afe7_fk_formula_c` FOREIGN KEY (`target_state_id`) REFERENCES `formula_cube_state` (`id`)
) ENGINE=InnoDB AUTO_INCREMENT=367 DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_0900_ai_ci;
/*!40101 SET character_set_client = @saved_cs_client */;

--
-- Dumping data for table `formula_formula`
--

LOCK TABLES `formula_formula` WRITE;
/*!40000 ALTER TABLE `formula_formula` DISABLE KEYS */;
INSERT INTO `formula_formula` VALUES (239,'F2L-01','d\' L\' U L','L\' U\' L d',NULL,'formulas/F2L_Images/F2L_001.png',1,'F2L基础公式，用于构建前两层槽位',0,'2026-07-07 11:16:00.457998',4,NULL,1,6),(240,'F2L-02','U R U\' R\'','R U R\' U\'',NULL,'formulas/F2L_Images/F2L_002.png',1,'F2L基础公式，用于构建前两层槽位',0,'2026-07-07 11:16:00.490123',4,NULL,1,7),(241,'F2L-03','R U R\'','R U\' R\'',NULL,'formulas/F2L_Images/F2L_003.png',1,'F2L基础公式，用于构建前两层槽位',0,'2026-07-07 11:16:00.513833',4,NULL,1,5),(242,'F2L-04','y L\' U\' L','L\' U L y\'',NULL,'formulas/F2L_Images/F2L_004.png',1,'F2L基础公式，用于构建前两层槽位',0,'2026-07-07 11:16:00.537867',4,NULL,1,2),(243,'F2L-05','U\' R U R\' U R U R\'','R U\' R\' U\' R U\' R\' U',NULL,'formulas/F2L_Images/F2L_005.png',2,'F2L基础公式，用于构建前两层槽位',0,'2026-07-07 11:16:00.560667',4,NULL,1,0),(244,'F2L-06','U\' R U\' R\' U y\' R\' U\' R','R\' U R y U\' R U R\' U',NULL,'formulas/F2L_Images/F2L_006.png',2,'F2L基础公式，用于构建前两层槽位',0,'2026-07-07 11:16:00.590151',4,NULL,1,0),(245,'F2L-07','d R\' U\' R U\'2 R\' U R','R\' U\' R U\'2 R\' U R d\'',NULL,'formulas/F2L_Images/F2L_007.png',2,'F2L基础公式，用于构建前两层槽位',0,'2026-07-07 11:16:00.615940',4,NULL,1,2),(246,'F2L-08','U\' R U R\' U2 R U\' R\'','R U R\' U2 R U\' R\' U',NULL,'formulas/F2L_Images/F2L_008.png',2,'F2L基础公式，用于构建前两层槽位',0,'2026-07-07 11:16:00.639613',4,NULL,1,1),(247,'F2L-09','d R\' U\'2 R U\'2 R\' U R','R\' U\' R U\'2 R\' U\'2 R d\'',NULL,'formulas/F2L_Images/F2L_009.png',2,'F2L基础公式，用于构建前两层槽位',0,'2026-07-07 11:16:00.663288',4,NULL,1,0),(248,'F2L-10','U\' R U2 R\' U2 R U\' R\'','R U R\' U2 R U2 R\' U',NULL,'formulas/F2L_Images/F2L_010.png',2,'F2L基础公式，用于构建前两层槽位',0,'2026-07-07 11:16:00.687714',4,NULL,1,1),(249,'F2L-11','d\' L\' U2 L U\' L\' U L','L\' U\' L U L\' U2 L d',NULL,'formulas/F2L_Images/F2L_011.png',2,'F2L基础公式，用于构建前两层槽位',0,'2026-07-07 11:16:00.712758',4,NULL,1,1),(250,'F2L-12','U R U\'2 R\' U R U\' R\'','R U R\' U\' R U\'2 R\' U\'',NULL,'formulas/F2L_Images/F2L_012.png',2,'F2L基础公式，用于构建前两层槽位',0,'2026-07-07 11:16:00.739282',4,NULL,1,0),(251,'F2L-13','U\'2 R U R\' U R U\' R\'','R U R\' U\' R U\' R\' U\'2',NULL,'formulas/F2L_Images/F2L_013.png',2,'F2L基础公式，用于构建前两层槽位',0,'2026-07-07 11:16:00.764307',4,NULL,1,1),(252,'F2L-14','U2 y L\' U\' L U\' L\' U L','L\' U\' L U L\' U L y\' U2',NULL,'formulas/F2L_Images/F2L_014.png',2,'F2L基础公式，用于构建前两层槽位',0,'2026-07-07 11:16:00.787948',4,NULL,1,0),(253,'F2L-15','U R U R\' U\'2 R U R\'','R U\' R\' U\'2 R U\' R\' U\'',NULL,'formulas/F2L_Images/F2L_015.png',2,'F2L基础公式，用于构建前两层槽位',0,'2026-07-07 11:16:00.814302',4,NULL,1,0),(254,'F2L-16','(y) R\' D R U\' R\' D\' R','R\' D R U R\' D\' R (y)',NULL,'formulas/F2L_Images/F2L_016.png',2,'F2L基础公式，用于构建前两层槽位',0,'2026-07-07 11:16:00.838066',4,NULL,1,0),(255,'F2L-17','U y\' R\' U\' R d\' R U R\'','R U\' R\' d R\' U R y U\'',NULL,'formulas/F2L_Images/F2L_017.png',2,'F2L基础公式，用于构建前两层槽位',0,'2026-07-07 11:16:00.862327',4,NULL,1,0),(256,'F2L-18','U M\' U R U\' M U\' R\'','R U M\' U R\' U\' M U\'',NULL,'formulas/F2L_Images/F2L_018.png',2,'F2L基础公式，用于构建前两层槽位',0,'2026-07-07 11:16:00.886176',4,NULL,1,0),(257,'F2L-19','U R U\' R\' U R U\' R\' U R U\' R\'','R U R\' U\' R U R\' U\' R U R\' U\'',NULL,'formulas/F2L_Images/F2L_019.png',3,'F2L基础公式，用于构建前两层槽位',0,'2026-07-07 11:16:00.908505',4,NULL,1,0),(258,'F2L-20','U\' R\' F R F\' R U\' R\'','R U R\' F R\' F\' R U',NULL,'formulas/F2L_Images/F2L_020.png',2,'F2L基础公式，用于构建前两层槽位',0,'2026-07-07 11:16:00.933695',4,NULL,1,0),(259,'F2L-21','d\' L\' U L U L\' U\' L U L\' U\' L','L\' U L U\' L\' U L U\' L\' U\' L d',NULL,'formulas/F2L_Images/F2L_021.png',3,'F2L基础公式，用于构建前两层槽位',0,'2026-07-07 11:16:00.956637',4,NULL,1,0),(260,'F2L-22','d R\' U R U\' R\' U\' R','R\' U R U R\' U\' R d\'',NULL,'formulas/F2L_Images/F2L_022.png',2,'F2L基础公式，用于构建前两层槽位',0,'2026-07-07 11:16:00.982995',4,NULL,1,1),(261,'F2L-23','U R U\' R\' U\' R U R\' U\' R U R\'','R U\' R\' U R U\' R\' U R U R\' U\'',NULL,'formulas/F2L_Images/F2L_023.png',3,'F2L基础公式，用于构建前两层槽位',0,'2026-07-07 11:16:01.008466',4,NULL,1,0),(262,'F2L-24','U\' R U\' R\' U R U R\'','R U\' R\' U\' R U R\' U',NULL,'formulas/F2L_Images/F2L_024.png',2,'F2L基础公式，用于构建前两层槽位',0,'2026-07-07 11:16:01.033772',4,NULL,1,0),(263,'F2L-25','R U R\' U\'2 R U\' R\' U R U\' R\'','R U R\' U\' R U R\' U\'2 R U\' R\'',NULL,'formulas/F2L_Images/F2L_025.png',2,'F2L基础公式，用于构建前两层槽位',0,'2026-07-07 11:16:01.058387',4,NULL,1,0),(264,'F2L-26','U F R\' F\' R2 U\' R\' U2 R U\' R\'','R U R\' U2 R U R2 F R F\' U\'',NULL,'formulas/F2L_Images/F2L_026.png',2,'F2L基础公式，用于构建前两层槽位',0,'2026-07-07 11:16:01.084672',4,NULL,1,1),(265,'F2L-27','R U R\' U\'2 R U\' R\' U R U R\'','R U\' R\' U\' R U R\' U\'2 R U\' R\'',NULL,'formulas/F2L_Images/F2L_027.png',2,'F2L基础公式，用于构建前两层槽位',0,'2026-07-07 11:16:01.108187',4,NULL,1,0),(266,'F2L-28','R U R\' U\' R U2 R\' U\' R U R\'','R U\' R\' U R U2 R\' U R U\' R\'',NULL,'formulas/F2L_Images/F2L_028.png',2,'F2L基础公式，用于构建前两层槽位',0,'2026-07-07 11:16:01.132742',4,NULL,1,0),(267,'F2L-29','R U\' M\' U\' r\' U\'2 r U r\'','r U\' r\' U\'2 r U M U R\'',NULL,'formulas/F2L_Images/F2L_029.png',2,'F2L基础公式，用于构建前两层槽位',0,'2026-07-07 11:16:01.156001',4,NULL,1,0),(268,'F2L-30','r U\' r\' U\'2 r U M U R\'','R U\' M\' U\' r\' U\'2 r U r\'',NULL,'formulas/F2L_Images/F2L_030.png',2,'F2L基础公式，用于构建前两层槽位',0,'2026-07-07 11:16:01.179353',4,NULL,1,0),(269,'F2L-31','L D R\' F R F\' R U\' R\' U D\' L\'','L D U\' R U R\' F R\' F\' R D\' L\'',NULL,'formulas/F2L_Images/F2L_031.png',3,'F2L基础公式，用于构建前两层槽位',0,'2026-07-07 11:16:01.204262',4,NULL,1,0),(270,'F2L-32','y\' R\' U R U R\' U R U\' R\' U\' R','R\' U R U R\' U\' R U\' R\' U\' R y',NULL,'formulas/F2L_Images/F2L_032.png',3,'F2L基础公式，用于构建前两层槽位',0,'2026-07-07 11:16:01.227837',4,NULL,1,0),(271,'F2L-33','R U\' R\' U\' R U\' R\' U R U R\'','R U\' R\' U\' R U R\' U R U R\'',NULL,'formulas/F2L_Images/F2L_033.png',2,'F2L基础公式，用于构建前两层槽位',0,'2026-07-07 11:16:01.252616',4,NULL,1,3),(272,'F2L-34','y\' R\' U\'2 R U R\' U\' R','R\' U R U\' R\' U\'2 R y',NULL,'formulas/F2L_Images/F2L_034.png',2,'F2L基础公式，用于构建前两层槽位',0,'2026-07-07 11:16:01.278801',4,NULL,1,0),(273,'F2L-35','R U R\' U\'2 R U R\' U\' R U R\'','R U\' R\' U R U\' R\' U\'2 R U\' R\'',NULL,'formulas/F2L_Images/F2L_035.png',2,'F2L基础公式，用于构建前两层槽位',0,'2026-07-07 11:16:01.302506',4,NULL,1,0),(274,'F2L-36','R U2 R\' U\' R U R\'','R U\' R\' U R U2 R\'',NULL,'formulas/F2L_Images/F2L_036.png',2,'F2L基础公式，用于构建前两层槽位',0,'2026-07-07 11:16:01.327577',4,NULL,1,0),(275,'F2L-37','F U R U\' R\' F\' R U\' R\'','R U R\' F R U R\' U\' F\'',NULL,'formulas/F2L_Images/F2L_037.png',2,'F2L基础公式，用于构建前两层槽位',0,'2026-07-07 11:16:01.350824',4,NULL,1,0),(276,'F2L-38','y L\' U L U\' L\' U L','L\' U\' L U L\' U\' L y\'',NULL,'formulas/F2L_Images/F2L_038.png',2,'F2L基础公式，用于构建前两层槽位',0,'2026-07-07 11:16:01.374128',4,NULL,1,0),(277,'F2L-39','R U R\' U\' R U R\'','R U\' R\' U R U\' R\'',NULL,'formulas/F2L_Images/F2L_039.png',2,'F2L基础公式，用于构建前两层槽位',0,'2026-07-07 11:16:01.398335',4,NULL,1,0),(278,'F2L-40','R U\' R\' U R U\' R\'','R U R\' U\' R U R\'',NULL,'formulas/F2L_Images/F2L_040.png',2,'F2L基础公式，用于构建前两层槽位',0,'2026-07-07 11:16:01.422076',4,NULL,1,0),(279,'F2L-41','y L\' U\' L U L\' U\' L','L\' U L U\' L\' U L y\'',NULL,'formulas/F2L_Images/F2L_041.png',2,'F2L基础公式，用于构建前两层槽位',0,'2026-07-07 11:16:01.445118',4,NULL,1,0),(280,'OLL-01','R\' U2 R U R\' U R','R\' U\' R U\' R\' U2 R',NULL,'formulas/OLL_Images/OLL_001.png',2,'OLL公式，用于调整顶层朝向',0,'2026-07-07 11:16:01.471855',5,NULL,2,3),(281,'OLL-02','R U\' U\' R\' U\' R U\' R\'','R U R\' U R U U R\'',NULL,'formulas/OLL_Images/OLL_002.png',2,'OLL公式，用于调整顶层朝向',0,'2026-07-07 11:16:01.495499',5,NULL,2,1),(282,'OLL-03','r U R\' U\' r\' F R F\'','F R\' F\' r U R U\' r\'',NULL,'formulas/OLL_Images/OLL_003.png',2,'OLL公式，用于调整顶层朝向',0,'2026-07-07 11:16:01.519951',5,NULL,2,2),(283,'OLL-04','F\' r U R\' U\' r\' F R','R\' F\' r U R U\' r\' F',NULL,'formulas/OLL_Images/OLL_004.png',2,'OLL公式，用于调整顶层朝向',0,'2026-07-07 11:16:01.544489',5,NULL,2,0),(284,'OLL-05','R2 D\' R U\' U\' R\' D R U\' U\' R','R\' U U R\' D\' R U U R\' D R2',NULL,'formulas/OLL_Images/OLL_005.png',2,'OLL公式，用于调整顶层朝向',0,'2026-07-07 11:16:01.568181',5,NULL,2,0),(285,'OLL-06','R U U R\' U\' R U R\' U\' R U\' R\'','R U R\' U R U\' R\' U R U\' U\' R\'',NULL,'formulas/OLL_Images/OLL_006.png',3,'OLL公式，用于调整顶层朝向',0,'2026-07-07 11:16:01.594840',5,NULL,2,0),(286,'OLL-07','R U\' U\' R2\' U\' R2 U\' R2\' U2 R','R\' U2 R2\' U R2 U R2\' U U R\'',NULL,'formulas/OLL_Images/OLL_007.png',2,'OLL公式，用于调整顶层朝向',0,'2026-07-07 11:16:01.618263',5,NULL,2,0),(287,'OLL-08','F R U R\' U\' F\'','F U R U\' R\' F\'',NULL,'formulas/OLL_Images/OLL_008.png',1,'OLL公式，用于调整顶层朝向',0,'2026-07-07 11:16:01.642901',5,NULL,2,1),(288,'OLL-09','f R U R\' U\' f\'','f U R U\' R\' f\'',NULL,'formulas/OLL_Images/OLL_009.png',1,'OLL公式，用于调整顶层朝向',0,'2026-07-07 11:16:01.667501',5,NULL,2,0),(289,'OLL-10','B\' U\' R\' U R B','B\' R\' U\' R U B',NULL,'formulas/OLL_Images/OLL_010.png',1,'OLL公式，用于调整顶层朝向',0,'2026-07-07 11:16:01.693348',5,NULL,2,0),(290,'OLL-11','R U R\' U\' R\' F R F\'','F R\' F\' R U R U\' R\'',NULL,'formulas/OLL_Images/OLL_011.png',2,'OLL公式，用于调整顶层朝向',0,'2026-07-07 11:16:01.719952',5,NULL,2,0),(291,'OLL-12','F R U R\' U\'2 F\'','F U\'2 R U\' R\' F\'',NULL,'formulas/OLL_Images/OLL_012.png',1,'OLL公式，用于调整顶层朝向',0,'2026-07-07 11:16:01.745035',5,NULL,2,1),(292,'OLL-13','F\' L\' U\' L U2 F','F\' U2 L\' U L F',NULL,'formulas/OLL_Images/OLL_013.png',1,'OLL公式，用于调整顶层朝向',0,'2026-07-07 11:16:01.770396',5,NULL,2,1),(293,'OLL-14','f R U R\' U\'2 f\'','f U\'2 R U\' R\' f\'',NULL,'formulas/OLL_Images/OLL_014.png',1,'OLL公式，用于调整顶层朝向',0,'2026-07-07 11:16:01.796676',5,NULL,2,0),(294,'OLL-15','F R U R\' U\' F\' f R U R\' U\' f\'','f U R U\' R\' f\' F U R U\' R\' F\'',NULL,'formulas/OLL_Images/OLL_015.png',3,'OLL公式，用于调整顶层朝向',0,'2026-07-07 11:16:01.821571',5,NULL,2,0),(295,'OLL-16','f R U R\' U\' f\' U\' F R U R\' U\' F\'','F U R U\' R\' F\' U f U R U\' R\' f\'',NULL,'formulas/OLL_Images/OLL_016.png',3,'OLL公式，用于调整顶层朝向',0,'2026-07-07 11:16:01.847151',5,NULL,2,1),(296,'OLL-17','f R U R\' U\' f\' U F R U R\' U\' F\'','F U R U\' R\' F\' U\' f U R U\' R\' f\'',NULL,'formulas/OLL_Images/OLL_017.png',3,'OLL公式，用于调整顶层朝向',0,'2026-07-07 11:16:01.871964',5,NULL,2,0),(297,'OLL-18','R U\' U\' R2\' F R F\' U2 R\' F R F\'','F R\' F\' R U2 F R\' F\' R2\' U U R\'',NULL,'formulas/OLL_Images/OLL_018.png',3,'OLL公式，用于调整顶层朝向',0,'2026-07-07 11:16:01.896113',5,NULL,2,1),(298,'OLL-19','r\' U2 R U R\' U r','r\' U\' R U\' R\' U2 r',NULL,'formulas/OLL_Images/OLL_019.png',2,'OLL公式，用于调整顶层朝向',0,'2026-07-07 11:16:01.922978',5,NULL,2,0),(299,'OLL-20','r U\' U\' R\' U\' R U\' r\'','r U R\' U R U U r\'',NULL,'formulas/OLL_Images/OLL_020.png',2,'OLL公式，用于调整顶层朝向',0,'2026-07-07 11:16:01.947916',5,NULL,2,0),(300,'OLL-21','r U R\' U R U U r\'','r U\' U\' R\' U\' R U\' r\'',NULL,'formulas/OLL_Images/OLL_021.png',2,'OLL公式，用于调整顶层朝向',0,'2026-07-07 11:16:01.972274',5,NULL,2,0),(301,'OLL-22','r\' U\' R U\' R\' U2 r','r\' U2 R U R\' U r',NULL,'formulas/OLL_Images/OLL_022.png',2,'OLL公式，用于调整顶层朝向',0,'2026-07-07 11:16:01.997822',5,NULL,2,0),(302,'OLL-23','F R U\' R\' U\' R U R\' F\'','F R U\' R\' U R U R\' F\'',NULL,'formulas/OLL_Images/OLL_023.png',2,'OLL公式，用于调整顶层朝向',0,'2026-07-07 11:16:02.022701',5,NULL,2,0),(303,'OLL-24','R U\' U\' R2\' F R F\' R U\' U\' R\'','R U U R\' F R\' F\' R2\' U U R\'',NULL,'formulas/OLL_Images/OLL_024.png',2,'OLL公式，用于调整顶层朝向',0,'2026-07-07 11:16:02.047647',5,NULL,2,0),(304,'OLL-25','R B\' R2 F R2 B R2 F\' R','R\' F R2 B\' R2 F\' R2 B R\'',NULL,'formulas/OLL_Images/OLL_025.png',2,'OLL公式，用于调整顶层朝向',0,'2026-07-07 11:16:02.071970',5,NULL,2,0),(305,'OLL-26','R\' F R2 B\' R2 F\' R2 B R\'','R B\' R2 F R2 B R2 F\' R',NULL,'formulas/OLL_Images/OLL_026.png',2,'OLL公式，用于调整顶层朝向',0,'2026-07-07 11:16:02.096366',5,NULL,2,0),(306,'OLL-27','r\' U2 R U R\' U\' R U R\' U r','r\' U\' R U\' R\' U R U\' R\' U2 r',NULL,'formulas/OLL_Images/OLL_027.png',2,'OLL公式，用于调整顶层朝向',0,'2026-07-07 11:16:02.121666',5,NULL,2,0),(307,'OLL-28','r U R\' U R U\'2 r\'','r U\'2 R\' U\' R U\' r\'',NULL,'formulas/OLL_Images/OLL_028.png',2,'OLL公式，用于调整顶层朝向',0,'2026-07-07 11:16:02.146607',5,NULL,2,0),(308,'OLL-29','R U R\' U R\' F R F\' U2 R\' F R F\'','F R\' F\' R U2 F R\' F\' R U\' R U\' R\'',NULL,'formulas/OLL_Images/OLL_029.png',3,'OLL公式，用于调整顶层朝向',0,'2026-07-07 11:16:02.171188',5,NULL,2,0),(309,'OLL-30','F R U R\' U y\' R\' U2 R\' F R F\'','F R\' F\' R U2 R y U\' R U\' R\' F\'',NULL,'formulas/OLL_Images/OLL_030.png',3,'OLL公式，用于调整顶层朝向',0,'2026-07-07 11:16:02.197033',5,NULL,2,0),(310,'OLL-31','M下 U R U R\' U\' M上 R\' F R F\'','F R\' F\' R M上 U R U\' R\' U\' M下',NULL,'formulas/OLL_Images/OLL_031.png',2,'OLL公式，用于调整顶层朝向',0,'2026-07-07 11:16:02.222481',5,NULL,2,0),(311,'OLL-32','R U R\' U\' R\' F R2 U R\' U\' F\'','F U R U\' R2 F\' R U R U\' R\'',NULL,'formulas/OLL_Images/OLL_032.png',2,'OLL公式，用于调整顶层朝向',0,'2026-07-07 11:16:02.400894',5,NULL,2,0),(312,'OLL-33','R U R\' U R\' F R F\' R U\' U\' R\'','R U U R\' F R\' F\' R U\' R U\' R\'',NULL,'formulas/OLL_Images/OLL_033.png',3,'OLL公式，用于调整顶层朝向',0,'2026-07-07 11:16:02.425549',5,NULL,2,0),(313,'OLL-34','r U R\' U\' r\' R U R U\' R\'','R U R\' U\' R\' r U R U\' r\'',NULL,'formulas/OLL_Images/OLL_034.png',2,'OLL公式，用于调整顶层朝向',0,'2026-07-07 11:16:02.449391',5,NULL,2,0),(314,'OLL-35','R U R\' U\' r R\' U R U\' r\'','r U R\' U\' R r\' U R U\' R\'',NULL,'formulas/OLL_Images/OLL_035.png',2,'OLL公式，用于调整顶层朝向',0,'2026-07-07 11:16:02.475651',5,NULL,2,0),(315,'OLL-36','R\' U\' R\' F R F\' U R','R\' U\' F R\' F\' R U R',NULL,'formulas/OLL_Images/OLL_036.png',2,'OLL公式，用于调整顶层朝向',0,'2026-07-07 11:16:02.500355',5,NULL,2,0),(316,'OLL-37','R U R\' U\' x D\' R\' U R E\'','E R\' U\' R D x\' U R U\' R\'',NULL,'formulas/OLL_Images/OLL_037.png',2,'OLL公式，用于调整顶层朝向',0,'2026-07-07 11:16:02.525317',5,NULL,2,0),(317,'OLL-38','R U R\' U R U\' R\' U\' R\' F R F\'','F R\' F\' R U R U R\' U\' R U\' R\'',NULL,'formulas/OLL_Images/OLL_038.png',3,'OLL公式，用于调整顶层朝向',0,'2026-07-07 11:16:02.551326',5,NULL,2,0),(318,'OLL-39','R\' U\' R U\' R\' U R U l U\' R\' U','U\' R U l\' U\' R\' U\' R U R\' U R',NULL,'formulas/OLL_Images/OLL_039.png',3,'OLL公式，用于调整顶层朝向',0,'2026-07-07 11:16:02.577062',5,NULL,2,0),(319,'OLL-40','F R U R\' U\' F\' U F R U R\' U\' F\'','F U R U\' R\' F\' U\' F U R U\' R\' F\'',NULL,'formulas/OLL_Images/OLL_040.png',3,'OLL公式，用于调整顶层朝向',0,'2026-07-07 11:16:02.604400',5,NULL,2,0),(320,'OLL-41','r U R\' U R\' F R F\' R U2 r\'','r U2 R\' F R\' F\' R U\' R U\' r\'',NULL,'formulas/OLL_Images/OLL_041.png',2,'OLL公式，用于调整顶层朝向',0,'2026-07-07 11:16:02.628991',5,NULL,2,0),(321,'OLL-42','R U B\' U\' R\' U R B R\'','R B\' R\' U\' R U B U\' R\'',NULL,'formulas/OLL_Images/OLL_042.png',2,'OLL公式，用于调整顶层朝向',0,'2026-07-07 11:16:02.653055',5,NULL,2,0),(322,'OLL-43','R\' U\' F U R U\' R\' F\' R','R\' F R U R\' U\' F\' U R',NULL,'formulas/OLL_Images/OLL_043.png',2,'OLL公式，用于调整顶层朝向',0,'2026-07-07 11:16:02.679334',5,NULL,2,0),(323,'OLL-44','R\' F R U R\' U\' F\' U R','R\' U\' F U R U\' R\' F\' R',NULL,'formulas/OLL_Images/OLL_044.png',2,'OLL公式，用于调整顶层朝向',0,'2026-07-07 11:16:02.706333',5,NULL,2,0),(324,'OLL-45','L F\' L\' U\' L U F U\' L\'','L U F\' U\' L\' U L F L\'',NULL,'formulas/OLL_Images/OLL_045.png',2,'OLL公式，用于调整顶层朝向',0,'2026-07-07 11:16:02.733863',5,NULL,2,0),(325,'OLL-46','R U R\' U R U2 R\' F R U R\' U\' F\'','F U R U\' R\' F\' R U2 R\' U\' R U\' R\'',NULL,'formulas/OLL_Images/OLL_046.png',3,'OLL公式，用于调整顶层朝向',0,'2026-07-07 11:16:02.759797',5,NULL,2,0),(326,'OLL-47','R\' U\' R U\' R\' U2 R F R U R\' U\' F\'','F U R U\' R\' F\' R\' U2 R U R\' U R',NULL,'formulas/OLL_Images/OLL_047.png',3,'OLL公式，用于调整顶层朝向',0,'2026-07-07 11:16:02.783965',5,NULL,2,0),(327,'OLL-48','r\' U2 R U R\' U r R U2 R\' U\' R U\' R\'','R U R\' U R U2 R\' r\' U\' R U\' R\' U2 r',NULL,'formulas/OLL_Images/OLL_048.png',3,'OLL公式，用于调整顶层朝向',0,'2026-07-07 11:16:02.809238',5,NULL,2,0),(328,'OLL-49','r U2 R\' U\' R U\' r\' R\' U2 R U R\' U R','R\' U\' R U\' R\' U2 R r U R\' U R U2 r\'',NULL,'formulas/OLL_Images/OLL_049.png',3,'OLL公式，用于调整顶层朝向',0,'2026-07-07 11:16:02.834973',5,NULL,2,0),(329,'OLL-50','r U r\' R U R\' U\' r U\' r\'','r U r\' U R U\' R\' r U\' r\'',NULL,'formulas/OLL_Images/OLL_050.png',2,'OLL公式，用于调整顶层朝向',0,'2026-07-07 11:16:02.860147',5,NULL,2,0),(330,'OLL-51','l\' U\' l L\' U\' L U l\' U l','l\' U\' l U\' L\' U L l\' U l',NULL,'formulas/OLL_Images/OLL_051.png',2,'OLL公式，用于调整顶层朝向',0,'2026-07-07 11:16:02.885634',5,NULL,2,0),(331,'OLL-52','R\' F R U R\' F\' R y\' R U\' R\'','R U R\' y R\' F R U\' R\' F\' R',NULL,'formulas/OLL_Images/OLL_052.png',2,'OLL公式，用于调整顶层朝向',0,'2026-07-07 11:16:02.910330',5,NULL,2,0),(332,'OLL-53','F U R U\' R2\' F\' R U R U\' R\'','R U R\' U\' R\' F R2\' U R\' U\' F\'',NULL,'formulas/OLL_Images/OLL_053.png',2,'OLL公式，用于调整顶层朝向',0,'2026-07-07 11:16:02.935872',5,NULL,2,0),(333,'OLL-54','R\' U\' R U\' R\' U y\' R\' U R B','B\' R\' U\' R y U\' R U R\' U R',NULL,'formulas/OLL_Images/OLL_054.png',2,'OLL公式，用于调整顶层朝向',0,'2026-07-07 11:16:02.961488',5,NULL,2,0),(334,'OLL-55','r U r\' U R U\' R\'2 r U\' r\'','r U r\' R\'2 U R\' U\' r U\' r\'',NULL,'formulas/OLL_Images/OLL_055.png',2,'OLL公式，用于调整顶层朝向',0,'2026-07-07 11:16:02.986595',5,NULL,2,0),(335,'OLL-56','R\' F U R U\' R2\' F\' R2 U R\' U\' R','R\' U R U\' R2 F R2\' U R\' U\' F\' R',NULL,'formulas/OLL_Images/OLL_056.png',3,'OLL公式，用于调整顶层朝向',0,'2026-07-07 11:16:03.012450',5,NULL,2,0),(336,'OLL-57','r\' R U R U R\' U\' r2 R2\' U R U\' r\'','r U R\' U\' R2\' r2 U R U\' R\' U\' R\' r',NULL,'formulas/OLL_Images/OLL_057.png',3,'OLL公式，用于调整顶层朝向',0,'2026-07-07 11:16:03.037768',5,NULL,2,0),(337,'PLL-01','R U\' R U R U R U\' R\' U\' R2','R2 U R U R\' U\' R\' U\' R\' U R\'',NULL,'formulas/PLL_Images/PLL_001.png',2,'PLL公式，用于调整顶层位置',0,'2026-07-07 11:16:03.063289',6,NULL,3,0),(338,'PLL-02','R2\' U R U R\' U\' R\' U\' R\' U R\'','R U\' R U R U R U\' R\' U\' R2\'',NULL,'formulas/PLL_Images/PLL_002.png',2,'PLL公式，用于调整顶层位置',0,'2026-07-07 11:16:03.088700',6,NULL,3,0),(339,'PLL-03','M2 U M2 U2 M2 U M2','M2 U\' M2 U2 M2 U\' M2',NULL,'formulas/PLL_Images/PLL_003.png',2,'PLL公式，用于调整顶层位置',0,'2026-07-07 11:16:03.113706',6,NULL,3,0),(340,'PLL-04','M2 U M2 U M上 U2 M2 U2 M上 U2','U2 M上 U2 M2 U2 M上 U\' M2 U\' M2',NULL,'formulas/PLL_Images/PLL_004.png',2,'PLL公式，用于调整顶层位置',0,'2026-07-07 11:16:03.137423',6,NULL,3,0),(341,'PLL-05','R2 D2 R\' U\' R D2 R\' U R\'','R U\' R D2 R\' U R D2 R2',NULL,'formulas/PLL_Images/PLL_005.png',2,'PLL公式，用于调整顶层位置',0,'2026-07-07 11:16:03.161096',6,NULL,3,0),(342,'PLL-06','R U\' R D2 R\' U R D2 R2','R2 D2 R\' U\' R D2 R\' U R\'',NULL,'formulas/PLL_Images/PLL_006.png',2,'PLL公式，用于调整顶层位置',0,'2026-07-07 11:16:03.185743',6,NULL,3,0),(343,'PLL-07','R2 U R\' U\' y R U R\' U\'2 R U R\' y\' R U\' R2','R2 U R\' y R U\' R\' U\'2 R U\' R\' y\' U R U\' R2',NULL,'formulas/PLL_Images/PLL_007.png',3,'PLL公式，用于调整顶层位置',0,'2026-07-07 11:16:03.211944',6,NULL,3,0),(344,'PLL-08','R U R\' U\' R\' F R2 U\' R\' U\' R U R\' F\'','F R U\' R\' U R U R2 F\' R U R U\' R\'',NULL,'formulas/PLL_Images/PLL_008.png',3,'PLL公式，用于调整顶层位置',0,'2026-07-07 11:16:03.236281',6,NULL,3,0),(345,'PLL-09','R U R\' F\' R U R\' U\' R\' F R2 U\' R\' U\'','U R U R2 F\' R U R U\' R\' F R U\' R\'',NULL,'formulas/PLL_Images/PLL_009.png',3,'PLL公式，用于调整顶层位置',0,'2026-07-07 11:16:03.260731',6,NULL,3,0),(346,'PLL-10','z U\' R D\' R2 U R\' U\' R2 U D R\'','R D\' U\' R2 U R U\' R2 D R\' U z\'',NULL,'formulas/PLL_Images/PLL_010.png',3,'PLL公式，用于调整顶层位置',0,'2026-07-07 11:16:03.286508',6,NULL,3,0),(347,'PLL-11','F R U\' R\' U\' R U R\' F\' R U R\' U\' R\' F R F\'','F R\' F\' R U R U\' R\' F R U\' R\' U R U R\' F\'',NULL,'formulas/PLL_Images/PLL_011.png',3,'PLL公式，用于调整顶层位置',0,'2026-07-07 11:16:03.311161',6,NULL,3,0),(348,'PLL-12','U\' R\' U R U\' R2\' b\' x R\' U R y\' R U R\' U\' R2','R2 U R U\' R\' y R\' U\' R x\' b R2\' U R\' U\' R U',NULL,'formulas/PLL_Images/PLL_012.png',3,'PLL公式，用于调整顶层位置',0,'2026-07-07 11:16:03.337153',6,NULL,3,0),(349,'PLL-13','R\' U R\' d\' R\' F\' R2 U\' R\' U R\' F R F','F\' R\' F\' R U\' R U R2 F R d R U\' R',NULL,'formulas/PLL_Images/PLL_013.png',3,'PLL公式，用于调整顶层位置',0,'2026-07-07 11:16:03.362022',6,NULL,3,0),(350,'PLL-14','R U\' U\' R\' U2 R B\' R\' U\' R U R B R2\' U','U\' R2\' B\' R\' U\' R\' U R B R\' U2 R U U R\'',NULL,'formulas/PLL_Images/PLL_014.png',3,'PLL公式，用于调整顶层位置',0,'2026-07-07 11:16:03.387408',6,NULL,3,0),(351,'PLL-15','R\' U2 R U\' U\' R\' F R U R\' U\' R\' F\' R2 U\'','U R2 F R U R U\' R\' F\' R U U R\' U2 R',NULL,'formulas/PLL_Images/PLL_015.png',3,'PLL公式，用于调整顶层位置',0,'2026-07-07 11:16:03.412579',6,NULL,3,0),(352,'PLL-16','z R\' U R\' z\' R U2 L\' U R\' z U R\' z\' R U2 L\' U R\'','R U\' L U2 R\' z R U\' z\' R U\' L U2 R\' z R U\' R z\'',NULL,'formulas/PLL_Images/PLL_016.png',3,'PLL公式，用于调整顶层位置',0,'2026-07-07 11:16:03.435580',6,NULL,3,0),(353,'PLL-17','z U\' R D\' R2 U R\' U\' z\' R U R\' z R2 U R\' D R\'','R D\' R U\' R2 z\' R U\' R\' z U R U\' R2 D R\' U z\'',NULL,'formulas/PLL_Images/PLL_017.png',3,'PLL公式，用于调整顶层位置',0,'2026-07-07 11:16:03.460190',6,NULL,3,0),(354,'PLL-18','R2\' u\' R U\' R U R\' u R2\' y R U\' R\'','R U R\' y\' R2\' u\' R U\' R\' U R\' u R2\'',NULL,'formulas/PLL_Images/PLL_018.png',3,'PLL公式，用于调整顶层位置',0,'2026-07-07 11:16:03.486181',6,NULL,3,0),(355,'PLL-19','R U R\' y\' R2\' u\' R U\' R\' U R\' u R2','R2 u\' R U\' R U R\' u R2\' y R U\' R\'',NULL,'formulas/PLL_Images/PLL_019.png',3,'PLL公式，用于调整顶层位置',0,'2026-07-07 11:16:03.511134',6,NULL,3,0),(356,'PLL-20','R2\' u R\' U R\' U\' R u\' R2\' y\' R\' U R','R\' U\' R y R2\' u R\' U R U\' R u\' R2\'',NULL,'formulas/PLL_Images/PLL_020.png',3,'PLL公式，用于调整顶层位置',0,'2026-07-07 11:16:03.537408',6,NULL,3,0),(357,'PLL-21','R\' d\' F R2\' u R\' U R U\' R u\' R2','R2 u R\' U R\' U\' R u\' R2\' F\' d R',NULL,'formulas/PLL_Images/PLL_021.png',3,'PLL公式，用于调整顶层位置',0,'2026-07-07 11:16:03.561603',6,NULL,3,0),(360,'F2L-31-BR','R\' U R\' F R F\' U R U2 R\' U R','R\' U\' R U2 R\' U\' F R\' F\' R U\' R',NULL,'formula_thumbnails/upload_thumbnail_TQWFffl.webp',3,'',1,'2026-07-28 10:07:26.658056',7,10,1,32),(361,'f2l-test','U\' r U\' R\' U R U r\'','r U\' R\' U\' R U r\' U',NULL,'formula_thumbnails/upload_thumbnail.webp',2,'test',1,'2026-08-17 10:57:48.808354',4,17,1,4),(362,'f2l-test2','U r U\' r\' U\' L U F L\'','L F\' U\' L\' U r U r\' U\'',NULL,'formula_thumbnails/upload_thumbnail_8JIHTQR.webp',2,'',1,'2026-08-17 14:26:12.807472',4,17,1,1),(363,'F2L-33-FL','r U r\' U\' r\' F r F\'','F r\' F\' r U r U\' r\'',NULL,'formula_thumbnails/upload_thumbnail_oRs5grb.webp',2,'',1,'2026-08-18 07:27:32.226169',7,10,1,13),(364,'F2L-07-FR','U\'  r U\' R\' U R U r\'','r U\' R\' U\' R U r\' U',NULL,'formula_thumbnails/upload_thumbnail_wq0n08e.webp',2,'',1,'2026-08-18 07:35:28.956940',7,10,1,26),(365,'F2L-14-FR','r U\' r\' U2 r U r\'','r U\' r\' U2 r U r\'',NULL,'formula_thumbnails/upload_thumbnail_ohBkJ2v.webp',2,'',1,'2026-08-18 07:47:32.763781',7,10,1,11),(366,'F2L-10-BR','R2 F\' U\' F U R2','R2 U\' F\' U F R2',NULL,'formulas/F2L_Images/F2L_010.png',2,'',1,'2026-08-18 08:37:07.914460',4,10,1,11);
/*!40000 ALTER TABLE `formula_formula` ENABLE KEYS */;
UNLOCK TABLES;

--
-- Table structure for table `formula_formula_collection`
--

DROP TABLE IF EXISTS `formula_formula_collection`;
/*!40101 SET @saved_cs_client     = @@character_set_client */;
/*!50503 SET character_set_client = utf8mb4 */;
CREATE TABLE `formula_formula_collection` (
  `id` bigint NOT NULL AUTO_INCREMENT,
  `created_at` datetime(6) NOT NULL,
  `formula_id` bigint NOT NULL,
  `user_id` bigint NOT NULL,
  PRIMARY KEY (`id`),
  UNIQUE KEY `formula_formula_collection_user_id_formula_id_4d365c61_uniq` (`user_id`,`formula_id`),
  KEY `formula_formula_coll_formula_id_81ad47ba_fk_formula_f` (`formula_id`),
  CONSTRAINT `formula_formula_coll_formula_id_81ad47ba_fk_formula_f` FOREIGN KEY (`formula_id`) REFERENCES `formula_formula` (`id`),
  CONSTRAINT `formula_formula_collection_user_id_0acb4f8b_fk_accounts_user_id` FOREIGN KEY (`user_id`) REFERENCES `accounts_user` (`id`)
) ENGINE=InnoDB AUTO_INCREMENT=24 DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_0900_ai_ci;
/*!40101 SET character_set_client = @saved_cs_client */;

--
-- Dumping data for table `formula_formula_collection`
--

LOCK TABLES `formula_formula_collection` WRITE;
/*!40000 ALTER TABLE `formula_formula_collection` DISABLE KEYS */;
INSERT INTO `formula_formula_collection` VALUES (1,'2026-07-08 13:56:42.438514',239,1),(11,'2026-07-24 14:22:46.224749',297,1),(12,'2026-08-17 08:26:31.622927',360,10),(15,'2026-08-18 07:31:39.855433',363,10),(16,'2026-08-18 07:44:15.241766',364,10),(18,'2026-08-18 11:05:16.169305',364,17),(19,'2026-08-18 11:05:17.286529',365,17),(20,'2026-08-24 12:36:16.624791',364,6),(21,'2026-08-24 12:36:17.486682',365,6),(22,'2026-08-24 12:36:22.550198',360,6),(23,'2026-12-10 14:51:25.452023',365,10);
/*!40000 ALTER TABLE `formula_formula_collection` ENABLE KEYS */;
UNLOCK TABLES;

--
-- Table structure for table `formula_formula_tag`
--

DROP TABLE IF EXISTS `formula_formula_tag`;
/*!40101 SET @saved_cs_client     = @@character_set_client */;
/*!50503 SET character_set_client = utf8mb4 */;
CREATE TABLE `formula_formula_tag` (
  `id` bigint NOT NULL AUTO_INCREMENT,
  `name` varchar(50) NOT NULL,
  `color` varchar(7) NOT NULL,
  `created_at` datetime(6) NOT NULL,
  PRIMARY KEY (`id`),
  UNIQUE KEY `name` (`name`)
) ENGINE=InnoDB AUTO_INCREMENT=13 DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_0900_ai_ci;
/*!40101 SET character_set_client = @saved_cs_client */;

--
-- Dumping data for table `formula_formula_tag`
--

LOCK TABLES `formula_formula_tag` WRITE;
/*!40000 ALTER TABLE `formula_formula_tag` DISABLE KEYS */;
INSERT INTO `formula_formula_tag` VALUES (7,'F2L','#1890ff','2026-07-07 11:06:37.936320'),(8,'基础','#1890ff','2026-07-07 11:06:37.954817'),(9,'OLL','#1890ff','2026-07-07 11:06:38.969239'),(10,'常用','#1890ff','2026-07-07 11:06:38.982746'),(11,'PLL','#1890ff','2026-07-07 11:06:40.372673'),(12,'进阶','#1890ff','2026-07-07 11:06:40.385177');
/*!40000 ALTER TABLE `formula_formula_tag` ENABLE KEYS */;
UNLOCK TABLES;

--
-- Table structure for table `formula_formula_tag_relation`
--

DROP TABLE IF EXISTS `formula_formula_tag_relation`;
/*!40101 SET @saved_cs_client     = @@character_set_client */;
/*!50503 SET character_set_client = utf8mb4 */;
CREATE TABLE `formula_formula_tag_relation` (
  `id` bigint NOT NULL AUTO_INCREMENT,
  `formula_id` bigint NOT NULL,
  `tag_id` bigint NOT NULL,
  PRIMARY KEY (`id`),
  UNIQUE KEY `formula_formula_tag_relation_formula_id_tag_id_59674866_uniq` (`formula_id`,`tag_id`),
  KEY `formula_formula_tag__tag_id_9b5262c7_fk_formula_f` (`tag_id`),
  CONSTRAINT `formula_formula_tag__formula_id_2e32b839_fk_formula_f` FOREIGN KEY (`formula_id`) REFERENCES `formula_formula` (`id`),
  CONSTRAINT `formula_formula_tag__tag_id_9b5262c7_fk_formula_f` FOREIGN KEY (`tag_id`) REFERENCES `formula_formula_tag` (`id`)
) ENGINE=InnoDB AUTO_INCREMENT=715 DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_0900_ai_ci;
/*!40101 SET character_set_client = @saved_cs_client */;

--
-- Dumping data for table `formula_formula_tag_relation`
--

LOCK TABLES `formula_formula_tag_relation` WRITE;
/*!40000 ALTER TABLE `formula_formula_tag_relation` DISABLE KEYS */;
INSERT INTO `formula_formula_tag_relation` VALUES (477,239,7),(478,239,8),(479,240,7),(480,240,8),(481,241,7),(482,241,8),(483,242,7),(484,242,8),(485,243,7),(486,243,8),(487,244,7),(488,244,8),(489,245,7),(490,245,8),(491,246,7),(492,246,8),(493,247,7),(494,247,8),(495,248,7),(496,248,8),(497,249,7),(498,249,8),(499,250,7),(500,250,8),(501,251,7),(502,251,8),(503,252,7),(504,252,8),(505,253,7),(506,253,8),(507,254,7),(508,254,8),(509,255,7),(510,255,8),(511,256,7),(512,256,8),(513,257,7),(514,257,8),(515,258,7),(516,258,8),(517,259,7),(518,259,8),(519,260,7),(520,260,8),(521,261,7),(522,261,8),(523,262,7),(524,262,8),(525,263,7),(526,263,8),(527,264,7),(528,264,8),(529,265,7),(530,265,8),(531,266,7),(532,266,8),(533,267,7),(534,267,8),(535,268,7),(536,268,8),(537,269,7),(538,269,8),(539,270,7),(540,270,8),(541,271,7),(542,271,8),(543,272,7),(544,272,8),(545,273,7),(546,273,8),(547,274,7),(548,274,8),(549,275,7),(550,275,8),(551,276,7),(552,276,8),(553,277,7),(554,277,8),(555,278,7),(556,278,8),(557,279,7),(558,279,8),(559,280,9),(560,280,10),(561,281,9),(562,281,10),(563,282,9),(564,282,10),(565,283,9),(566,283,10),(567,284,9),(568,284,10),(569,285,9),(570,285,10),(571,286,9),(572,286,10),(573,287,9),(574,287,10),(575,288,9),(576,288,10),(577,289,9),(578,289,10),(579,290,9),(580,290,10),(581,291,9),(582,291,10),(583,292,9),(584,292,10),(585,293,9),(586,293,10),(587,294,9),(588,294,10),(589,295,9),(590,295,10),(591,296,9),(592,296,10),(593,297,9),(594,297,10),(595,298,9),(596,298,10),(597,299,9),(598,299,10),(599,300,9),(600,300,10),(601,301,9),(602,301,10),(603,302,9),(604,302,10),(605,303,9),(606,303,10),(607,304,9),(608,304,10),(609,305,9),(610,305,10),(611,306,9),(612,306,10),(613,307,9),(614,307,10),(615,308,9),(616,308,10),(617,309,9),(618,309,10),(619,310,9),(620,310,10),(621,311,9),(622,311,10),(623,312,9),(624,312,10),(625,313,9),(626,313,10),(627,314,9),(628,314,10),(629,315,9),(630,315,10),(631,316,9),(632,316,10),(633,317,9),(634,317,10),(635,318,9),(636,318,10),(637,319,9),(638,319,10),(639,320,9),(640,320,10),(641,321,9),(642,321,10),(643,322,9),(644,322,10),(645,323,9),(646,323,10),(647,324,9),(648,324,10),(649,325,9),(650,325,10),(651,326,9),(652,326,10),(653,327,9),(654,327,10),(655,328,9),(656,328,10),(657,329,9),(658,329,10),(659,330,9),(660,330,10),(661,331,9),(662,331,10),(663,332,9),(664,332,10),(665,333,9),(666,333,10),(667,334,9),(668,334,10),(669,335,9),(670,335,10),(671,336,9),(672,336,10),(673,337,11),(674,337,12),(675,338,11),(676,338,12),(677,339,11),(678,339,12),(679,340,11),(680,340,12),(681,341,11),(682,341,12),(683,342,11),(684,342,12),(685,343,11),(686,343,12),(687,344,11),(688,344,12),(689,345,11),(690,345,12),(691,346,11),(692,346,12),(693,347,11),(694,347,12),(695,348,11),(696,348,12),(697,349,11),(698,349,12),(699,350,11),(700,350,12),(701,351,11),(702,351,12),(703,352,11),(704,352,12),(705,353,11),(706,353,12),(707,354,11),(708,354,12),(709,355,11),(710,355,12),(711,356,11),(712,356,12),(713,357,11),(714,357,12);
/*!40000 ALTER TABLE `formula_formula_tag_relation` ENABLE KEYS */;
UNLOCK TABLES;

--
-- Table structure for table `forum_comment`
--

DROP TABLE IF EXISTS `forum_comment`;
/*!40101 SET @saved_cs_client     = @@character_set_client */;
/*!50503 SET character_set_client = utf8mb4 */;
CREATE TABLE `forum_comment` (
  `id` bigint NOT NULL AUTO_INCREMENT,
  `content` longtext NOT NULL,
  `like_count` int NOT NULL,
  `dislike_count` int NOT NULL,
  `is_deleted` tinyint(1) NOT NULL,
  `is_hidden` tinyint(1) NOT NULL,
  `created_at` datetime(6) NOT NULL,
  `updated_at` datetime(6) NOT NULL,
  `author_id` bigint NOT NULL,
  `parent_id` bigint DEFAULT NULL,
  `post_id` bigint NOT NULL,
  PRIMARY KEY (`id`),
  KEY `forum_comment_author_id_9e60eecd_fk_accounts_user_id` (`author_id`),
  KEY `forum_comment_parent_id_4c29b530_fk_forum_comment_id` (`parent_id`),
  KEY `forum_comment_post_id_eb329692_fk_forum_post_id` (`post_id`),
  KEY `forum_comment_created_at_13bd6261` (`created_at`),
  CONSTRAINT `forum_comment_author_id_9e60eecd_fk_accounts_user_id` FOREIGN KEY (`author_id`) REFERENCES `accounts_user` (`id`),
  CONSTRAINT `forum_comment_parent_id_4c29b530_fk_forum_comment_id` FOREIGN KEY (`parent_id`) REFERENCES `forum_comment` (`id`),
  CONSTRAINT `forum_comment_post_id_eb329692_fk_forum_post_id` FOREIGN KEY (`post_id`) REFERENCES `forum_post` (`id`)
) ENGINE=InnoDB AUTO_INCREMENT=18 DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_0900_ai_ci;
/*!40101 SET character_set_client = @saved_cs_client */;

--
-- Dumping data for table `forum_comment`
--

LOCK TABLES `forum_comment` WRITE;
/*!40000 ALTER TABLE `forum_comment` DISABLE KEYS */;
INSERT INTO `forum_comment` VALUES (1,'这篇教程太棒了！终于弄懂了F2L！',0,0,0,0,'2026-06-05 16:38:15.636398','2026-06-05 16:38:15.636471',10,NULL,1),(2,'这篇教程太棒了！终于弄懂了F2L！',1,0,0,0,'2026-06-05 16:39:09.723151','2026-06-05 16:39:09.723173',10,NULL,2),(3,'不客气，能帮到你就好！',0,0,0,0,'2026-06-05 16:42:12.815752','2026-06-05 16:42:12.815774',10,2,2),(4,'终于把帖子显示整好了',1,0,0,1,'2026-06-05 19:48:18.691713','2026-06-05 19:48:18.693265',10,NULL,3),(16,'评论回复',0,0,1,0,'2026-09-07 10:54:55.050902','2026-09-07 10:54:55.050933',6,3,2),(17,'这是什么公式',0,0,0,0,'2026-12-05 17:44:07.523904','2026-12-05 17:44:07.523925',10,NULL,21);
/*!40000 ALTER TABLE `forum_comment` ENABLE KEYS */;
UNLOCK TABLES;

--
-- Table structure for table `forum_comment_like`
--

DROP TABLE IF EXISTS `forum_comment_like`;
/*!40101 SET @saved_cs_client     = @@character_set_client */;
/*!50503 SET character_set_client = utf8mb4 */;
CREATE TABLE `forum_comment_like` (
  `id` bigint NOT NULL AUTO_INCREMENT,
  `is_like` tinyint(1) NOT NULL,
  `created_at` datetime(6) NOT NULL,
  `comment_id` bigint NOT NULL,
  `user_id` bigint NOT NULL,
  PRIMARY KEY (`id`),
  UNIQUE KEY `forum_comment_like_comment_id_user_id_d60aefe4_uniq` (`comment_id`,`user_id`),
  KEY `forum_comment_like_user_id_d8a40fcd_fk_accounts_user_id` (`user_id`),
  CONSTRAINT `forum_comment_like_comment_id_b7b768e7_fk_forum_comment_id` FOREIGN KEY (`comment_id`) REFERENCES `forum_comment` (`id`),
  CONSTRAINT `forum_comment_like_user_id_d8a40fcd_fk_accounts_user_id` FOREIGN KEY (`user_id`) REFERENCES `accounts_user` (`id`)
) ENGINE=InnoDB AUTO_INCREMENT=44 DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_0900_ai_ci;
/*!40101 SET character_set_client = @saved_cs_client */;

--
-- Dumping data for table `forum_comment_like`
--

LOCK TABLES `forum_comment_like` WRITE;
/*!40000 ALTER TABLE `forum_comment_like` DISABLE KEYS */;
INSERT INTO `forum_comment_like` VALUES (36,1,'2026-06-10 14:50:32.478033',2,10),(43,1,'2026-08-18 08:19:42.933607',4,10);
/*!40000 ALTER TABLE `forum_comment_like` ENABLE KEYS */;
UNLOCK TABLES;

--
-- Table structure for table `forum_post`
--

DROP TABLE IF EXISTS `forum_post`;
/*!40101 SET @saved_cs_client     = @@character_set_client */;
/*!50503 SET character_set_client = utf8mb4 */;
CREATE TABLE `forum_post` (
  `id` bigint NOT NULL AUTO_INCREMENT,
  `title` varchar(200) NOT NULL,
  `content` longtext NOT NULL,
  `content_md` longtext NOT NULL,
  `view_count` int NOT NULL,
  `like_count` int NOT NULL,
  `comment_count` int NOT NULL,
  `collect_count` int NOT NULL,
  `is_pinned` tinyint(1) NOT NULL,
  `is_essence` tinyint(1) NOT NULL,
  `is_closed` tinyint(1) NOT NULL,
  `status` varchar(20) NOT NULL,
  `report_count` int NOT NULL,
  `created_at` datetime(6) NOT NULL,
  `updated_at` datetime(6) NOT NULL,
  `author_id` bigint NOT NULL,
  PRIMARY KEY (`id`),
  KEY `forum_post_author__f7ff0a_idx` (`author_id`,`created_at` DESC),
  KEY `forum_post_created_543ce4_idx` (`created_at` DESC),
  KEY `forum_post_status_56aec8_idx` (`status`,`created_at` DESC),
  KEY `forum_post_title_d13f3075` (`title`),
  KEY `forum_post_created_at_ecff5f37` (`created_at`),
  CONSTRAINT `forum_post_author_id_609b7963_fk_accounts_user_id` FOREIGN KEY (`author_id`) REFERENCES `accounts_user` (`id`)
) ENGINE=InnoDB AUTO_INCREMENT=22 DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_0900_ai_ci;
/*!40101 SET character_set_client = @saved_cs_client */;

--
-- Dumping data for table `forum_post`
--

LOCK TABLES `forum_post` WRITE;
/*!40000 ALTER TABLE `forum_post` DISABLE KEYS */;
INSERT INTO `forum_post` VALUES (1,'【新手必看】三阶魔方零基础入门教程','# 三阶魔方零基础入门教程\n\n## 前言\n魔方并不难，只要掌握了方法，任何人都可以学会还原三阶魔方。\n\n## 第一步：底层十字\n在底面拼出一个白色十字，且棱块侧面颜色与中心块对齐。\n\n## 第二步：底层角块\n完成白色面，同时底层四周颜色对齐。\n\n## 第三步：中层棱块\n还原第二层（中间层）的四个棱块。\n\n## 第四步：顶层十字\n在顶层拼出黄色十字。\n\n## 第五步：顶层面位\n将顶层全部变成黄色。\n\n## 第六步：顶层角块归位\n调整顶层角块位置。\n\n## 第七步：顶层棱块归位\n最后一步，完成整个魔方！\n\n祝大家早日学会魔方！🎉','',10,1,1,0,1,1,0,'published',0,'2026-06-05 09:55:10.802878','2026-06-05 09:55:10.802918',11),(2,'CFOP速拧教程 - F2L理解法','# CFOP进阶教程：F2L理解法\n\n## 什么是F2L？\nF2L（First Two Layers）是CFOP速拧法的第二步，指同时还原前两层。\n\n## 核心思想\nF2L的本质是把一对\"角块+棱块\"组合起来放入正确的位置。\n\n## 常用F2L公式\n\n| 情况 | 公式 |\n|------|------|\n| 角棱相连 | `U R U\' R\'` |\n| 角棱分离 | `R U R\'` |\n| 角棱背面 | `R U2 R\' U R U R\'` |\n\n## 练习技巧\n1. 慢速练习，理解原理\n2. 找规律，观察相对位置\n3. 预判下一组\n\nF2L熟练后，成绩可轻松进入30秒！💪','',66,2,2,1,0,1,0,'published',0,'2026-06-05 09:55:10.823840','2026-06-05 09:55:10.823875',11),(3,'魔方公式记忆技巧分享','# 魔方公式记忆技巧\n\n## 肌肉记忆法\n不要死记硬背公式字母，而是通过反复练习形成肌肉记忆。\n\n## 分段记忆\n将长公式分成几个小段，逐段练习后连接。\n\n## 镜像对称\n很多公式是左右对称的，记住一个就能推导出另一个。\n\n## 故事联想\n为公式中的转动编一个故事，帮助记忆。\n\n## 每天10分钟\n坚持每天练习，比一次性练很久效果更好。\n\n大家有什么好的记忆方法？欢迎分享！','',20,1,3,1,0,0,0,'published',0,'2026-06-05 09:55:10.841141','2026-06-05 09:55:10.841164',11),(4,'三阶魔方CFOP教程新标题','这是教程内容，使用Markdown格式\r\n![bh01_cropped](/media/forum/posts/2026/08/bh01_cropped_compressed.webp)','',40,2,1,0,0,0,0,'deleted',0,'2026-06-05 09:56:27.071163','2026-08-23 17:37:15.842443',10),(5,'发布新帖子','# 魔方\r\n## 标题二\r\n### 标题三\r\n```\r\n公式如下\r\npython\r\n```','',31,1,0,1,0,0,0,'deleted',0,'2026-06-12 10:08:08.741039','2026-06-12 10:52:53.080432',10),(6,'再发一篇新帖子（修改）','# CFOP 速拧学习方法\r\n\r\n## 什么是 CFOP？\r\n\r\nCFOP 是目前最主流的魔方速拧解法，由四个步骤组成：\r\n\r\n1. **C（Cross）**——底面十字\r\n2. **F（F2L）**——前两层\r\n3. **O（OLL）**——顶面朝向\r\n4. **P（PLL）**——顶层排列\r\n\r\n## 学习顺序建议\r\n\r\n| 阶段 | 内容                                 | 目标时间 |\r\n| ---- | ------------------------------------ | -------- |\r\n| 入门 | C + 4个基本公式                      | 60秒     |\r\n| 进阶 | F2L理解法 + 7个十字OLL + 4个PLL      | 30秒     |\r\n| 熟练 | F2L 41种情况 + 全部OLL(57) + PLL(21) | 15秒内   |\r\n\r\n## 实用技巧\r\n\r\n- **C**：八步内完成十字，学会盲拧预判\r\n- **F2L**：先理解“藏角藏棱”原理，不建议死记公式\r\n- **OLL**：先学十字后的7条，其他慢慢补充\r\n- **PLL**：优先学三棱换、三角换、邻角对棱换等高频公式\r\n\r\n## 资源推荐\r\n\r\n- 网站：`algdb.net` 公式库\r\n- 视频：J Perm 教学频道\r\n- App：Cube Station 计时练习\r\n\r\n> 每天练习20分钟，两个月基本可以进30秒。公式不是越多越好，**指法流畅**比记全更重要。','',4,0,0,0,0,0,0,'deleted',0,'2026-06-12 10:25:11.426914','2026-06-12 10:47:10.140862',10),(7,'返回格式测试','这是教程内容，使用Markdown格式...','',1,0,0,0,0,0,0,'deleted',0,'2026-06-12 10:28:11.697133','2026-06-12 10:28:11.697157',10),(8,'再发一篇新帖子2修改','# CFOP 速拧学习方法\r\n\r\n## 什么是 CFOP？\r\n\r\nCFOP 是目前最主流的魔方速拧解法，由四个步骤组成：\r\n\r\n1. **C（Cross）**——底面十字\r\n2. **F（F2L）**——前两层\r\n3. **O（OLL）**——顶面朝向\r\n4. **P（PLL）**——顶层排列\r\n\r\n## 学习顺序建议\r\n\r\n| 阶段 | 内容                                 | 目标时间 |\r\n| ---- | ------------------------------------ | -------- |\r\n| 入门 | C + 4个基本公式                      | 60秒     |\r\n| 进阶 | F2L理解法 + 7个十字OLL + 4个PLL      | 30秒     |\r\n| 熟练 | F2L 41种情况 + 全部OLL(57) + PLL(21) | 15秒内   |\r\n\r\n## 实用技巧\r\n\r\n- **C**：八步内完成十字，学会盲拧预判\r\n- **F2L**：先理解“藏角藏棱”原理，不建议死记公式\r\n- **OLL**：先学十字后的7条，其他慢慢补充\r\n- **PLL**：优先学三棱换、三角换、邻角对棱换等高频公式\r\n\r\n## 资源推荐\r\n\r\n- 网站：`algdb.net` 公式库\r\n- 视频：J Perm 教学频道\r\n- App：Cube Station 计时练习\r\n\r\n> 每天练习20分钟，两个月基本可以进30秒。公式不是越多越好，**指法流畅**比记全更重要。','',5,0,0,0,0,0,0,'deleted',0,'2026-06-12 10:33:13.469010','2026-06-12 10:34:08.659699',10),(9,'返回格式测试','这是教程内容，使用Markdown格式...','',0,0,0,0,0,0,0,'deleted',0,'2026-06-12 10:38:10.289770','2026-06-12 10:38:10.289796',10),(10,'F2L公式','![F2L-07](/media/formulas/F2L_Images/F2L_007.png)\r\n\r\n# 发文测试，F2L','',35,0,0,0,0,0,0,'deleted',0,'2026-07-25 10:01:52.570561','2026-07-25 12:07:25.090391',10),(11,'111111','![F2L-05](/media/formulas/F2L_Images/F2L_005.png)![F2L-10](/media/formulas/F2L_Images/F2L_010.png)![admin](/media/forum/posts/2026/07/admin.png)![bh01](/media/forum/posts/2026/07/bh01_m3QZaCZ.png)![admin](/media/forum/posts/2026/07/admin_g2v0Okt.png)','',17,0,0,0,0,0,0,'deleted',0,'2026-07-25 10:53:46.442350','2026-07-25 12:07:44.919342',10),(12,'测试多图帖子','![F2L-01](/media/formulas/F2L_Images/F2L_001.png)\n![F2L-02](/media/formulas/F2L_Images/F2L_002.png)\n![F2L-03](/media/formulas/F2L_Images/F2L_003.png)','',1,0,0,0,0,0,0,'deleted',0,'2026-07-25 10:57:30.527408','2026-07-25 10:57:30.527435',10),(13,'111111','![F2L-09](/media/formulas/F2L_Images/F2L_009.png)\r\n![F2L-07](/media/formulas/F2L_Images/F2L_007.png)\r\n![F2L-03](/media/formulas/F2L_Images/F2L_003.png)\r\n![admin_cropped](/media/forum/posts/2026/07/admin_cropped_compressed.webp)','',27,0,0,1,0,0,0,'deleted',0,'2026-07-25 11:00:14.679846','2026-07-25 15:01:42.047184',10),(14,'这是一个标题','**这是一个标题**\r\n![图片](/media/forum/posts/2026/08/image_compressed.webp)','**这是一个标题**\r\n![图片](/media/forum/posts/2026/08/image_compressed.webp)',6,0,0,0,0,0,0,'deleted',0,'2026-08-18 09:52:53.529089','2026-08-23 17:35:41.980834',17),(18,'三阶魔方零基础入门教程：七步还原法','# 三阶魔方零基础入门教程：七步还原法\n\n## 前言\n\n魔方并不难，只要掌握了方法，任何人都可以学会还原三阶魔方。本教程采用层先法（七步还原法），只需记住几个基础公式，半小时内就能完成第一次还原。\n\n## 魔方基础知识\n\n魔方有 6 个中心块、8 个角块、12 个棱块，共 26 个块组成。中心块只有 1 个颜色，角块有 3 个颜色，棱块有 2 个颜色。\n\n![三阶魔方入门步骤示意图](/media/forum/posts/2026/08/01_beginner_steps_compressed_Q9TJAr8.webp)\n\n**公式符号说明：**\n\n| 符号 | 含义 |\n|------|------|\n| R | 右面顺时针 90° |\n| L | 左面顺时针 90° |\n| U | 上面顺时针 90° |\n| D | 下面顺时针 90° |\n| F | 前面顺时针 90° |\n| B | 后面顺时针 90° |\n| R\' | 右面逆时针 90°（撇号表示逆转） |\n| R2 | 右面转 180° |\n\n本教程以白色为底面。\n\n## 第一步：小白花（顶层架十字）\n\n**目标**：在黄色中心块的周围，把四个白色棱块凑到黄色面上，形成一朵小白花。\n\n![小白花步骤](/media/forum/posts/2026/08/02_white_cross_compressed_zzrbUrX.webp)\n\n找到黄色的中心块，保持黄色中心块在上。然后找四个白色的棱块，把它们逐个移到黄色面：\n\n- 如果白色棱块在中间层，让白色面对着自己，向上转动左手或右手一次\n- 如果白色棱块在底层，向上转动两次\n\n这步不需要公式，靠直觉完成。\n\n## 第二步：底棱归位（白色十字）\n\n**目标**：把四个白色棱块翻到底面，形成白色十字，且侧面颜色与中心块对齐。\n\n![底棱归位](/media/forum/posts/2026/08/03_bottom_edges_compressed_EXRdHjC.webp)\n\n完成了小白花后，保持黄色面朝上。看魔方右边中心块是什么颜色，转动黄色顶层，让白色棱块的侧边颜色和右边中心块颜色一致，然后转动右手两次，该白色棱块就回到正确位置。\n\n重复四次，完成白色十字。\n\n## 第三步：底角归位（完成第一层）\n\n**目标**：把四个带白色的角块归位，完成第一层。\n\n![底角归位](/media/forum/posts/2026/08/04_bottom_corners_compressed_xDi2DPs.webp)\n\n从顶层找有白色的角块，念出该角块的另外两个颜色，把该角块放在两个对应颜色中心块的中间。\n\n**右手公式**：R U R\' U\'（重复做直到角块归位）\n\n**左手公式**：L\' U\' L U（重复做直到角块归位）\n\n- 如果角块白色朝上，靠近右手用右手公式三遍，靠近左手用左手公式三遍\n- 如果角块白色对着自己，用右手公式一遍\n\n## 第四步：中棱归位（完成第二层）\n\n**目标**：把第二层的四个棱块归位，完成前两层。\n\n在顶层找不含黄色的棱块，将其侧面颜色与中心块对齐，然后根据需要向左或向右放入。\n\n**向右放入公式**：U R U\' R\' U\' F\' U F\n\n**向左放入公式**：U\' L\' U L U F U\' F\'\n\n## 第五步：顶层十字\n\n**目标**：在顶面拼出黄色十字。\n\n顶层棱块只有四种情况：点、一字、L 形、十字。使用一个公式在四种情况间切换：\n\n**公式**：F R U R\' U\' F\'\n\n- 点 → 做 3 次公式\n- L 形 → 做 2 次公式\n- 一字 → 做 1 次公式\n\n## 第六步：顶面全黄\n\n**目标**：将顶层全部变成黄色。\n\n![顶层角块情况](/media/forum/posts/2026/08/06_top_corners_compressed_9BJqH0s.webp)\n\n顶面四角有 8 种情况（1 种已对好 + 7 种需要翻转）。\n\n**核心公式**：R\' U\' R U\'\n\n将已对好的角放在左后角位置，重复做公式直到该角黄色朝上，然后转动上层到下一个角，继续。\n\n## 第七步：顶层归位\n\n**目标**：调整顶层角块和棱块的顺序，完成还原。\n\n**角块归位公式**：R\' F R\' B2 R F\' R\' B2 R2\n\n**棱块归位公式**：R U\' R U R U R U\' R\' U\' R2\n\n完成！\n\n## 练习建议\n\n1. 先理解每一步的目标，不要死记公式\n2. 每步练熟再进入下一步\n3. 每天练习 15-30 分钟，一周内可稳定还原\n4. 熟练后可学习 CFOP 法提速','# 三阶魔方零基础入门教程：七步还原法\n\n## 前言\n\n魔方并不难，只要掌握了方法，任何人都可以学会还原三阶魔方。本教程采用层先法（七步还原法），只需记住几个基础公式，半小时内就能完成第一次还原。\n\n## 魔方基础知识\n\n魔方有 6 个中心块、8 个角块、12 个棱块，共 26 个块组成。中心块只有 1 个颜色，角块有 3 个颜色，棱块有 2 个颜色。\n\n![三阶魔方入门步骤示意图](/media/forum/posts/2026/08/01_beginner_steps_compressed_Q9TJAr8.webp)\n\n**公式符号说明：**\n\n| 符号 | 含义 |\n|------|------|\n| R | 右面顺时针 90° |\n| L | 左面顺时针 90° |\n| U | 上面顺时针 90° |\n| D | 下面顺时针 90° |\n| F | 前面顺时针 90° |\n| B | 后面顺时针 90° |\n| R\' | 右面逆时针 90°（撇号表示逆转） |\n| R2 | 右面转 180° |\n\n本教程以白色为底面。\n\n## 第一步：小白花（顶层架十字）\n\n**目标**：在黄色中心块的周围，把四个白色棱块凑到黄色面上，形成一朵小白花。\n\n![小白花步骤](/media/forum/posts/2026/08/02_white_cross_compressed_zzrbUrX.webp)\n\n找到黄色的中心块，保持黄色中心块在上。然后找四个白色的棱块，把它们逐个移到黄色面：\n\n- 如果白色棱块在中间层，让白色面对着自己，向上转动左手或右手一次\n- 如果白色棱块在底层，向上转动两次\n\n这步不需要公式，靠直觉完成。\n\n## 第二步：底棱归位（白色十字）\n\n**目标**：把四个白色棱块翻到底面，形成白色十字，且侧面颜色与中心块对齐。\n\n![底棱归位](/media/forum/posts/2026/08/03_bottom_edges_compressed_EXRdHjC.webp)\n\n完成了小白花后，保持黄色面朝上。看魔方右边中心块是什么颜色，转动黄色顶层，让白色棱块的侧边颜色和右边中心块颜色一致，然后转动右手两次，该白色棱块就回到正确位置。\n\n重复四次，完成白色十字。\n\n## 第三步：底角归位（完成第一层）\n\n**目标**：把四个带白色的角块归位，完成第一层。\n\n![底角归位](/media/forum/posts/2026/08/04_bottom_corners_compressed_xDi2DPs.webp)\n\n从顶层找有白色的角块，念出该角块的另外两个颜色，把该角块放在两个对应颜色中心块的中间。\n\n**右手公式**：R U R\' U\'（重复做直到角块归位）\n\n**左手公式**：L\' U\' L U（重复做直到角块归位）\n\n- 如果角块白色朝上，靠近右手用右手公式三遍，靠近左手用左手公式三遍\n- 如果角块白色对着自己，用右手公式一遍\n\n## 第四步：中棱归位（完成第二层）\n\n**目标**：把第二层的四个棱块归位，完成前两层。\n\n在顶层找不含黄色的棱块，将其侧面颜色与中心块对齐，然后根据需要向左或向右放入。\n\n**向右放入公式**：U R U\' R\' U\' F\' U F\n\n**向左放入公式**：U\' L\' U L U F U\' F\'\n\n## 第五步：顶层十字\n\n**目标**：在顶面拼出黄色十字。\n\n顶层棱块只有四种情况：点、一字、L 形、十字。使用一个公式在四种情况间切换：\n\n**公式**：F R U R\' U\' F\'\n\n- 点 → 做 3 次公式\n- L 形 → 做 2 次公式\n- 一字 → 做 1 次公式\n\n## 第六步：顶面全黄\n\n**目标**：将顶层全部变成黄色。\n\n![顶层角块情况](/media/forum/posts/2026/08/06_top_corners_compressed_9BJqH0s.webp)\n\n顶面四角有 8 种情况（1 种已对好 + 7 种需要翻转）。\n\n**核心公式**：R\' U\' R U\'\n\n将已对好的角放在左后角位置，重复做公式直到该角黄色朝上，然后转动上层到下一个角，继续。\n\n## 第七步：顶层归位\n\n**目标**：调整顶层角块和棱块的顺序，完成还原。\n\n**角块归位公式**：R\' F R\' B2 R F\' R\' B2 R2\n\n**棱块归位公式**：R U\' R U R U R U\' R\' U\' R2\n\n完成！\n\n## 练习建议\n\n1. 先理解每一步的目标，不要死记公式\n2. 每步练熟再进入下一步\n3. 每天练习 15-30 分钟，一周内可稳定还原\n4. 熟练后可学习 CFOP 法提速',3,0,0,0,0,0,0,'published',0,'2026-08-23 18:04:10.569001','2026-08-23 18:04:10.569072',6),(19,'CFOP 速拧入门：4 步还原 + 7 条核心公式','# CFOP 速拧入门：4 步还原 + 7 条核心公式\n\n## CFOP 是什么\n\nCFOP 是四个英文首字母：\n\n- **C**ross — 白十字\n- **F**2L — First Two Layers，前两层\n- **O**LL — Orientation of Last Layer，顶面定向\n- **P**LL — Permutation of Last Layer，顶层置换\n\n四步对应四个还原阶段。世界纪录 3.13 秒就是用这套方法。\n\n## WCA 标准记号\n\n魔方公式全世界只用一套记号——WCA 标准记号：\n\n```\nR = Right  L = Left\nU = Up     D = Down\nF = Front  B = Back\n```\n\n撇号 ` \' ` 表示逆时针，读作 prime。`2` 表示 180°。\n\n**入门必记**：`R U R\' U\'`（sexy move），重复 6 次回到初始状态。这是 CFOP 大量公式的基础结构。\n\n## 第 1 步：白十字（Cross）\n\n**目标**：在底面拼出白十字。\n\n四个白色棱块要白色朝下、侧面对齐周围中心块。这步靠直觉，无公式，15 秒内完成。\n\n## 第 2 步：F2L（前两层）\n\n**目标**：把第二层中段的角块 + 棱块同时插入。\n\n每个角块和对应的棱块配对，4 对完成 = 前两层完成。\n\n**直觉 F2L 三要素**：\n\n```\n基本插入：  R U R\'\n反向插入：  R U\' R\'\n配对前奏：  y\' R U R\'（或 F U F\'）\n```\n\n入门阶段记 5-10 个高频 case 即可，剩下用直觉推导。完整 41 case 是 sub-20 秒以后的事。\n\n## 第 3 步：OLL（顶面定向）\n\n**目标**：顶层 9 块全部黄色朝上。\n\n新手用 two-look OLL，只需 10 条公式：\n\n### Step 3a：顶十字（3 条）\n\n```\n点（无任何朝上）：F R U R\' U\' F\' + 下一步公式\nL 形：F U R U\' R\' F\'\n横线：F R U R\' U\' F\'\n```\n\n### Step 3b：顶面（7 条，Sune 最高频）\n\n最经典的 Sune：\n\n```\nR U R\' U R U2 R\'\n```\n\nSune 是 CFOP 的 hello world——三个角朝上、一个朝侧的 case 用它。\n\n## 第 4 步：PLL（顶层置换）\n\n**目标**：把顶层每块挪到正确位置。\n\n新手用 two-look PLL，只需 7 条公式：\n\n### Step 4a：顶棱置换（3 条）\n\n```\nU-Perm（逆向）：R U\' R U R U R U\' R\' U\' R2\nU-Perm（顺向）：R2 U R U R\' U\' R\' U\' R\' U R\'\nH-Perm：M2 U M2 U2 M2 U M2\n```\n\n### Step 4b：顶角置换（4 条）\n\n最高频是 T-Perm 和 J-Perm：\n\n```\nT-Perm：R U R\' U\' R\' F R2 U\' R\' U\' R U R\' F\'\nJ-Perm：R U R\' F\' R U R\' U\' R\' F R2 U\' R\'\n```\n\n## Two-look CFOP 完整公式表\n\n新手只背这 17 条就能跑通完整 CFOP：\n\n| 阶段 | 公式数 | 关键 |\n|------|--------|------|\n| 顶十字（OLL a） | 3 | 点 / L / 线 |\n| 顶面（OLL b） | 7 | Sune / Anti-Sune 等 |\n| 顶棱置换（PLL a） | 3 | U-Perm × 2 / H-Perm |\n| 顶角置换（PLL b） | 4 | T / Y / J-Perm × 2 |\n\n**17 条公式 + 直觉 F2L = 完整 CFOP**。预期速度：练 1-2 月稳定 sub-90 秒，3 个月 sub-60。\n\n## 速度突破路径\n\n- **sub-2 分钟 → sub-90 秒**：练 lookahead（做当前步时眼看下一步）\n- **sub-90 → sub-60**：升级 1-look CFOP（OLL 57 + PLL 21 全背）\n- **sub-60 → sub-30**：finger tricks + 优化算法\n- **sub-30 → sub-20**：心态 + 大量比赛\n\n## 学习节奏建议\n\n1. 第 1 周：学懂 WCA 记号 + 还原一次\n2. 第 2-4 周：稳定还原 + 巩固 17 条公式\n3. 第 1-3 月：F2L 直觉化 + lookahead，sub-60\n4. 第 4-12 月：升级 1-look，sub-30','# CFOP 速拧入门：4 步还原 + 7 条核心公式\n\n## CFOP 是什么\n\nCFOP 是四个英文首字母：\n\n- **C**ross — 白十字\n- **F**2L — First Two Layers，前两层\n- **O**LL — Orientation of Last Layer，顶面定向\n- **P**LL — Permutation of Last Layer，顶层置换\n\n四步对应四个还原阶段。世界纪录 3.13 秒就是用这套方法。\n\n## WCA 标准记号\n\n魔方公式全世界只用一套记号——WCA 标准记号：\n\n```\nR = Right  L = Left\nU = Up     D = Down\nF = Front  B = Back\n```\n\n撇号 ` \' ` 表示逆时针，读作 prime。`2` 表示 180°。\n\n**入门必记**：`R U R\' U\'`（sexy move），重复 6 次回到初始状态。这是 CFOP 大量公式的基础结构。\n\n## 第 1 步：白十字（Cross）\n\n**目标**：在底面拼出白十字。\n\n四个白色棱块要白色朝下、侧面对齐周围中心块。这步靠直觉，无公式，15 秒内完成。\n\n## 第 2 步：F2L（前两层）\n\n**目标**：把第二层中段的角块 + 棱块同时插入。\n\n每个角块和对应的棱块配对，4 对完成 = 前两层完成。\n\n**直觉 F2L 三要素**：\n\n```\n基本插入：  R U R\'\n反向插入：  R U\' R\'\n配对前奏：  y\' R U R\'（或 F U F\'）\n```\n\n入门阶段记 5-10 个高频 case 即可，剩下用直觉推导。完整 41 case 是 sub-20 秒以后的事。\n\n## 第 3 步：OLL（顶面定向）\n\n**目标**：顶层 9 块全部黄色朝上。\n\n新手用 two-look OLL，只需 10 条公式：\n\n### Step 3a：顶十字（3 条）\n\n```\n点（无任何朝上）：F R U R\' U\' F\' + 下一步公式\nL 形：F U R U\' R\' F\'\n横线：F R U R\' U\' F\'\n```\n\n### Step 3b：顶面（7 条，Sune 最高频）\n\n最经典的 Sune：\n\n```\nR U R\' U R U2 R\'\n```\n\nSune 是 CFOP 的 hello world——三个角朝上、一个朝侧的 case 用它。\n\n## 第 4 步：PLL（顶层置换）\n\n**目标**：把顶层每块挪到正确位置。\n\n新手用 two-look PLL，只需 7 条公式：\n\n### Step 4a：顶棱置换（3 条）\n\n```\nU-Perm（逆向）：R U\' R U R U R U\' R\' U\' R2\nU-Perm（顺向）：R2 U R U R\' U\' R\' U\' R\' U R\'\nH-Perm：M2 U M2 U2 M2 U M2\n```\n\n### Step 4b：顶角置换（4 条）\n\n最高频是 T-Perm 和 J-Perm：\n\n```\nT-Perm：R U R\' U\' R\' F R2 U\' R\' U\' R U R\' F\'\nJ-Perm：R U R\' F\' R U R\' U\' R\' F R2 U\' R\'\n```\n\n## Two-look CFOP 完整公式表\n\n新手只背这 17 条就能跑通完整 CFOP：\n\n| 阶段 | 公式数 | 关键 |\n|------|--------|------|\n| 顶十字（OLL a） | 3 | 点 / L / 线 |\n| 顶面（OLL b） | 7 | Sune / Anti-Sune 等 |\n| 顶棱置换（PLL a） | 3 | U-Perm × 2 / H-Perm |\n| 顶角置换（PLL b） | 4 | T / Y / J-Perm × 2 |\n\n**17 条公式 + 直觉 F2L = 完整 CFOP**。预期速度：练 1-2 月稳定 sub-90 秒，3 个月 sub-60。\n\n## 速度突破路径\n\n- **sub-2 分钟 → sub-90 秒**：练 lookahead（做当前步时眼看下一步）\n- **sub-90 → sub-60**：升级 1-look CFOP（OLL 57 + PLL 21 全背）\n- **sub-60 → sub-30**：finger tricks + 优化算法\n- **sub-30 → sub-20**：心态 + 大量比赛\n\n## 学习节奏建议\n\n1. 第 1 周：学懂 WCA 记号 + 还原一次\n2. 第 2-4 周：稳定还原 + 巩固 17 条公式\n3. 第 1-3 月：F2L 直觉化 + lookahead，sub-60\n4. 第 4-12 月：升级 1-look，sub-30',1,0,0,0,0,0,0,'published',0,'2026-08-23 18:04:10.769912','2026-08-23 18:04:10.769932',6),(20,'魔方顶层还原技巧：十字与角块详解','# 魔方顶层还原技巧：十字与角块详解\n\n## 顶层十字（第四步）\n\n完成前两层后，我们要在顶面画出十字。这步只需一个算法，但需要根据顶面棱块的不同形态来判断使用次数。\n\n### 四种棱块形态\n\n顶层棱块只有四种可能：\n\n| 形态 | 概率 | 需要做公式次数 |\n|------|------|--------------|\n| 点（无棱块朝上） | 1/8 | 3 次 |\n| L 形 | 1/4 | 2 次 |\n| 一字 | 1/2 | 1 次 |\n| 十字（已完成） | 1/8 | 0 次 |\n\n![顶层十字四种情况](/media/forum/posts/2026/08/05_top_cross_cases_compressed_twH3ky7.webp)\n\n### 核心算法\n\n```\nR\' U\' F\' U F R\n```\n\n这个算法会按顺序在四种形态间切换：点 → L 形 → 一字 → 十字。每次使用前需按图示调整魔方方位。\n\n**一字形态的捷径**：也可以用 `R\' F\' U\' F U R`，这是一字直接到十字的逆算法。\n\n### 常见误区\n\n如果你的魔方出现了不在以上四种情况中的形态，说明魔方被组装错了。棱块的朝向有数学限制，单独翻转一个棱是不可能还原的，必须翻转两个棱才能恢复。\n\n## 顶面四角翻转（第五步）\n\n### 八种角块形态\n\n顶面四角有 8 种情况（1 种已对好 + 7 种需要翻转）：\n\n![顶面角块八种情况](/media/forum/posts/2026/08/06_top_corners_compressed_JCY6QLK.webp)\n\n七种情况的概率加起来是 26/27，剩下 1/27 概率是已经对好。\n\n### 核心算法\n\n```\nR\' U\' R U\'\n```\n\n**操作要点**：\n1. 将已经对好（黄色朝上）的角放在左后角位置\n2. 重复做算法，直到当前角块黄色朝上\n3. 转动上层到下一个未对好的角\n4. 继续重复，直到四个角全部对好\n\n**注意**：做算法过程中魔方看起来会变乱，但只要按照规则操作，最后会恢复。这是新手最容易放弃的一步，坚持做下去就好。\n\n### 角块形态的概率原理\n\n角块朝向只有 3 种（0°、120°、240°），4 个角的朝向标记之和必须是 3 的整数倍。这个数学限制决定了只有 8 种合法形态。如果出现不合法形态，说明魔方被拆装错了，需要手动调整角块朝向。\n\n## 顶层角块归位（第六步）\n\n**角块归位公式**：\n\n```\nR\' F R\' B2 R F\' R\' B2 R2\n```\n\n使用方法：把已还原面置于前面，未还原层两个角块颜色相同的面置于右面。找不到则任意放置，做一次后就会出现。\n\n## 顶层棱块归位（第七步）\n\n**棱块归位公式**：\n\n```\nR U\' R U R U R U\' R\' U\' R2\n```\n\n这是入门法的最后一步。做完后，整个魔方就还原了！\n\n## 练习建议\n\n- 顶层是入门法最难的部分，建议把每个算法单独练熟\n- 第五步最关键，多做几遍体会「看似打乱实则还原」的过程\n- 每个算法配合实物魔方练 10 遍以上形成肌肉记忆','# 魔方顶层还原技巧：十字与角块详解\n\n## 顶层十字（第四步）\n\n完成前两层后，我们要在顶面画出十字。这步只需一个算法，但需要根据顶面棱块的不同形态来判断使用次数。\n\n### 四种棱块形态\n\n顶层棱块只有四种可能：\n\n| 形态 | 概率 | 需要做公式次数 |\n|------|------|--------------|\n| 点（无棱块朝上） | 1/8 | 3 次 |\n| L 形 | 1/4 | 2 次 |\n| 一字 | 1/2 | 1 次 |\n| 十字（已完成） | 1/8 | 0 次 |\n\n![顶层十字四种情况](/media/forum/posts/2026/08/05_top_cross_cases_compressed_twH3ky7.webp)\n\n### 核心算法\n\n```\nR\' U\' F\' U F R\n```\n\n这个算法会按顺序在四种形态间切换：点 → L 形 → 一字 → 十字。每次使用前需按图示调整魔方方位。\n\n**一字形态的捷径**：也可以用 `R\' F\' U\' F U R`，这是一字直接到十字的逆算法。\n\n### 常见误区\n\n如果你的魔方出现了不在以上四种情况中的形态，说明魔方被组装错了。棱块的朝向有数学限制，单独翻转一个棱是不可能还原的，必须翻转两个棱才能恢复。\n\n## 顶面四角翻转（第五步）\n\n### 八种角块形态\n\n顶面四角有 8 种情况（1 种已对好 + 7 种需要翻转）：\n\n![顶面角块八种情况](/media/forum/posts/2026/08/06_top_corners_compressed_JCY6QLK.webp)\n\n七种情况的概率加起来是 26/27，剩下 1/27 概率是已经对好。\n\n### 核心算法\n\n```\nR\' U\' R U\'\n```\n\n**操作要点**：\n1. 将已经对好（黄色朝上）的角放在左后角位置\n2. 重复做算法，直到当前角块黄色朝上\n3. 转动上层到下一个未对好的角\n4. 继续重复，直到四个角全部对好\n\n**注意**：做算法过程中魔方看起来会变乱，但只要按照规则操作，最后会恢复。这是新手最容易放弃的一步，坚持做下去就好。\n\n### 角块形态的概率原理\n\n角块朝向只有 3 种（0°、120°、240°），4 个角的朝向标记之和必须是 3 的整数倍。这个数学限制决定了只有 8 种合法形态。如果出现不合法形态，说明魔方被拆装错了，需要手动调整角块朝向。\n\n## 顶层角块归位（第六步）\n\n**角块归位公式**：\n\n```\nR\' F R\' B2 R F\' R\' B2 R2\n```\n\n使用方法：把已还原面置于前面，未还原层两个角块颜色相同的面置于右面。找不到则任意放置，做一次后就会出现。\n\n## 顶层棱块归位（第七步）\n\n**棱块归位公式**：\n\n```\nR U\' R U R U R U\' R\' U\' R2\n```\n\n这是入门法的最后一步。做完后，整个魔方就还原了！\n\n## 练习建议\n\n- 顶层是入门法最难的部分，建议把每个算法单独练熟\n- 第五步最关键，多做几遍体会「看似打乱实则还原」的过程\n- 每个算法配合实物魔方练 10 遍以上形成肌肉记忆',9,1,0,0,0,0,0,'published',0,'2026-08-23 18:04:10.800078','2026-08-23 18:04:10.800118',6),(21,'四向F2L右后入槽（1）','![图片](/media/forum/posts/2026/08/image_compressed_XoR5e1S.webp)\r\n分享一个比较常见的F2L公式','![图片](/media/forum/posts/2026/08/image_compressed_XoR5e1S.webp)\r\n分享一个比较常见的F2L公式',11,1,1,1,0,0,0,'published',0,'2026-08-26 09:44:02.970607','2026-08-26 09:44:02.970667',6);
/*!40000 ALTER TABLE `forum_post` ENABLE KEYS */;
UNLOCK TABLES;

--
-- Table structure for table `forum_post_collect`
--

DROP TABLE IF EXISTS `forum_post_collect`;
/*!40101 SET @saved_cs_client     = @@character_set_client */;
/*!50503 SET character_set_client = utf8mb4 */;
CREATE TABLE `forum_post_collect` (
  `id` bigint NOT NULL AUTO_INCREMENT,
  `created_at` datetime(6) NOT NULL,
  `post_id` bigint NOT NULL,
  `user_id` bigint NOT NULL,
  PRIMARY KEY (`id`),
  UNIQUE KEY `forum_post_collect_post_id_user_id_3cbd7f97_uniq` (`post_id`,`user_id`),
  KEY `forum_post_collect_user_id_b2a3c9ad_fk_accounts_user_id` (`user_id`),
  CONSTRAINT `forum_post_collect_post_id_5e799cb7_fk_forum_post_id` FOREIGN KEY (`post_id`) REFERENCES `forum_post` (`id`),
  CONSTRAINT `forum_post_collect_user_id_b2a3c9ad_fk_accounts_user_id` FOREIGN KEY (`user_id`) REFERENCES `accounts_user` (`id`)
) ENGINE=InnoDB AUTO_INCREMENT=14 DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_0900_ai_ci;
/*!40101 SET character_set_client = @saved_cs_client */;

--
-- Dumping data for table `forum_post_collect`
--

LOCK TABLES `forum_post_collect` WRITE;
/*!40000 ALTER TABLE `forum_post_collect` DISABLE KEYS */;
INSERT INTO `forum_post_collect` VALUES (6,'2026-06-07 10:37:12.153830',2,10),(10,'2026-07-25 14:46:08.519848',13,10),(11,'2026-08-18 08:18:15.589309',3,10),(12,'2026-08-18 09:51:40.115423',5,17),(13,'2026-08-28 12:48:47.481639',21,6);
/*!40000 ALTER TABLE `forum_post_collect` ENABLE KEYS */;
UNLOCK TABLES;

--
-- Table structure for table `forum_post_image`
--

DROP TABLE IF EXISTS `forum_post_image`;
/*!40101 SET @saved_cs_client     = @@character_set_client */;
/*!50503 SET character_set_client = utf8mb4 */;
CREATE TABLE `forum_post_image` (
  `id` bigint NOT NULL AUTO_INCREMENT,
  `image` varchar(100) NOT NULL,
  `alt` varchar(200) NOT NULL,
  `order` int NOT NULL,
  `created_at` datetime(6) NOT NULL,
  `post_id` bigint DEFAULT NULL,
  PRIMARY KEY (`id`),
  KEY `forum_post_image_post_id_95977176_fk_forum_post_id` (`post_id`),
  CONSTRAINT `forum_post_image_post_id_95977176_fk_forum_post_id` FOREIGN KEY (`post_id`) REFERENCES `forum_post` (`id`)
) ENGINE=InnoDB AUTO_INCREMENT=38 DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_0900_ai_ci;
/*!40101 SET character_set_client = @saved_cs_client */;

--
-- Dumping data for table `forum_post_image`
--

LOCK TABLES `forum_post_image` WRITE;
/*!40000 ALTER TABLE `forum_post_image` DISABLE KEYS */;
INSERT INTO `forum_post_image` VALUES (2,'formulas/F2L_Images/F2L_007.png','公式缩略图',0,'2026-07-25 10:20:30.594850',10),(3,'forum/posts/2026/07/admin.png','admin_png',0,'2026-07-25 10:54:42.501816',11),(4,'forum/posts/2026/07/bh01_m3QZaCZ.png','bh01_png',0,'2026-07-25 10:55:47.760011',11),(5,'forum/posts/2026/07/admin_g2v0Okt.png','admin_png',0,'2026-07-25 10:56:36.573952',11),(6,'forum/posts/2026/07/admin_gqSlQE7.png','admin_png',0,'2026-07-25 10:57:11.725194',NULL),(7,'formulas/F2L_Images/F2L_001.png','公式缩略图',0,'2026-07-25 10:57:30.550732',12),(8,'formulas/F2L_Images/F2L_002.png','公式缩略图',1,'2026-07-25 10:57:30.569300',12),(9,'formulas/F2L_Images/F2L_003.png','公式缩略图',2,'2026-07-25 10:57:30.589398',12),(11,'formulas/F2L_Images/F2L_003.png','图片',0,'2026-07-25 12:07:12.371794',13),(12,'formulas/F2L_Images/F2L_007.png','图片',0,'2026-07-25 12:07:12.402786',13),(13,'formulas/F2L_Images/F2L_009.png','图片',0,'2026-07-25 12:07:12.424067',13),(14,'formulas/F2L_Images/F2L_005.png','图片',3,'2026-07-25 12:07:44.951916',11),(15,'formulas/F2L_Images/F2L_010.png','图片',3,'2026-07-25 12:07:44.972344',11),(16,'forum/posts/2026/07/admin_cropped_compressed.webp','admin_cropped_webp',0,'2026-07-25 15:01:14.517408',NULL),(17,'forum/posts/2026/07/admin_cropped_compressed.webp','图片',3,'2026-07-25 15:01:42.061366',13),(18,'forum/posts/2026/08/bh01_cropped_compressed.webp','bh01_cropped_webp',0,'2026-08-18 08:06:31.335942',NULL),(19,'forum/posts/2026/08/bh01_cropped_compressed.webp','图片',1,'2026-08-18 08:06:46.907381',4),(20,'forum/posts/2026/08/image_compressed.webp','image_png',0,'2026-08-18 09:52:46.403065',NULL),(21,'forum/posts/2026/08/image_compressed.webp','图片',0,'2026-08-18 09:52:53.540006',14),(29,'forum/posts/2026/08/01_beginner_steps_compressed_Q9TJAr8.webp','三阶魔方入门步骤示意图',0,'2026-08-23 18:04:10.685596',18),(30,'forum/posts/2026/08/02_white_cross_compressed_zzrbUrX.webp','小白花步骤',1,'2026-08-23 18:04:10.694751',18),(31,'forum/posts/2026/08/03_bottom_edges_compressed_EXRdHjC.webp','底棱归位',2,'2026-08-23 18:04:10.702962',18),(32,'forum/posts/2026/08/04_bottom_corners_compressed_xDi2DPs.webp','底角归位',3,'2026-08-23 18:04:10.721732',18),(33,'forum/posts/2026/08/06_top_corners_compressed_9BJqH0s.webp','顶层角块8种情况',4,'2026-08-23 18:04:10.752715',18),(34,'forum/posts/2026/08/05_top_cross_cases_compressed_twH3ky7.webp','顶层十字四种情况',0,'2026-08-23 18:04:10.818875',20),(35,'forum/posts/2026/08/06_top_corners_compressed_JCY6QLK.webp','顶面角块八种情况',1,'2026-08-23 18:04:10.827525',20),(36,'forum/posts/2026/08/image_compressed_XoR5e1S.webp','image_jpeg',0,'2026-08-26 09:42:09.845469',NULL),(37,'forum/posts/2026/08/image_compressed_XoR5e1S.webp','图片',0,'2026-08-26 09:44:02.987936',21);
/*!40000 ALTER TABLE `forum_post_image` ENABLE KEYS */;
UNLOCK TABLES;

--
-- Table structure for table `forum_post_like`
--

DROP TABLE IF EXISTS `forum_post_like`;
/*!40101 SET @saved_cs_client     = @@character_set_client */;
/*!50503 SET character_set_client = utf8mb4 */;
CREATE TABLE `forum_post_like` (
  `id` bigint NOT NULL AUTO_INCREMENT,
  `created_at` datetime(6) NOT NULL,
  `post_id` bigint NOT NULL,
  `user_id` bigint NOT NULL,
  PRIMARY KEY (`id`),
  UNIQUE KEY `forum_post_like_post_id_user_id_c7f796d2_uniq` (`post_id`,`user_id`),
  KEY `forum_post_like_user_id_8bb1cc47_fk_accounts_user_id` (`user_id`),
  CONSTRAINT `forum_post_like_post_id_d9d17230_fk_forum_post_id` FOREIGN KEY (`post_id`) REFERENCES `forum_post` (`id`),
  CONSTRAINT `forum_post_like_user_id_8bb1cc47_fk_accounts_user_id` FOREIGN KEY (`user_id`) REFERENCES `accounts_user` (`id`)
) ENGINE=InnoDB AUTO_INCREMENT=22 DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_0900_ai_ci;
/*!40101 SET character_set_client = @saved_cs_client */;

--
-- Dumping data for table `forum_post_like`
--

LOCK TABLES `forum_post_like` WRITE;
/*!40000 ALTER TABLE `forum_post_like` DISABLE KEYS */;
INSERT INTO `forum_post_like` VALUES (8,'2026-06-12 08:17:06.543084',2,10),(11,'2026-07-19 23:28:46.715352',2,1),(12,'2026-07-19 23:28:52.110702',5,1),(13,'2026-07-19 23:28:56.340475',4,1),(14,'2026-07-20 00:17:43.252321',1,1),(16,'2026-08-18 08:16:28.456612',4,10),(18,'2026-08-18 08:19:40.669577',3,10),(20,'2026-12-05 17:43:38.649100',21,10),(21,'2026-12-07 00:07:39.759759',20,10);
/*!40000 ALTER TABLE `forum_post_like` ENABLE KEYS */;
UNLOCK TABLES;

--
-- Table structure for table `forum_post_tags`
--

DROP TABLE IF EXISTS `forum_post_tags`;
/*!40101 SET @saved_cs_client     = @@character_set_client */;
/*!50503 SET character_set_client = utf8mb4 */;
CREATE TABLE `forum_post_tags` (
  `id` bigint NOT NULL AUTO_INCREMENT,
  `created_at` datetime(6) NOT NULL,
  `post_id` bigint NOT NULL,
  `tag_id` bigint NOT NULL,
  PRIMARY KEY (`id`),
  UNIQUE KEY `forum_post_tags_post_id_tag_id_507521d9_uniq` (`post_id`,`tag_id`),
  KEY `forum_post_tags_tag_id_c1772c43_fk_forum_tag_id` (`tag_id`),
  CONSTRAINT `forum_post_tags_post_id_e73359c8_fk_forum_post_id` FOREIGN KEY (`post_id`) REFERENCES `forum_post` (`id`),
  CONSTRAINT `forum_post_tags_tag_id_c1772c43_fk_forum_tag_id` FOREIGN KEY (`tag_id`) REFERENCES `forum_tag` (`id`)
) ENGINE=InnoDB AUTO_INCREMENT=49 DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_0900_ai_ci;
/*!40101 SET character_set_client = @saved_cs_client */;

--
-- Dumping data for table `forum_post_tags`
--

LOCK TABLES `forum_post_tags` WRITE;
/*!40000 ALTER TABLE `forum_post_tags` DISABLE KEYS */;
INSERT INTO `forum_post_tags` VALUES (1,'2026-06-05 09:55:10.815327',1,2),(2,'2026-06-05 09:55:10.815347',1,3),(3,'2026-06-05 09:55:10.833407',2,1),(4,'2026-06-05 09:55:10.833426',2,2),(5,'2026-06-05 09:55:10.849470',3,1),(6,'2026-06-05 09:56:27.085009',4,1),(7,'2026-06-05 09:56:27.085030',4,2),(8,'2026-06-05 09:56:27.085040',4,3),(9,'2026-06-12 10:08:08.870926',5,1),(10,'2026-06-12 10:08:08.870958',5,2),(11,'2026-06-12 10:25:11.489481',6,8),(12,'2026-06-12 10:25:11.489502',6,5),(13,'2026-06-12 10:28:11.728520',7,1),(14,'2026-06-12 10:28:11.728539',7,2),(15,'2026-06-12 10:28:11.728548',7,3),(16,'2026-06-12 10:33:13.497816',8,8),(17,'2026-06-12 10:33:13.497834',8,5),(18,'2026-06-12 10:38:10.303698',9,1),(19,'2026-06-12 10:38:10.303718',9,2),(20,'2026-06-12 10:38:10.303732',9,3),(21,'2026-07-25 10:01:52.595640',10,1),(22,'2026-07-25 10:01:52.595662',10,2),(23,'2026-07-25 10:53:46.468193',11,1),(24,'2026-07-25 10:53:46.468217',11,4),(25,'2026-07-25 11:00:14.691958',13,1),(26,'2026-08-18 09:52:53.534571',14,1),(27,'2026-08-18 09:52:53.534590',14,2),(37,'2026-08-23 18:04:10.575708',18,11),(38,'2026-08-23 18:04:10.580065',18,12),(39,'2026-08-23 18:04:10.583733',18,2),(40,'2026-08-23 18:04:10.777313',19,1),(41,'2026-08-23 18:04:10.784055',19,13),(42,'2026-08-23 18:04:10.788855',19,4),(43,'2026-08-23 18:04:10.804828',20,11),(44,'2026-08-23 18:04:10.808343',20,9),(45,'2026-08-23 18:04:10.813244',20,14),(46,'2026-08-26 09:44:02.980752',21,1),(47,'2026-08-26 09:44:02.980787',21,2),(48,'2026-08-26 09:44:02.980794',21,4);
/*!40000 ALTER TABLE `forum_post_tags` ENABLE KEYS */;
UNLOCK TABLES;

--
-- Table structure for table `forum_report`
--

DROP TABLE IF EXISTS `forum_report`;
/*!40101 SET @saved_cs_client     = @@character_set_client */;
/*!50503 SET character_set_client = utf8mb4 */;
CREATE TABLE `forum_report` (
  `id` bigint NOT NULL AUTO_INCREMENT,
  `content_type` varchar(20) NOT NULL,
  `object_id` int NOT NULL,
  `reason` varchar(20) NOT NULL,
  `description` longtext NOT NULL,
  `status` varchar(20) NOT NULL,
  `created_at` datetime(6) NOT NULL,
  `handled_at` datetime(6) DEFAULT NULL,
  `handler_id` bigint DEFAULT NULL,
  `reporter_id` bigint NOT NULL,
  PRIMARY KEY (`id`),
  UNIQUE KEY `forum_report_content_type_object_id_reporter_id_93eed8a9_uniq` (`content_type`,`object_id`,`reporter_id`),
  KEY `forum_report_handler_id_2f41d3fd_fk_accounts_user_id` (`handler_id`),
  KEY `forum_report_reporter_id_f7e3028b_fk_accounts_user_id` (`reporter_id`),
  CONSTRAINT `forum_report_handler_id_2f41d3fd_fk_accounts_user_id` FOREIGN KEY (`handler_id`) REFERENCES `accounts_user` (`id`),
  CONSTRAINT `forum_report_reporter_id_f7e3028b_fk_accounts_user_id` FOREIGN KEY (`reporter_id`) REFERENCES `accounts_user` (`id`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_0900_ai_ci;
/*!40101 SET character_set_client = @saved_cs_client */;

--
-- Dumping data for table `forum_report`
--

LOCK TABLES `forum_report` WRITE;
/*!40000 ALTER TABLE `forum_report` DISABLE KEYS */;
/*!40000 ALTER TABLE `forum_report` ENABLE KEYS */;
UNLOCK TABLES;

--
-- Table structure for table `forum_tag`
--

DROP TABLE IF EXISTS `forum_tag`;
/*!40101 SET @saved_cs_client     = @@character_set_client */;
/*!50503 SET character_set_client = utf8mb4 */;
CREATE TABLE `forum_tag` (
  `id` bigint NOT NULL AUTO_INCREMENT,
  `name` varchar(30) NOT NULL,
  `color` varchar(7) NOT NULL,
  `use_count` int NOT NULL,
  `created_at` datetime(6) NOT NULL,
  PRIMARY KEY (`id`),
  UNIQUE KEY `name` (`name`)
) ENGINE=InnoDB AUTO_INCREMENT=15 DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_0900_ai_ci;
/*!40101 SET character_set_client = @saved_cs_client */;

--
-- Dumping data for table `forum_tag`
--

LOCK TABLES `forum_tag` WRITE;
/*!40000 ALTER TABLE `forum_tag` DISABLE KEYS */;
INSERT INTO `forum_tag` VALUES (1,'CFOP','#409EFF',0,'2026-06-05 09:55:05.546802'),(2,'三阶','#67C23A',0,'2026-06-05 09:55:05.564346'),(3,'新手','#E6A23C',0,'2026-06-05 09:55:05.574724'),(4,'进阶','#F56C6C',0,'2026-06-05 09:55:05.583359'),(5,'四阶','#909399',0,'2026-06-05 09:55:05.592045'),(6,'高阶','#9C27B0',0,'2026-06-05 09:55:05.601194'),(7,'二阶','#FF9800',0,'2026-06-05 09:55:05.608486'),(8,'公式','#00BCD4',0,'2026-06-05 09:55:05.621140'),(9,'技巧','#795548',0,'2026-06-05 09:55:05.629283'),(10,'比赛','#FF5722',0,'2026-06-05 09:55:05.636622'),(11,'入门','#1890ff',0,'2026-08-23 17:50:51.076596'),(12,'教程','#1890ff',0,'2026-08-23 17:50:51.086351'),(13,'速拧','#1890ff',0,'2026-08-23 17:50:51.268108'),(14,'顶层','#1890ff',0,'2026-08-23 17:50:51.292886');
/*!40000 ALTER TABLE `forum_tag` ENABLE KEYS */;
UNLOCK TABLES;

--
-- Table structure for table `home_banner`
--

DROP TABLE IF EXISTS `home_banner`;
/*!40101 SET @saved_cs_client     = @@character_set_client */;
/*!50503 SET character_set_client = utf8mb4 */;
CREATE TABLE `home_banner` (
  `id` bigint NOT NULL AUTO_INCREMENT,
  `title` varchar(100) NOT NULL,
  `description` varchar(255) NOT NULL,
  `image` varchar(100) NOT NULL,
  `link` varchar(500) NOT NULL,
  `sort_order` int NOT NULL,
  `is_active` tinyint(1) NOT NULL,
  `created_at` datetime(6) NOT NULL,
  PRIMARY KEY (`id`)
) ENGINE=InnoDB AUTO_INCREMENT=5 DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_0900_ai_ci;
/*!40101 SET character_set_client = @saved_cs_client */;

--
-- Dumping data for table `home_banner`
--

LOCK TABLES `home_banner` WRITE;
/*!40000 ALTER TABLE `home_banner` DISABLE KEYS */;
INSERT INTO `home_banner` VALUES (1,'魔方入门教程','从零开始学习三阶魔方复原，掌握层先法，轻松入门','banners/banner1.png','/tutorial/beginner',1,1,'2026-07-24 14:14:47.232582'),(2,'CFOP速拧技巧','学习CFOP高级解法，提升复原速度至专业水平','banners/banner2.png','/tutorial/cfop',2,1,'2026-07-24 14:14:47.247469'),(3,'公式库大全','收录数千条魔方公式，支持搜索和收藏，助你突破瓶颈','banners/banner3.png','/formulas',3,1,'2026-07-24 14:14:47.254753');
/*!40000 ALTER TABLE `home_banner` ENABLE KEYS */;
UNLOCK TABLES;

--
-- Table structure for table `home_navigationmenu`
--

DROP TABLE IF EXISTS `home_navigationmenu`;
/*!40101 SET @saved_cs_client     = @@character_set_client */;
/*!50503 SET character_set_client = utf8mb4 */;
CREATE TABLE `home_navigationmenu` (
  `id` bigint NOT NULL AUTO_INCREMENT,
  `index` varchar(20) NOT NULL,
  `label` varchar(50) NOT NULL,
  `path` varchar(250) NOT NULL,
  `category` varchar(20) NOT NULL,
  `sort_order` int NOT NULL,
  `match_paths` json NOT NULL,
  PRIMARY KEY (`id`),
  UNIQUE KEY `index` (`index`)
) ENGINE=InnoDB AUTO_INCREMENT=24 DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_0900_ai_ci;
/*!40101 SET character_set_client = @saved_cs_client */;

--
-- Dumping data for table `home_navigationmenu`
--

LOCK TABLES `home_navigationmenu` WRITE;
/*!40000 ALTER TABLE `home_navigationmenu` DISABLE KEYS */;
INSERT INTO `home_navigationmenu` VALUES (12,'1','首页','/','main',10,'[\"/home\"]'),(13,'2','教程','/tutorials','main',20,'[\"/tutorials\"]'),(14,'3','公式库','/formulas','main',30,'[\"/formulas\"]'),(15,'4','计时器','/timer','main',40,'[\"/timer\"]'),(16,'5','交流论坛','/forum','main',50,'[\"/forum\"]'),(17,'6','魔方商店','/shop','main',60,'[\"/shop\"]'),(18,'p-1','返回首页','/','profile',10,'[]'),(19,'p-2','个人信息','/profiles/info','profile',20,'[\"/profiles/info\"]'),(20,'p-3','公式收藏','/profiles/collections','profile',30,'[\"/profiles/collections\"]'),(21,'p-4','我的数据','/profiles/data','profile',40,'[\"/profiles/data\"]'),(22,'p-5','我的帖子','/profiles/posts','profile',50,'[\"/profiles/posts\"]'),(23,'7','魔友','/users','main',55,'[\"/users\"]');
/*!40000 ALTER TABLE `home_navigationmenu` ENABLE KEYS */;
UNLOCK TABLES;

--
-- Table structure for table `notifications`
--

DROP TABLE IF EXISTS `notifications`;
/*!40101 SET @saved_cs_client     = @@character_set_client */;
/*!50503 SET character_set_client = utf8mb4 */;
CREATE TABLE `notifications` (
  `id` bigint NOT NULL AUTO_INCREMENT,
  `type` varchar(20) COLLATE utf8mb4_unicode_ci NOT NULL,
  `target_id` int DEFAULT NULL,
  `extra` json NOT NULL,
  `is_read` tinyint(1) NOT NULL,
  `created_at` datetime(6) NOT NULL,
  `actor_id` bigint DEFAULT NULL,
  `recipient_id` bigint NOT NULL,
  PRIMARY KEY (`id`),
  KEY `notifications_actor_id_f6ddf1d3_fk_accounts_user_id` (`actor_id`),
  KEY `notificatio_recipie_2d3764_idx` (`recipient_id`,`created_at` DESC),
  KEY `notificatio_recipie_583549_idx` (`recipient_id`,`is_read`),
  CONSTRAINT `notifications_actor_id_f6ddf1d3_fk_accounts_user_id` FOREIGN KEY (`actor_id`) REFERENCES `accounts_user` (`id`),
  CONSTRAINT `notifications_recipient_id_e1133bac_fk_accounts_user_id` FOREIGN KEY (`recipient_id`) REFERENCES `accounts_user` (`id`)
) ENGINE=InnoDB AUTO_INCREMENT=10 DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;
/*!40101 SET character_set_client = @saved_cs_client */;

--
-- Dumping data for table `notifications`
--

LOCK TABLES `notifications` WRITE;
/*!40000 ALTER TABLE `notifications` DISABLE KEYS */;
INSERT INTO `notifications` VALUES (1,'like_post',21,'{\"post_title\": \"四向F2L右后入槽（1）\"}',1,'2026-12-05 17:43:40.076315',10,6),(2,'comment_post',21,'{\"post_title\": \"四向F2L右后入槽（1）\", \"comment_preview\": \"这是什么公式\"}',1,'2026-12-05 17:44:07.578762',10,6),(3,'like_post',20,'{\"post_title\": \"魔方顶层还原技巧：十字与角块详解\"}',1,'2026-12-07 00:07:41.265186',10,6),(4,'order_shipped',7,'{\"order_no\": \"ORD20261210160023EDDFD33E\", \"tracking_no\": \"SF202612171132562BD1F1\"}',1,'2026-12-17 11:32:56.320082',NULL,6),(5,'order_shipped',3,'{\"order_no\": \"ORD2026092018392873972FD4\", \"tracking_no\": \"SF20261217113256FB6F66\"}',1,'2026-12-17 11:32:56.355806',NULL,6),(6,'order_shipped',2,'{\"order_no\": \"ORD20260914194201FB9164A6\", \"tracking_no\": \"SF20261217113256B72E3C\"}',1,'2026-12-17 11:32:56.369450',NULL,6),(7,'order_completed',7,'{\"order_no\": \"ORD20261210160023EDDFD33E\"}',1,'2026-12-23 17:53:26.330358',NULL,6),(8,'order_completed',3,'{\"order_no\": \"ORD2026092018392873972FD4\"}',1,'2026-12-23 17:53:26.433616',NULL,6),(9,'order_completed',2,'{\"order_no\": \"ORD20260914194201FB9164A6\"}',1,'2026-12-23 17:53:26.449327',NULL,6);
/*!40000 ALTER TABLE `notifications` ENABLE KEYS */;
UNLOCK TABLES;

--
-- Table structure for table `shop_address`
--

DROP TABLE IF EXISTS `shop_address`;
/*!40101 SET @saved_cs_client     = @@character_set_client */;
/*!50503 SET character_set_client = utf8mb4 */;
CREATE TABLE `shop_address` (
  `id` bigint NOT NULL AUTO_INCREMENT,
  `name` varchar(50) NOT NULL,
  `phone` varchar(20) NOT NULL,
  `province` varchar(50) NOT NULL,
  `city` varchar(50) NOT NULL,
  `district` varchar(50) NOT NULL,
  `detail` varchar(500) NOT NULL,
  `is_default` tinyint(1) NOT NULL,
  `sort_order` int NOT NULL,
  `created_at` datetime(6) NOT NULL,
  `updated_at` datetime(6) NOT NULL,
  `user_id` bigint NOT NULL,
  PRIMARY KEY (`id`),
  KEY `shop_address_user_id_3edd3b17_fk_accounts_user_id` (`user_id`),
  CONSTRAINT `shop_address_user_id_3edd3b17_fk_accounts_user_id` FOREIGN KEY (`user_id`) REFERENCES `accounts_user` (`id`)
) ENGINE=InnoDB AUTO_INCREMENT=3 DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_0900_ai_ci;
/*!40101 SET character_set_client = @saved_cs_client */;

--
-- Dumping data for table `shop_address`
--

LOCK TABLES `shop_address` WRITE;
/*!40000 ALTER TABLE `shop_address` DISABLE KEYS */;
INSERT INTO `shop_address` VALUES (1,'01','13900001111','四川省','成都','郫都区','四川 成都 四川省成都市郫都犀安路999号',1,0,'2026-07-24 16:49:16.534284','2026-07-24 16:49:16.536256',1),(2,'bh','15983684717','四川省','成都','郫都区','四川 成都 四川省成都市郫都犀安路999号',1,0,'2026-09-14 19:41:47.783100','2026-09-14 19:41:47.783126',6);
/*!40000 ALTER TABLE `shop_address` ENABLE KEYS */;
UNLOCK TABLES;

--
-- Table structure for table `shop_after_sale`
--

DROP TABLE IF EXISTS `shop_after_sale`;
/*!40101 SET @saved_cs_client     = @@character_set_client */;
/*!50503 SET character_set_client = utf8mb4 */;
CREATE TABLE `shop_after_sale` (
  `id` bigint NOT NULL AUTO_INCREMENT,
  `after_sale_no` varchar(32) COLLATE utf8mb4_unicode_ci NOT NULL,
  `type` varchar(20) COLLATE utf8mb4_unicode_ci NOT NULL,
  `reason` varchar(100) COLLATE utf8mb4_unicode_ci NOT NULL,
  `description` longtext COLLATE utf8mb4_unicode_ci NOT NULL,
  `images` json NOT NULL,
  `refund_amount` decimal(10,2) DEFAULT NULL,
  `status` varchar(20) COLLATE utf8mb4_unicode_ci NOT NULL,
  `return_company` varchar(50) COLLATE utf8mb4_unicode_ci NOT NULL,
  `return_tracking_no` varchar(40) COLLATE utf8mb4_unicode_ci NOT NULL,
  `admin_remark` varchar(200) COLLATE utf8mb4_unicode_ci NOT NULL,
  `alipay_refund_no` varchar(64) COLLATE utf8mb4_unicode_ci NOT NULL,
  `created_at` datetime(6) NOT NULL,
  `updated_at` datetime(6) NOT NULL,
  `closed_at` datetime(6) DEFAULT NULL,
  `order_id` bigint NOT NULL,
  `order_item_id` bigint NOT NULL,
  `user_id` bigint NOT NULL,
  PRIMARY KEY (`id`),
  UNIQUE KEY `after_sale_no` (`after_sale_no`),
  KEY `shop_after_sale_order_item_id_c1e93bdb_fk_shop_order_item_id` (`order_item_id`),
  KEY `shop_after__user_id_73f96a_idx` (`user_id`,`status`,`created_at` DESC),
  KEY `shop_after__order_i_fa82e6_idx` (`order_id`),
  CONSTRAINT `shop_after_sale_order_id_07ad92be_fk_shop_order_id` FOREIGN KEY (`order_id`) REFERENCES `shop_order` (`id`),
  CONSTRAINT `shop_after_sale_order_item_id_c1e93bdb_fk_shop_order_item_id` FOREIGN KEY (`order_item_id`) REFERENCES `shop_order_item` (`id`),
  CONSTRAINT `shop_after_sale_user_id_0b09c2b2_fk_accounts_user_id` FOREIGN KEY (`user_id`) REFERENCES `accounts_user` (`id`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;
/*!40101 SET character_set_client = @saved_cs_client */;

--
-- Dumping data for table `shop_after_sale`
--

LOCK TABLES `shop_after_sale` WRITE;
/*!40000 ALTER TABLE `shop_after_sale` DISABLE KEYS */;
/*!40000 ALTER TABLE `shop_after_sale` ENABLE KEYS */;
UNLOCK TABLES;

--
-- Table structure for table `shop_cart`
--

DROP TABLE IF EXISTS `shop_cart`;
/*!40101 SET @saved_cs_client     = @@character_set_client */;
/*!50503 SET character_set_client = utf8mb4 */;
CREATE TABLE `shop_cart` (
  `id` bigint NOT NULL AUTO_INCREMENT,
  `quantity` int NOT NULL,
  `selected_spec` json NOT NULL,
  `created_at` datetime(6) NOT NULL,
  `updated_at` datetime(6) NOT NULL,
  `user_id` bigint NOT NULL,
  `product_id` bigint NOT NULL,
  PRIMARY KEY (`id`),
  KEY `shop_cart_user_id_27925ac6_fk_accounts_user_id` (`user_id`),
  KEY `shop_cart_product_id_48b482ee_fk_shop_product_id` (`product_id`),
  CONSTRAINT `shop_cart_product_id_48b482ee_fk_shop_product_id` FOREIGN KEY (`product_id`) REFERENCES `shop_product` (`id`),
  CONSTRAINT `shop_cart_user_id_27925ac6_fk_accounts_user_id` FOREIGN KEY (`user_id`) REFERENCES `accounts_user` (`id`)
) ENGINE=InnoDB AUTO_INCREMENT=11 DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_0900_ai_ci;
/*!40101 SET character_set_client = @saved_cs_client */;

--
-- Dumping data for table `shop_cart`
--

LOCK TABLES `shop_cart` WRITE;
/*!40000 ALTER TABLE `shop_cart` DISABLE KEYS */;
/*!40000 ALTER TABLE `shop_cart` ENABLE KEYS */;
UNLOCK TABLES;

--
-- Table structure for table `shop_order`
--

DROP TABLE IF EXISTS `shop_order`;
/*!40101 SET @saved_cs_client     = @@character_set_client */;
/*!50503 SET character_set_client = utf8mb4 */;
CREATE TABLE `shop_order` (
  `id` bigint NOT NULL AUTO_INCREMENT,
  `order_no` varchar(32) NOT NULL,
  `total_amount` decimal(12,2) NOT NULL,
  `status` varchar(20) NOT NULL,
  `address` json NOT NULL,
  `created_at` datetime(6) NOT NULL,
  `paid_at` datetime(6) DEFAULT NULL,
  `shipped_at` datetime(6) DEFAULT NULL,
  `completed_at` datetime(6) DEFAULT NULL,
  `user_id` bigint NOT NULL,
  `after_sale_status` varchar(20) NOT NULL,
  `auto_confirm_at` datetime(6) DEFAULT NULL,
  PRIMARY KEY (`id`),
  UNIQUE KEY `order_no` (`order_no`),
  KEY `shop_order_user_id_00aba627_fk_accounts_user_id` (`user_id`),
  KEY `shop_order_user_id_2d0a8d_idx` (`user_id`,`status`,`created_at` DESC),
  KEY `shop_order_status_6021d0_idx` (`status`,`auto_confirm_at`),
  CONSTRAINT `shop_order_user_id_00aba627_fk_accounts_user_id` FOREIGN KEY (`user_id`) REFERENCES `accounts_user` (`id`)
) ENGINE=InnoDB AUTO_INCREMENT=10 DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_0900_ai_ci;
/*!40101 SET character_set_client = @saved_cs_client */;

--
-- Dumping data for table `shop_order`
--

LOCK TABLES `shop_order` WRITE;
/*!40000 ALTER TABLE `shop_order` DISABLE KEYS */;
INSERT INTO `shop_order` VALUES (1,'ORD202607081622245B62EBFB',204.80,'pending','{\"name\": \"11\", \"phone\": \"11\", \"detail\": \"11111\"}','2026-07-08 16:22:24.160142',NULL,NULL,NULL,1,'',NULL),(2,'ORD20260914194201FB9164A6',159.90,'completed','{\"city\": \"成都\", \"name\": \"bh\", \"phone\": \"15983684717\", \"detail\": \"四川 成都 四川省成都市郫都犀安路999号\", \"district\": \"郫都区\", \"province\": \"四川省\"}','2026-09-14 19:42:01.362026','2026-09-14 19:43:06.507386','2026-12-17 11:32:56.367550','2026-12-23 17:53:26.446353',6,'','2026-12-18 11:32:56.367550'),(3,'ORD2026092018392873972FD4',9.90,'completed','{\"city\": \"成都\", \"name\": \"bh\", \"phone\": \"15983684717\", \"detail\": \"四川 成都 四川省成都市郫都犀安路999号\", \"district\": \"郫都区\", \"province\": \"四川省\"}','2026-09-20 18:39:28.213954','2026-09-20 18:39:46.286666','2026-12-17 11:32:56.353763','2026-12-23 17:53:26.430918',6,'','2026-12-18 11:32:56.353763'),(7,'ORD20261210160023EDDFD33E',159.90,'completed','{\"city\": \"成都\", \"name\": \"bh\", \"phone\": \"15983684717\", \"detail\": \"四川 成都 四川省成都市郫都犀安路999号\", \"district\": \"郫都区\", \"province\": \"四川省\"}','2026-12-10 16:00:23.235328','2026-12-10 16:01:49.011652','2026-12-17 11:32:56.279915','2026-12-23 17:53:26.311792',6,'','2026-12-18 11:32:56.279915');
/*!40000 ALTER TABLE `shop_order` ENABLE KEYS */;
UNLOCK TABLES;

--
-- Table structure for table `shop_order_item`
--

DROP TABLE IF EXISTS `shop_order_item`;
/*!40101 SET @saved_cs_client     = @@character_set_client */;
/*!50503 SET character_set_client = utf8mb4 */;
CREATE TABLE `shop_order_item` (
  `id` bigint NOT NULL AUTO_INCREMENT,
  `price` decimal(10,2) NOT NULL,
  `quantity` int NOT NULL,
  `selected_spec` json NOT NULL,
  `order_id` bigint NOT NULL,
  `product_id` bigint NOT NULL,
  PRIMARY KEY (`id`),
  KEY `shop_order_item_order_id_fb1c4e35_fk_shop_order_id` (`order_id`),
  KEY `shop_order_item_product_id_270f6177_fk_shop_product_id` (`product_id`),
  CONSTRAINT `shop_order_item_order_id_fb1c4e35_fk_shop_order_id` FOREIGN KEY (`order_id`) REFERENCES `shop_order` (`id`),
  CONSTRAINT `shop_order_item_product_id_270f6177_fk_shop_product_id` FOREIGN KEY (`product_id`) REFERENCES `shop_product` (`id`)
) ENGINE=InnoDB AUTO_INCREMENT=11 DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_0900_ai_ci;
/*!40101 SET character_set_client = @saved_cs_client */;

--
-- Dumping data for table `shop_order_item`
--

LOCK TABLES `shop_order_item` WRITE;
/*!40000 ALTER TABLE `shop_order_item` DISABLE KEYS */;
INSERT INTO `shop_order_item` VALUES (1,159.90,1,'{\"颜色\": \"黑色\"}',1,12),(2,44.90,1,'{}',1,8),(3,159.90,1,'{}',2,12),(4,9.90,1,'{}',3,11),(8,159.90,1,'{}',7,12);
/*!40000 ALTER TABLE `shop_order_item` ENABLE KEYS */;
UNLOCK TABLES;

--
-- Table structure for table `shop_order_status_log`
--

DROP TABLE IF EXISTS `shop_order_status_log`;
/*!40101 SET @saved_cs_client     = @@character_set_client */;
/*!50503 SET character_set_client = utf8mb4 */;
CREATE TABLE `shop_order_status_log` (
  `id` bigint NOT NULL AUTO_INCREMENT,
  `from_status` varchar(20) COLLATE utf8mb4_unicode_ci NOT NULL,
  `to_status` varchar(20) COLLATE utf8mb4_unicode_ci NOT NULL,
  `operator` varchar(50) COLLATE utf8mb4_unicode_ci NOT NULL,
  `remark` varchar(200) COLLATE utf8mb4_unicode_ci NOT NULL,
  `created_at` datetime(6) NOT NULL,
  `order_id` bigint NOT NULL,
  PRIMARY KEY (`id`),
  KEY `shop_order__order_i_66c56f_idx` (`order_id`,`created_at` DESC),
  CONSTRAINT `shop_order_status_log_order_id_56ef8b17_fk_shop_order_id` FOREIGN KEY (`order_id`) REFERENCES `shop_order` (`id`)
) ENGINE=InnoDB AUTO_INCREMENT=7 DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;
/*!40101 SET character_set_client = @saved_cs_client */;

--
-- Dumping data for table `shop_order_status_log`
--

LOCK TABLES `shop_order_status_log` WRITE;
/*!40000 ALTER TABLE `shop_order_status_log` DISABLE KEYS */;
INSERT INTO `shop_order_status_log` VALUES (1,'paid','shipped','system','运单号 SF202612171132562BD1F1','2026-12-17 11:32:56.295731',7),(2,'paid','shipped','system','运单号 SF20261217113256FB6F66','2026-12-17 11:32:56.355258',3),(3,'paid','shipped','system','运单号 SF20261217113256B72E3C','2026-12-17 11:32:56.369002',2),(4,'shipped','completed','system','确认收货','2026-12-23 17:53:26.324808',7),(5,'shipped','completed','system','确认收货','2026-12-23 17:53:26.432530',3),(6,'shipped','completed','system','确认收货','2026-12-23 17:53:26.448337',2);
/*!40000 ALTER TABLE `shop_order_status_log` ENABLE KEYS */;
UNLOCK TABLES;

--
-- Table structure for table `shop_payment_record`
--

DROP TABLE IF EXISTS `shop_payment_record`;
/*!40101 SET @saved_cs_client     = @@character_set_client */;
/*!50503 SET character_set_client = utf8mb4 */;
CREATE TABLE `shop_payment_record` (
  `id` bigint NOT NULL AUTO_INCREMENT,
  `trade_no` varchar(64) COLLATE utf8mb4_unicode_ci NOT NULL,
  `amount` decimal(12,2) NOT NULL,
  `status` varchar(20) COLLATE utf8mb4_unicode_ci NOT NULL,
  `source` varchar(20) COLLATE utf8mb4_unicode_ci NOT NULL,
  `raw_data` json NOT NULL,
  `created_at` datetime(6) NOT NULL,
  `order_id` bigint NOT NULL,
  PRIMARY KEY (`id`),
  KEY `shop_paymen_order_i_8e6161_idx` (`order_id`),
  KEY `shop_paymen_trade_n_bda1a6_idx` (`trade_no`),
  CONSTRAINT `shop_payment_record_order_id_a9e7995d_fk_shop_order_id` FOREIGN KEY (`order_id`) REFERENCES `shop_order` (`id`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;
/*!40101 SET character_set_client = @saved_cs_client */;

--
-- Dumping data for table `shop_payment_record`
--

LOCK TABLES `shop_payment_record` WRITE;
/*!40000 ALTER TABLE `shop_payment_record` DISABLE KEYS */;
/*!40000 ALTER TABLE `shop_payment_record` ENABLE KEYS */;
UNLOCK TABLES;

--
-- Table structure for table `shop_product`
--

DROP TABLE IF EXISTS `shop_product`;
/*!40101 SET @saved_cs_client     = @@character_set_client */;
/*!50503 SET character_set_client = utf8mb4 */;
CREATE TABLE `shop_product` (
  `id` bigint NOT NULL AUTO_INCREMENT,
  `name` varchar(200) NOT NULL,
  `description` longtext NOT NULL,
  `price` decimal(10,2) NOT NULL,
  `original_price` decimal(10,2) DEFAULT NULL,
  `stock` int NOT NULL,
  `images` json NOT NULL,
  `thumbnail` varchar(100) DEFAULT NULL,
  `is_on_sale` tinyint(1) NOT NULL,
  `sales_count` int NOT NULL,
  `specs` json NOT NULL,
  `created_at` datetime(6) NOT NULL,
  `updated_at` datetime(6) NOT NULL,
  `category_id` bigint DEFAULT NULL,
  `rating_count` int unsigned NOT NULL,
  `rating_sum` int unsigned NOT NULL,
  `review_count` int unsigned NOT NULL,
  PRIMARY KEY (`id`),
  KEY `shop_product_category_id_14d7eea8_fk_shop_product_category_id` (`category_id`),
  CONSTRAINT `shop_product_category_id_14d7eea8_fk_shop_product_category_id` FOREIGN KEY (`category_id`) REFERENCES `shop_product_category` (`id`),
  CONSTRAINT `shop_product_chk_1` CHECK ((`rating_count` >= 0)),
  CONSTRAINT `shop_product_chk_2` CHECK ((`rating_sum` >= 0)),
  CONSTRAINT `shop_product_chk_3` CHECK ((`review_count` >= 0))
) ENGINE=InnoDB AUTO_INCREMENT=13 DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_0900_ai_ci;
/*!40101 SET character_set_client = @saved_cs_client */;

--
-- Dumping data for table `shop_product`
--

LOCK TABLES `shop_product` WRITE;
/*!40000 ALTER TABLE `shop_product` DISABLE KEYS */;
INSERT INTO `shop_product` VALUES (1,'三阶速拧魔方','专业级三阶魔方，顺滑手感，适合速拧练习和比赛',49.90,69.90,100,'[]','products/product_1_6a905cb0_85tRejH.png',1,256,'{\"版本\": [\"标准版\", \"升级版\"], \"颜色\": [\"白色\", \"黑色\"]}','2026-07-08 15:23:43.549763','2026-07-24 12:36:10.974550',1,0,0,0),(2,'三阶磁力魔方','内置磁力定位系统，转体定位精准，提升还原速度',89.90,119.90,80,'[]','products/product_2_846bf74f_JRNoo8V.png',1,134,'{\"颜色\": [\"白色\", \"黑色\"]}','2026-07-08 15:23:43.559222','2026-07-24 12:36:13.703024',1,0,0,0),(3,'三阶初学者套装','适合新手入门的三阶魔方套装，包含教程和配件',29.90,39.90,150,'[]','products/product_3_9e79361c_tBy2pvd.png',1,567,'{\"颜色\": [\"白色\"]}','2026-07-08 15:23:43.568172','2026-07-24 12:36:17.004180',1,0,0,0),(4,'四阶魔方','经典四阶魔方，结构稳定，适合进阶玩家',79.90,99.90,60,'[]','products/product_4_0d3de778_dFZnKAk.png',1,89,'{\"颜色\": [\"白色\", \"黑色\"]}','2026-07-08 15:23:43.575344','2026-07-24 12:36:21.095764',2,0,0,0),(5,'四阶磁力魔方','四阶磁力版本，手感顺滑，定位精准',129.90,159.90,40,'[]','products/product_5_2007a332_NcOYjYD.png',1,56,'{\"颜色\": [\"黑色\"]}','2026-07-08 15:23:43.583150','2026-07-24 12:36:25.256343',2,0,0,0),(6,'五阶魔方','五阶高阶魔方，挑战你的极限',109.90,139.90,50,'[]','products/product_6_d1976c7c_wmXKpYt.png',1,45,'{\"颜色\": [\"白色\", \"黑色\"]}','2026-07-08 15:23:43.590697','2026-07-24 12:36:27.203926',3,0,0,0),(7,'金字塔魔方','经典异形魔方，四面体结构，锻炼空间思维',39.90,49.90,70,'[]','products/product_7_0dc034d4_2Da42c3.png',1,123,'{\"颜色\": [\"白色\", \"黑色\"]}','2026-07-08 15:23:43.598135','2026-07-24 12:36:30.958319',4,0,0,0),(8,'斜转魔方','斜转异形魔方，独特的转动方式，趣味性强',44.90,59.90,64,'[]','products/product_8_de39b2c0_j5Ncxy5.png',1,79,'{\"颜色\": [\"白色\"]}','2026-07-08 15:23:43.605257','2026-07-24 12:36:33.217125',4,0,0,0),(9,'魔方底座','亚克力材质，透明美观，展示你的魔方收藏',15.90,19.90,200,'[]','products/product_9_e1586723_PL7ybRT.png',1,345,'{\"颜色\": [\"透明\", \"黑色\"]}','2026-07-08 15:23:43.613682','2026-12-07 00:36:17.329297',5,0,0,0),(10,'魔方润滑油','专业魔方硅油，提升顺滑度，延长魔方寿命',12.90,16.90,180,'[]','products/product_10_93196cdd_i2JHjdE.png',1,289,'{\"规格\": [\"10ml\", \"30ml\"]}','2026-07-08 15:23:43.622100','2026-12-07 00:36:27.947939',5,0,0,0),(11,'魔方贴纸套装','高品质PVC贴纸，多种配色可选，更换方便',9.90,12.90,119,'[]','products/product_11_37982974_z2RPaLL.png',1,179,'{\"类型\": [\"三阶\", \"四阶\", \"五阶\"]}','2026-07-08 15:23:43.629648','2026-12-17 18:27:27.180498',5,0,0,0),(12,'比赛专用魔方','WCA认证比赛用魔方，极致性能，专为竞技设计',159.90,199.90,27,'[]','products/product_12_17af95aa_rJLqvJR.png',1,26,'{\"颜色\": [\"黑色\"]}','2026-07-08 15:23:43.637838','2026-12-17 12:09:09.775617',6,1,5,1);
/*!40000 ALTER TABLE `shop_product` ENABLE KEYS */;
UNLOCK TABLES;

--
-- Table structure for table `shop_product_category`
--

DROP TABLE IF EXISTS `shop_product_category`;
/*!40101 SET @saved_cs_client     = @@character_set_client */;
/*!50503 SET character_set_client = utf8mb4 */;
CREATE TABLE `shop_product_category` (
  `id` bigint NOT NULL AUTO_INCREMENT,
  `name` varchar(100) NOT NULL,
  `icon` varchar(100) NOT NULL,
  `sort_order` int NOT NULL,
  `description` longtext NOT NULL,
  `created_at` datetime(6) NOT NULL,
  `parent_id` bigint DEFAULT NULL,
  PRIMARY KEY (`id`),
  KEY `shop_product_categor_parent_id_545fc4e9_fk_shop_prod` (`parent_id`),
  CONSTRAINT `shop_product_categor_parent_id_545fc4e9_fk_shop_prod` FOREIGN KEY (`parent_id`) REFERENCES `shop_product_category` (`id`)
) ENGINE=InnoDB AUTO_INCREMENT=7 DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_0900_ai_ci;
/*!40101 SET character_set_client = @saved_cs_client */;

--
-- Dumping data for table `shop_product_category`
--

LOCK TABLES `shop_product_category` WRITE;
/*!40000 ALTER TABLE `shop_product_category` DISABLE KEYS */;
INSERT INTO `shop_product_category` VALUES (1,'三阶魔方','',1,'','2026-07-08 15:23:43.455558',NULL),(2,'四阶魔方','',2,'','2026-07-08 15:23:43.470730',NULL),(3,'五阶及以上','',3,'','2026-07-08 15:23:43.478856',NULL),(4,'异形魔方','',4,'','2026-07-08 15:23:43.486117',NULL),(5,'魔方配件','',5,'','2026-07-08 15:23:43.493028',NULL),(6,'比赛专用','',6,'','2026-07-08 15:23:43.500671',NULL);
/*!40000 ALTER TABLE `shop_product_category` ENABLE KEYS */;
UNLOCK TABLES;

--
-- Table structure for table `shop_review`
--

DROP TABLE IF EXISTS `shop_review`;
/*!40101 SET @saved_cs_client     = @@character_set_client */;
/*!50503 SET character_set_client = utf8mb4 */;
CREATE TABLE `shop_review` (
  `id` bigint NOT NULL AUTO_INCREMENT,
  `rating` smallint unsigned NOT NULL,
  `content` longtext COLLATE utf8mb4_unicode_ci NOT NULL,
  `images` json NOT NULL,
  `is_anonymous` tinyint(1) NOT NULL,
  `reply` longtext COLLATE utf8mb4_unicode_ci NOT NULL,
  `created_at` datetime(6) NOT NULL,
  `order_item_id` bigint NOT NULL,
  `product_id` bigint NOT NULL,
  `user_id` bigint NOT NULL,
  PRIMARY KEY (`id`),
  UNIQUE KEY `order_item_id` (`order_item_id`),
  KEY `shop_review_user_id_02dce754_fk_accounts_user_id` (`user_id`),
  KEY `shop_review_product_93f2a4_idx` (`product_id`,`created_at` DESC),
  CONSTRAINT `shop_review_order_item_id_ea9c0e4d_fk_shop_order_item_id` FOREIGN KEY (`order_item_id`) REFERENCES `shop_order_item` (`id`),
  CONSTRAINT `shop_review_product_id_f74dddfd_fk_shop_product_id` FOREIGN KEY (`product_id`) REFERENCES `shop_product` (`id`),
  CONSTRAINT `shop_review_user_id_02dce754_fk_accounts_user_id` FOREIGN KEY (`user_id`) REFERENCES `accounts_user` (`id`),
  CONSTRAINT `shop_review_chk_1` CHECK ((`rating` >= 0))
) ENGINE=InnoDB AUTO_INCREMENT=2 DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;
/*!40101 SET character_set_client = @saved_cs_client */;

--
-- Dumping data for table `shop_review`
--

LOCK TABLES `shop_review` WRITE;
/*!40000 ALTER TABLE `shop_review` DISABLE KEYS */;
INSERT INTO `shop_review` VALUES (1,5,'good','[]',1,'','2026-12-23 18:17:49.052890',8,12,6);
/*!40000 ALTER TABLE `shop_review` ENABLE KEYS */;
UNLOCK TABLES;

--
-- Table structure for table `shop_shipment`
--

DROP TABLE IF EXISTS `shop_shipment`;
/*!40101 SET @saved_cs_client     = @@character_set_client */;
/*!50503 SET character_set_client = utf8mb4 */;
CREATE TABLE `shop_shipment` (
  `id` bigint NOT NULL AUTO_INCREMENT,
  `shipment_type` varchar(20) COLLATE utf8mb4_unicode_ci NOT NULL,
  `company` varchar(50) COLLATE utf8mb4_unicode_ci NOT NULL,
  `tracking_no` varchar(40) COLLATE utf8mb4_unicode_ci NOT NULL,
  `shipped_at` datetime(6) NOT NULL,
  `status` varchar(20) COLLATE utf8mb4_unicode_ci NOT NULL,
  `created_at` datetime(6) NOT NULL,
  `order_id` bigint NOT NULL,
  PRIMARY KEY (`id`),
  UNIQUE KEY `tracking_no` (`tracking_no`),
  KEY `shop_shipme_order_i_79892a_idx` (`order_id`),
  CONSTRAINT `shop_shipment_order_id_21305c8c_fk_shop_order_id` FOREIGN KEY (`order_id`) REFERENCES `shop_order` (`id`)
) ENGINE=InnoDB AUTO_INCREMENT=4 DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;
/*!40101 SET character_set_client = @saved_cs_client */;

--
-- Dumping data for table `shop_shipment`
--

LOCK TABLES `shop_shipment` WRITE;
/*!40000 ALTER TABLE `shop_shipment` DISABLE KEYS */;
INSERT INTO `shop_shipment` VALUES (1,'original','顺丰速运','SF202612171132562BD1F1','2026-12-17 11:32:56.279915','delivered','2026-12-17 11:32:56.280968',7),(2,'original','顺丰速运','SF20261217113256FB6F66','2026-12-17 11:32:56.353763','delivered','2026-12-17 11:32:56.354654',3),(3,'original','顺丰速运','SF20261217113256B72E3C','2026-12-17 11:32:56.367550','delivered','2026-12-17 11:32:56.368529',2);
/*!40000 ALTER TABLE `shop_shipment` ENABLE KEYS */;
UNLOCK TABLES;

--
-- Table structure for table `smart_cube_device`
--

DROP TABLE IF EXISTS `smart_cube_device`;
/*!40101 SET @saved_cs_client     = @@character_set_client */;
/*!50503 SET character_set_client = utf8mb4 */;
CREATE TABLE `smart_cube_device` (
  `id` bigint NOT NULL AUTO_INCREMENT,
  `mac_address` varchar(20) CHARACTER SET utf8mb4 COLLATE utf8mb4_unicode_ci NOT NULL,
  `name` varchar(50) CHARACTER SET utf8mb4 COLLATE utf8mb4_unicode_ci NOT NULL,
  `last_connected_at` datetime(6) DEFAULT NULL,
  `is_active` tinyint(1) NOT NULL,
  `created_at` datetime(6) NOT NULL,
  `user_id` bigint NOT NULL,
  PRIMARY KEY (`id`),
  UNIQUE KEY `unique_user_mac` (`user_id`,`mac_address`),
  CONSTRAINT `smart_cube_device_user_id_1b5ada42_fk_accounts_user_id` FOREIGN KEY (`user_id`) REFERENCES `accounts_user` (`id`)
) ENGINE=InnoDB AUTO_INCREMENT=2 DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;
/*!40101 SET character_set_client = @saved_cs_client */;

--
-- Dumping data for table `smart_cube_device`
--

LOCK TABLES `smart_cube_device` WRITE;
/*!40000 ALTER TABLE `smart_cube_device` DISABLE KEYS */;
INSERT INTO `smart_cube_device` VALUES (1,'0C:3D:5E:39:F2:9C','GANi4_F29C','2026-12-30 19:54:55.934656',1,'2026-09-11 13:34:21.935530',6);
/*!40000 ALTER TABLE `smart_cube_device` ENABLE KEYS */;
UNLOCK TABLES;

--
-- Table structure for table `timer_record`
--

DROP TABLE IF EXISTS `timer_record`;
/*!40101 SET @saved_cs_client     = @@character_set_client */;
/*!50503 SET character_set_client = utf8mb4 */;
CREATE TABLE `timer_record` (
  `id` bigint NOT NULL AUTO_INCREMENT,
  `cube_type` varchar(10) NOT NULL,
  `method` varchar(20) NOT NULL,
  `time_ms` int NOT NULL,
  `scramble` longtext NOT NULL,
  `created_at` datetime(6) NOT NULL,
  `user_id` bigint NOT NULL,
  `is_dnf` tinyint(1) NOT NULL,
  `move_count` int DEFAULT NULL,
  `observation_time_ms` int DEFAULT NULL,
  `solve_sequence` longtext,
  `timing_mode` varchar(10) NOT NULL,
  `device_id` bigint DEFAULT NULL,
  PRIMARY KEY (`id`),
  KEY `timer_record_user_id_eedfa320_fk_accounts_user_id` (`user_id`),
  KEY `timer_record_device_id_6707305f_fk_smart_cube_device_id` (`device_id`),
  CONSTRAINT `timer_record_device_id_6707305f_fk_smart_cube_device_id` FOREIGN KEY (`device_id`) REFERENCES `smart_cube_device` (`id`),
  CONSTRAINT `timer_record_user_id_eedfa320_fk_accounts_user_id` FOREIGN KEY (`user_id`) REFERENCES `accounts_user` (`id`)
) ENGINE=InnoDB AUTO_INCREMENT=257 DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_0900_ai_ci;
/*!40101 SET character_set_client = @saved_cs_client */;

--
-- Dumping data for table `timer_record`
--

LOCK TABLES `timer_record` WRITE;
/*!40000 ALTER TABLE `timer_record` DISABLE KEYS */;
INSERT INTO `timer_record` VALUES (3,'3x3','cfop',19541,'U\' F2 L2 D B\' U\' B R\' B D\' L D2 L\' B2 L\' U\' F\' R\' F\' D2 R\'','2026-07-19 20:04:39.390944',1,0,NULL,NULL,NULL,'manual',NULL),(6,'3x3','cfop',931,'B U2 B U D B L F U2 L\' B R\' U D\' B R\' B2 D\' L\' B\' D\'','2026-08-17 11:15:03.411426',17,0,NULL,NULL,NULL,'manual',NULL),(7,'3x3','cfop',1819,'F L\' D\' U2 L U\' B2 F\' R2 D2 R F L\' R\' U L2 B2 U B L2 U\'','2026-08-17 11:15:08.862753',17,0,NULL,NULL,NULL,'manual',NULL),(8,'3x3','cfop',3553,'D2 R L R\' B2 R2 U\' B\' D2 U\' B\' F B R\' B\' D F2 B D2 U B','2026-08-17 12:03:42.388427',17,0,NULL,NULL,NULL,'manual',NULL),(17,'3x3','cfop',21527,'U\' D\' L\' F2 D\' L D R D\' R U\' R2 B\' D F\' B\' F R\' D2 B U2','2026-08-18 07:27:09.026084',10,0,NULL,NULL,NULL,'manual',NULL),(18,'3x3','cfop',29056,'L\' U\' R\' U\' B2 U\' L U\' B\' D2 F2 B\' D\' B2 R\' B\' L F L\' R D\'','2026-08-18 07:53:46.274048',10,0,NULL,NULL,NULL,'manual',NULL),(19,'3x3','cfop',20345,'R U\' R2 F\' D B2 U2 F2 U R2 U\' F\' D\' U2 D2 B D2 U L2 U R\'','2026-08-18 11:21:24.550240',10,0,NULL,NULL,NULL,'manual',NULL),(20,'3x3','cfop',20622,'F L\' B2 R2 D2 L U\' B2 R\' U2 D L\' R\' U2 F2 D2 R2 F\' R2 B\' R','2026-08-23 17:38:31.609332',10,0,NULL,NULL,NULL,'manual',NULL),(22,'3x3','cfop',18735,'R L2 U D\' B\' L B F B U2 B2 F U F2 D2 L2 F2 D F L\' B\'','2026-08-28 23:15:17.640282',6,0,NULL,NULL,NULL,'manual',NULL),(23,'3x3','cfop',20725,'U D2 F L U R\' B F U L\' U2 L2 R\' B F\' U2 B R L\' R2 F\'','2026-09-01 09:43:42.387715',6,0,NULL,NULL,NULL,'manual',NULL),(24,'3x3','cfop',21194,'L D2 B2 U2 L\' D L D2 U\' L F L2 U2 D U\' B D2 L\' F2 L2 B2','2026-09-01 09:44:31.068290',6,0,NULL,NULL,NULL,'manual',NULL),(25,'3x3','cfop',24984,'D2 F R U2 D\' B2 R\' B\' L B2 R2 D2 B L\' R2 D\' L D2 B\' L R','2026-09-01 09:45:22.886474',6,0,NULL,NULL,NULL,'manual',NULL),(26,'3x3','cfop',20811,'R\' B2 D\' U\' L\' F B2 L\' D L\' R\' F\' D2 R2 L R2 L\' B2 U\' F2 R\'','2026-09-01 09:46:06.783683',6,0,NULL,NULL,NULL,'manual',NULL),(27,'3x3','cfop',28342,'U B\' F2 L F\' R\' D B2 D2 B F\' B F2 L B U D2 R B\' U\' L','2026-09-01 09:47:07.541082',6,0,NULL,NULL,NULL,'manual',NULL),(28,'3x3','cfop',21242,'R\' B\' R\' B2 D2 U R2 L\' B\' U2 F2 L\' D F\' B D\' R2 B L\' B2 D\'','2026-09-01 09:48:47.753618',6,0,NULL,NULL,NULL,'manual',NULL),(29,'3x3','cfop',28890,'F\' R\' B2 R\' U F D R F\' B\' R2 F\' D\' R\' F\' R\' B D R F\' B2','2026-09-01 09:49:45.902003',6,0,NULL,NULL,NULL,'manual',NULL),(30,'3x3','cfop',24372,'R2 D L\' F\' L U R\' D2 B2 D2 U L2 F2 R B2 U F R\' B2 R\' D2','2026-09-01 09:50:33.899376',6,0,NULL,NULL,NULL,'manual',NULL),(31,'3x3','cfop',18737,'U2 F\' R2 F2 U D2 F D2 R F\' U R2 D U L\' U\' B L R\' U\' L','2026-09-01 09:52:45.505696',6,0,NULL,NULL,NULL,'manual',NULL),(32,'3x3','cfop',21909,'L B\' R2 U D2 B\' U B2 U F\' D\' F\' R\' L U D F\' U2 R\' D R\'','2026-09-01 09:53:29.087194',6,0,NULL,NULL,NULL,'manual',NULL),(33,'3x3','cfop',25233,'U2 R\' U B2 D B\' R U\' D L\' U2 D B\' D L\' R U2 F\' U2 R L2','2026-09-01 09:54:13.628515',6,0,NULL,NULL,NULL,'manual',NULL),(34,'3x3','cfop',28596,'F B L\' B R2 B2 L\' R2 F2 B F2 B\' D\' U\' R\' U\' B F B L F\'','2026-09-01 09:55:06.811389',6,0,NULL,NULL,NULL,'manual',NULL),(35,'3x3','cfop',15695,'F2 D2 R D2 L\' F2 D U2 B2 R L2 U\' F L2 F D\' F\' L\' U2 B L','2026-09-01 09:55:44.086060',6,0,NULL,NULL,NULL,'manual',NULL),(36,'3x3','cfop',21911,'U\' R2 F U L\' R L2 U\' F2 R2 L R2 B\' L2 B F\' D\' F2 D U B2','2026-09-01 09:56:32.947590',6,0,NULL,NULL,NULL,'manual',NULL),(37,'3x3','cfop',30502,'L B2 L R B\' U B F R2 U2 R2 F2 B\' L2 B U2 F2 L F\' L2 B','2026-09-01 09:57:32.554040',6,0,NULL,NULL,NULL,'manual',NULL),(38,'3x3','cfop',24331,'L\' D\' U\' L U2 F\' L2 R2 L\' D\' F D2 L F2 U\' R\' F\' U D2 L2 U\'','2026-09-01 09:58:15.705469',6,0,NULL,NULL,NULL,'manual',NULL),(39,'3x3','cfop',21041,'F U\' R2 L B2 F\' R2 U\' B2 R U2 L2 D L2 F\' U2 B2 D R L U\'','2026-09-01 09:58:56.377639',6,0,NULL,NULL,NULL,'manual',NULL),(40,'3x3','cfop',22138,'U\' D\' U\' R2 U L D2 B2 D2 F\' R2 F\' D R2 U L\' F U\' L2 B\' F\'','2026-09-01 10:00:14.175532',6,0,NULL,NULL,NULL,'manual',NULL),(41,'3x3','cfop',30141,'D\' U\' L2 D2 R L\' U D2 F2 D\' L2 R2 F B R\' L2 R D B2 U2 F','2026-09-01 10:01:04.980957',6,0,NULL,NULL,NULL,'manual',NULL),(42,'3x3','cfop',29188,'R L2 U2 B\' R B\' D2 R\' F B\' U\' F2 B2 U\' L D F2 R U2 F U2','2026-09-01 10:01:52.834357',6,0,NULL,NULL,NULL,'manual',NULL),(43,'3x3','cfop',26128,'D B2 R2 B R\' D2 B\' D F\' B\' R\' U\' B\' F2 B F2 R U2 F\' D B\'','2026-09-01 10:02:40.865311',6,0,NULL,NULL,NULL,'manual',NULL),(44,'3x3','cfop',22549,'L R\' B\' L\' U\' R\' D B\' L D\' U\' B U\' B F R\' L R L\' U2 R\'','2026-09-01 10:03:22.978054',6,0,NULL,NULL,NULL,'manual',NULL),(45,'3x3','cfop',22758,'F\' D\' B U2 R\' D2 B R2 F B\' D2 U L R L2 R\' L2 F\' U\' B L','2026-09-02 20:32:24.697495',6,0,NULL,NULL,NULL,'manual',NULL),(46,'3x3','cfop',36399,'R F\' B\' R F U\' D\' R2 L R U2 D R2 F\' L2 R\' B\' L\' F2 L B','2026-09-02 20:34:16.414178',6,0,NULL,NULL,NULL,'manual',NULL),(47,'3x3','cfop',35989,'U\' R2 L F2 U2 D F2 R B\' F D\' B\' U\' D F L\' F\' B\' R\' B2 F\'','2026-09-02 20:35:20.235407',6,0,NULL,NULL,NULL,'manual',NULL),(48,'3x3','cfop',22690,'B2 F\' L\' D2 B\' R B\' F\' L2 D U\' F B\' F2 U F B F\' R2 L2 D','2026-09-02 20:36:06.772307',6,0,NULL,NULL,NULL,'manual',NULL),(49,'3x3','cfop',25086,'F2 U2 D2 F U2 L D2 L2 R U\' L2 R2 F2 B U2 L2 F\' D\' R\' L R','2026-09-02 20:36:51.530793',6,0,NULL,NULL,NULL,'manual',NULL),(50,'3x3','layer',26043,'D L U D B F\' D\' U\' L D\' R F\' U R U\' B L\' U\' R\' B','2026-09-11 13:36:24.765474',6,0,106,6955,'U B\' R\' B\' B\' L\' U B\' D\' D B\' L B L\' D B D B\' U U D D L\' F L F\' D D D B D\' B\' D\' D\' B\' D\' D\' B D\' R D R\' D D\' D\' D\' B D\' D\' B\' D L\' D\' L D D D\' D\' R\' D R D\' R\' D R D\' R\' D R D L D\' D\' L\' L\' D\' L L D\' L\' L\' D\' D\' L L\' R L\' R U\' L\' R L\' R D\' L\' R F\' F\' L\' R L\' R B\' B\' L\' R','smart',1),(51,'3x3','layer',24992,'D R U D\' F\' L\' R\' U F\' U D F R\' B\' F R\' L\' B R B','2026-09-11 23:05:45.358707',6,0,94,12006,'F\' U\' B U\' R\' R\' D\' D\' R F F U F\' R\' R F F D\' F\' D D F\' D F B D B\' D D L\' F L F\' D D D B\' L B R\' L\' R D R D R\' D D\' D B D\' B\' D B D\' B\' D B B\' B D\' B\' D D L\' R D F D\' F\' D\' L D R\' D\' L B D\' B\' D\' B D B\' L\' B D B\' D\' B\' L B L\' D D','smart',1),(52,'3x3','layer',22984,'D U R\' F\' B D U B\' L D F R B\' D\' B U F L\' F L\' L\'','2026-09-11 23:07:37.846003',6,0,82,7001,'U L\' L\' U U L\' U\' R D D\' D D D\' R D\' R\' D\' D\' B\' D\' B D\' D L\' D\' L D\' D D F L\' F\' L D\' D B D B\' D L\' D\' L D R\' D\' R D\' D\' L\' L D D\' L D L\' D L D\' D\' D L\' D\' L\' F L F\' L\' R L\' R U R\' L F\' F\' L\' R U R L\' L\' R','smart',1),(53,'3x3','layer',28971,'B R L\' D L\' R F\' U B\' U R\' D F B\' R\' U\' D\' R\' B\' L','2026-09-11 23:08:42.730968',6,0,104,12959,'D D U\' R F\' U U F\' U U\' U\' D D\' B\' D\' B D B\' D D B D\' R D R\' D L D\' L\' R\' B\' L B L\' R D D\' L D\' D\' L\' L L\' L D D L\' D\' D\' R\' D R D D L D\' D\' L\' D\' L D L\' D D\' D\' R\' L B L B L\' B\' L\' R L\' F L F\' D D\' D\' L\' L L D L\' U D\' L\' L\' D\' D\' D L D\' L\' L\' L D L\' D L L U\'','smart',1),(54,'3x3','layer',27001,'D\' F B U\' B L F\' R U D F\' D U B U B U L D R','2026-09-11 23:09:34.502700',6,0,112,4951,'R F L L B B U\' D R\' D D R R D R\' R\' D D R D D F L\' F\' L D D\' D R\' D\' D\' R D\' D D\' R\' D R D\' L\' D\' L D\' D D\' F F\' D D D\' D\' F D\' D\' F\' D R\' D\' R B D R D\' R\' D R D\' R\' B\' L D L\' F\' L D L\' D\' L\' F L L D\' L\' D\' L L\' L D L\' D L D L\' F\' L D L\' D\' L\' F L L D\' L\' D D L D\' L\' D\' D D','smart',1),(55,'3x3','layer',26014,'B\' L B\' R L B D B D L\' F\' R L U B\' F D\' F\' B\' R','2026-09-11 23:10:25.578654',6,0,100,7000,'R\' L B\' D\' R F\' R\' D\' D L\' D\' L U U U D B\' D\' B D\' D\' D B D B\' D F D\' F\' B\' D\' D\' B B D B\' B\' D B D D R\' D\' R D\' F D F\' D L D\' L\' D L L\' D F\' D\' F D\' F\' D F D D R R\' D L R\' D B D\' B\' D\' R D L\' D\' D\' D\' D F\' U F D F\' U\' F D\' D\' F\' U F D F\' U\' F D\' D\'','smart',1),(56,'3x3','layer',21991,'L\' R\' U\' B L L B F\' R F\' U\' L F\' L\' B\' L D\' R B L\' B\'','2026-09-11 23:11:18.707552',6,0,86,9010,'F\' L\' U\' U F U F\' U\' F\' B B U F D\' F\' D U F D\' F\' U\' D D F\' R F R\' D L D L\' D D D L\' D D L D\' B D B\' D\' D\' F\' R F R\' F D F\' D\' F D F\' F\' D\' F\' R F D F D\' R\' D\' D\' D F F D F\' D F\' D\' F D\' F F D\' U F\' D F U\' D\' D\'','smart',1),(57,'3x3','layer',21030,'B R\' D B L R\' B\' F\' D L\' R\' U R\' F R B D\' L\' F\' L\'','2026-09-11 23:12:03.607824',6,0,84,6950,'D L\' U F U B U U U F D F\' D\' U\' D D U\' F L B\' L\' B F\' D\' F D\' F\' D\' F D\' F\' F\' D F D\' D\' D\' F\' D F D R\' D\' R D D D R D\' R\' D R D\' R\' D R D\' R\' D\' B R\' B\' R D R D\' R\' D R D R\' B\' R D R\' D\' R\' B R R D\' R\' D D\'','smart',1),(58,'3x3','layer',28018,'F\' L\' B\' U\' D L D F D L\' U D\' F D U\' L\' B U F\' D\'','2026-09-11 23:12:59.429270',6,0,84,8955,'R U R\' U U B\' D\' D L\' F\' R F L U D\' R D\' R\' R\' R D\' L\' D L D D L D\' L\' D L\' D\' L D\' L D\' L\' D F\' R F R\' D\' D\' D F\' D\' F D D\' R F D F\' D\' L R\' D B D\' B\' L\' R F D\' F\' D\' F D R\' R F\' R\' F D F\' D\' F\' R F R\' D D\' D\'','smart',1),(59,'3x3','layer',25021,'L D\' B\' D\' R D R B\' L\' R U\' R F\' R\' U\' D B U\' L\' B','2026-09-11 23:13:51.420023',6,0,94,7901,'D D R F\' B\' B\' L U\' F U D\' D D D\' L D L\' D\' F D F\' D\' D\' L B\' L\' B D\' B D B\' D D R D R\' D F\' D D F L\' D\' L D\' D\' L D\' L\' D D L D\' L\' D\' D\' D D\' L L\' L D L\' D\' L D\' L\' F\' D\' F L D L\' D\' L D L\' F\' L D\' D\' L\' D\' D\' L\' F L D L D\' D\' L\' D D','smart',1),(60,'3x3','layer',30965,'B\' L B\' D\' R\' L D\' B R B R\' F\' L\' R B\' L R U R U\' U\'','2026-09-11 23:14:46.776755',6,0,102,8002,'F U\' L F D\' L B\' L\' B U U D\' D U\' U\' B\' U D\' D D D R D R\' L\' D\' D\' L F L\' F\' L D\' R\' D\' R D\' D\' R\' D R D D D\' D\' L\' D\' D\' L D\' D\' L\' D L D D D D\' D F\' U F D\' F\' U\' F D R F\' R\' F D D F D\' F\' D F D\' D\' F\' D\' D\' D F\' D\' F\' U\' F D\' F\' U F D F\' U\' F D F\' U F F','smart',1),(61,'3x3','layer',30033,'R\' L F D R F\' U F B D\' R B L\' D\' F\' R L\' B L R','2026-09-11 23:15:45.452265',6,0,112,9950,'U L\' D\' D\' R R R F\' R\' D D D\' D\' D\' D\' D\' D\' D D\' D R\' D\' R D\' R D\' R\' R\' D\' R D L\' L L D L\' L D\' L\' L\' D D L R F L\' F\' R\' L D D D R\' B R B\' D\' D\' R D R\' D D D\' D\' L\' D D L D\' D\' L\' D\' L D\' D D R D R\' R\' D\' R\' B R R R\' D R D\' B\' D\' R D R\' B\' R D\' D\' R\' D\' D\' R\' B R D R D\' D\' R\' D D','smart',1),(62,'3x3','layer',15991,'L\' F F U L\' U L B L U\' B\' D\' R U\' L F\' U R\' L\' L\' B F','2026-09-11 23:16:24.901389',6,0,84,7007,'B\' U\' F F D\' R\' R\' D D D B D\' B\' D\' F D F\' D B\' D B D\' D\' B D B\' D D L\' F L F\' D B D\' B\' B\' D\' B D\' D\' L B\' L\' B D\' B D B\' D\' B D B\' D\' R D F D\' F\' D F D\' F\' R\' D\' D\' B D B\' L\' B D B\' D\' B\' L L L\' B B D\' B\' D D','smart',1),(63,'3x3','layer',26971,'L U\' R\' U B L\' U\' F U R F L B\' R\' L\' F B D\' B\' F\'','2026-09-11 23:17:17.501286',6,0,92,7003,'U L\' U\' L\' D\' D F D\' D\' D F\' D\' B F\' R F D R D\' R\' R\' B\' R D D D D F D F\' D D D F\' D F D B D B\' D D D\' L D\' D\' L\' D D D\' D L D\' L\' D D\' R\' R D\' F\' B D R D\' R D R\' R\' D\' R R F B\' D L D L\' D\' L\' F L L D\' L\' D\' L D L\' F\' D D\' D\'','smart',1),(64,'3x3','layer',27987,'U B\' U F\' U\' D\' F\' R\' D L U D\' L F L U B L\' B D','2026-09-11 23:18:14.719123',6,0,100,11950,'F U R\' U U F\' U R U U D\' D B\' B B\' D D B D\' D\' R F\' R\' F D D D R\' R L\' D L R D R\' D D B\' L B L\' D D D D\' B\' D\' D\' B D\' F\' D\' F D\' D\' D\' D\' B\' D\' D\' B D B\' D\' D\' B D\' R L\' L D R\' D\' B\' D\' B D\' B\' D B D B R\' B\' R B D B\' D\' B\' L B B D\' B\' D\' B D B\' L\'','smart',1),(65,'3x3','layer',27000,'L R\' D L R U\' F B\' L F\' U R\' B\' L D B\' L\' D R\' L','2026-09-11 23:19:03.540637',6,0,86,8000,'U D\' D\' F\' R U U F U D D\' B D\' B\' D R\' D\' R D\' D\' R D\' R\' D\' D\' L\' D\' L D D D\' R D R\' D B\' D\' B D D D\' D\' F\' D\' F D F F\' L\' F L F\' D\' B\' L B D B\' L\' B D\' D L D\' L\' D D B\' F F B\' U\' F\' B L\' L\' F B\' U\' F B\' F B\' D\' D\' D','smart',1),(66,'3x3','layer',30001,'F L R\' D L\' L\' D\' R F\' U B D R\' R\' U\' B\' D\' F U\' B L R B D U R\'','2026-09-11 23:20:11.080781',6,0,106,6950,'D\' L B F\' R R D\' B\' L L B F\' D F D F B\' B\' F U\' U\' F B\' B\' F D D\' D\' L\' F L F\' D D\' D\' D\' F\' R\' B R B\' F D B D\' D\' B\' D\' B D B\' F D F\' D F D\' F\' D\' D B D\' D\' B\' B\' L B L\' B D\' D\' B\' D\' D\' B B D\' D B\' B\' B B D\' D\' D\' D\' B\' B\' B B D B\' D B\' D\' B D\' B B D\' U B\' D B U\' D\'','smart',1),(67,'3x3','layer',25979,'L\' U D R B F\' R L\' D\' B R\' U\' B F D\' L B R\' L\' F D F\'','2026-09-11 23:21:12.094827',6,0,102,8950,'U U U\' B U B U\' F\' D F D F B\' B\' F U\' U\' F B\' B\' F D D D B D\' B\' D D D B\' B D D F\' D\' F D B\' D D\' B D\' D F\' D D F D R D R\' D R\' D\' R L D\' D\' L\' D D L D\' L\' D\' D\' F D\' F\' D F F\' F D F\' F\' D\' F D\' F\' D D F D\' D\' F\' B B F\' U B\' F R\' R\' B F\' U F\' B B F\'','smart',1),(68,'3x3','layer',43029,'F\' U\' R\' D U L\' U\' R\' D\' B R\' U D F L\' B\' L\' D\' F\' B','2026-09-11 23:22:23.351465',6,0,140,12950,'U U D\' L\' L\' R\' U D\' D F\' U\' D\' D\' D D U\' U\' F\' F\' D D D\' R\' D R D\' D R\' D R B\' D\' B F\' F F D F\' D D D B D\' B\' D D R\' D\' R D\' L D\' L\' D\' L D\' L\' D\' D\' R\' D\' D R D\' D F D F\' D\' D L D\' D\' L\' D L D\' L\' F\' B D\' R\' R\' R D R\' D\' R\' R\' D R R F B\' D D\' D\' L D\' L\' F L\' F\' L D D\' D D D\' D\' R\' B\' R L\' D\' L D D D\' R\' B R D L\' R R L\' U\' R\' L F\' F\' L\' R U\' L\' R R L\' D\'','smart',1),(69,'3x3','layer',24997,'D U\' L D\' F\' U D\' R\' L\' U B R U\' L\' D\' L F B\' D\' F\'','2026-09-11 23:23:27.906552',6,0,98,8952,'U B\' U F D L L U U D B D\' B\' D\' B D\' B\' D\' D D\' F D\' F\' F D F\' F\' R\' B R B\' F D D D\' D B R F\' R\' B\' F D B D\' D\' B\' D L\' F L F\' D\' D\' D\' B D B\' D B D B\' D D B\' B\' U\' B D\' D\' B\' U B D\' D\' B D\' D\' B D B\' L\' B D\' D\' B\' D\' D\' B\' L B D B D\' D\' B\' D D','smart',1),(70,'3x3','layer',32004,'B\' R\' U\' R\' L\' F\' D F R\' D L F\' U F\' L\' R D\' U\' B F\'','2026-09-11 23:24:20.825148',6,0,104,6001,'L L B B\' U\' B R R U U U\' D\' L D\' L\' R\' D R D\' D D\' D D F\' R F R\' D\' D\' F D F\' D D D\' D\' D D R D\' D\' R\' D D B\' L B L\' D\' D R\' B R B\' L D L\' D R D R\' D F D\' B\' D L D L\' D\' F\' B D R D R\' D R D\' R\' D D D\' R D\' D\' R\' B R D\' R\' D\' R D R\' B\' R D R\' D\' R\' B R B\'','smart',1),(71,'3x3','layer',22982,'U D B L F\' D U F\' U\' L\' B\' R D U F\' U R B\' F R\'','2026-09-11 23:25:07.164385',6,0,82,7007,'R\' B U\' B F\' R F D\' D F\' D F F\' D F D\' D\' B\' D B D\' D\' D\' D F\' D\' F D\' D\' L\' D\' L F D\' F\' D D F D\' F\' D D\' D\' F\' D F D\' D\' B\' L\' F L F\' B D\' D D\' D\' B R F\' R\' B\' R F R\' F D F\' R\' F D F\' D\' F\' R F F D\' F\' D D','smart',1),(72,'3x3','cfop',22049,'B L D F\' U\' F\' B\' U D F U\' B D L\' B F L\' D\' B F','2026-09-11 23:26:03.197922',6,0,84,5950,'R L\' B R R U U B\' D L\' D D L U U D\' B R\' B\' R D D\' D F\' D\' F D\' R\' D\' R D\' B D\' B\' D\' D\' F\' D F D\' D\' D\' B\' L B L\' B D\' B\' D\' D\' D\' B D B\' D B D\' B\' D\' B\' L B L\' D\' D\' B B D B\' D B\' D\' B D\' B B D\' U B\' D B U\' D\'','smart',1),(73,'3x3','cfop',22017,'D B R\' L U\' B\' F R F\' R D B\' U L\' B\' R B\' D\' B R L\'','2026-09-11 23:27:02.915550',6,0,78,9957,'D U\' L B\' U U B\' U\' U\' D B\' D B D\' D\' D\' L D L\' D\' D\' L\' D D L R\' R D\' D\' B R\' B\' R D\' D\' D\' D D R\' D R D D L\' D D L D D L\' D\' L L B R\' B\' L\' B R B\' D D L\' D\' L B L\' D\' L D L B\' L\' L\' D L D D','smart',1),(74,'3x3','cfop',21992,'B\' L U F\' L\' U F B R\' L\' B\' U R\' L F R\' F D L R\'','2026-09-11 23:27:50.931015',6,0,82,9000,'L\' R\' U U U\' L U U B R\' B\' R L D\' D\' L\' D D B D\' D\' B\' D\' D\' D F F\' R\' D\' R D D F L\' F\' L F\' D F D\' D D D D L\' D\' D\' L D\' L\' D L D D\' D\' R F R\' L D L\' D\' R F\' R\' D L D L\' D\' L\' F L L D\' L\' D\' L D L\' F\' D\'','smart',1),(75,'3x3','cfop',27066,'R\' U\' R U\' F B\' D L\' F\' L\' R F\' B\' R B\' U B\' L\' F\' U','2026-09-11 23:28:42.890465',6,0,100,7957,'R\' U\' L\' U U F\' D\' D U B\' D D\' D\' D\' R D\' R\' D\' D\' B D B\' F D\' F\' D\' F D\' F\' D\' D\' B\' D\' B D\' D D\' D\' F\' D F D\' D\' F D\' D\' F\' F\' D\' F D\' F D\' D\' F\' D R\' D\' R D\' D\' R F\' R\' F D D F D\' F\' D F D\' D\' F\' D\' F D F\' F D\' F\' F\' D F D\' F\' R\' D\' R F D F\' R F\' R\' F D\' F D\'','smart',1),(76,'3x3','cfop',24981,'U R D B F\' D\' R\' D F D\' R D R\' U D R\' B D B\' F','2026-09-11 23:29:30.953864',6,0,82,7951,'U U F F F\' F\' U\' U L L D\' D\' B B D D B\' L B L\' F D F\' D\' B B\' D D F\' D\' F D\' D B\' D\' B D\' B D\' D D B\' D D B D\' B\' D B\' D\' B D\' B D B\' D B D\' B\' D\' B\' L B L\' B D B\' L\' B D\' D\' B\' D\' D\' B\' L B D B D\' D\' B\'','smart',1),(77,'3x3','cfop',20021,'F\' D B\' L\' D B R L\' F\' L\' U B\' D\' R\' F R D\' F U D','2026-09-11 23:30:15.802240',6,0,84,10950,'D L\' U U F L L R\' B R D\' R D\' R\' L\' F\' R F L R\' B\' L B L\' D\' U U D R D\' R\' U U D\' D\' D\' R D\' R\' B\' D\' B D D\' D\' R D\' D\' R\' R\' B R B\' D\' D\' R\' L B R B\' L\' D R\' L L R\' U\' R\' L L R\' D\' R\' L B\' B\' L R\' R\' L F\' F\' L R\'','smart',1),(78,'3x3','cfop',19981,'D\' L R\' D\' F\' U\' L\' D L\' B\' F U\' F\' L F\' L B\' L\' L\' B F','2026-09-11 23:31:02.032990',6,0,88,5950,'R\' B R\' U L D\' B B U U D\' D D L D\' L\' L\' D L D\' R\' D R D\' D\' D F D F\' D\' B R\' B\' R D\' R D R\' D\' R D R\' F\' D F D L D L\' D D L D\' L\' D D L\' F F R F R\' F L D\' L\' F L B\' U\' F U U L U\' L\' U\' U U\' F\' U U L U\' B F\' D D','smart',1),(79,'3x3','cfop',19982,'U R\' L B D U B\' U F D R\' D\' L B U\' F U R F\' U\' B','2026-09-11 23:31:45.791892',6,0,84,6000,'U\' R U\' L\' D\' D\' F F D D\' F D\' F\' L\' D\' L D\' D B\' D\' B D\' R D R\' D\' D\' F L\' F\' L D\' D\' R\' D R D\' R\' D R D\' R\' D R D\' D\' D\' D\' R\' B\' L B\' L\' B L B\' L\' B\' B\' R D\' L D L\' D L D L\' F\' L D L\' D\' L\' F L L D\' L\' D D L D\' L\'','smart',1),(80,'3x3','cfop',17073,'U\' R\' F\' D\' U\' B L F D F D\' U\' B\' R\' L F D F\' R\' D','2026-09-11 23:32:25.857490',6,0,74,6955,'D\' R F\' L B B U D\' R D\' R\' F D F\' D R D\' R\' D D R D\' R\' D\' B D\' B\' D D\' F\' D\' F B D\' D\' B\' D D B D\' B\' D\' D\' D D\' L D L\' B\' D\' B D\' B\' D D B D D F B\' B\' F U\' F\' B L\' L\' B\' F U\' B\' F F B\'','smart',1),(81,'3x3','cfop',21000,'U\' D F\' D L\' L\' D\' B\' U\' L U\' F R F\' R B R\' F\' R L\' F\' L\' D\' F','2026-09-11 23:34:56.348208',6,0,81,8960,'L\' U F\' U F\' D D\' B\' B\' D D\' R\' D\' R U D L D L\' R\' D D D\' D R D F\' R F R\' D D\' D\' B D B\' B\' D\' B D\' D D F L\' B\' L B L F\' L B\' L\' B D B D\' B\' D\' B\' L B R\' U\' L U U B U\' U\' U B\' U\' L\' U U B U\' L\' R D D','smart',1),(82,'3x3','cfop',19981,'F R\' B R\' U L F B D\' B U\' R U\' B U\' R\' B\' R\' B D\'','2026-09-11 23:35:58.131358',6,0,80,11951,'U U F\' R R D\' B B U D\' D\' B D B\' D F D\' D\' F\' F\' D\' F D B D B\' D B\' D B D\' F D F\' D F D\' F\' D D\' F D F\' D\' F\' F\' F F D F\' D\' F\' R F D F D\' R\' F\' B B F\' U\' F\' B F\' B D\' B F\' R\' R\' F\' B F\' B L\' L\' B F\'','smart',1),(83,'3x3','cfop',21994,'U\' R\' U L\' B\' F\' R\' U\' L B\' U\' L\' F L\' R U\' B\' L F\' B U\'','2026-09-11 23:36:56.874042',6,0,68,5956,'U\' R F F B\' U\' L\' D\' D F D\' F\' D B D\' B\' R F\' R\' D\' D\' F\' D F D\' F D F\' D R\' B R B\' F\' D F D\' F\' D\' F D F D F\' F\' D\' F\' R F D F D\' R\' F D F\' D\' F\' R F F D\' F\' D\' F D F\' R\'','smart',1),(84,'3x3','cfop',24000,'U\' R L U\' L R\' B\' D U R D\' L\' R\' D\' F\' L\' R\' U L F','2026-09-11 23:37:44.050686',6,0,82,6901,'L\' U\' L U U F D D L\' F L F\' D\' D\' L D L\' D F\' R F R\' D\' D\' D R D\' R\' D D D D B\' D\' B D\' D\' B\' D B D D\' D\' R\' L D B D\' B D B\' D\' D B\' D\' B B L\' R D\' F\' R F L\' U\' R L\' L U U F U\' F\' U\' R\' U U F U\' R\' L D\'','smart',1),(85,'3x3','cfop',25979,'U\' L\' D\' R B R\' U\' R\' B\' L B\' R U\' L\' F R\' F\' B\' U D\'','2026-09-11 23:38:34.113087',6,0,74,7001,'B L F\' R U\' R U U\' D\' F D\' D\' F\' D\' D D\' B\' L B L\' D\' D L D\' L\' L B R\' B\' L\' R D\' D\' R\' D R F\' R F R\' D D\' R R\' R\' B\' R L\' D\' L D R\' B R D\' D L D L\' D\' U L\' L\' D\' L D\' L\' D L\' D L L U\' D','smart',1),(86,'3x3','cfop',20072,'F\' D F\' B\' L F B\' U F D R\' L\' F L\' B\' R\' F\' L F\' R\'','2026-09-11 23:39:16.016416',6,0,84,5950,'U\' D B L F F D\' R R U U D B\' D B B B\' D L D L\' D D\' R\' D R R\' D\' D\' R D\' B\' D\' B D\' D\' L\' D L D\' R\' D\' R D D D D L\' D L D\' L\' D\' L D\' D\' F D\' B\' D L D L\' D\' F\' B D\' R D R\' D\' R\' B R R D\' R\' D\' R D R\' B\' D D','smart',1),(87,'3x3','cfop',29071,'R U\' B\' R F U D\' R B F R F\' U B R\' F L F\' B R','2026-09-11 23:40:06.433445',6,0,108,5951,'D\' F\' R B B L\' L\' B U U U B D\' B\' D R\' D\' R D\' L\' D L D R D R\' D D\' L D\' L\' D D D\' D\' L D\' D\' L\' D F\' D\' F F\' D\' F L B\' L\' B D\' D\' D F\' D F D\' F\' D F D D\' R D F D\' F\' R\' D\' R D\' L\' D F D F\' D\' L R\' D B D B\' D B D\' B\' D B D\' D\' B\' B\' F B\' F U F\' B L\' L\' F B\' U F B\' B\' F','smart',1),(88,'3x3','cfop',20034,'F L F B D R\' F D U\' L\' R U\' R D\' U\' F B L B L\'','2026-09-11 23:40:51.118457',6,0,80,9950,'B U F L\' D D R D R F\' U U U D\' D\' R\' B\' L B L\' R D\' L D L\' D D D\' D R\' D\' R D\' D B\' D B D\' B\' D\' B D\' F\' D\' F D F\' D\' D\' F D\' D\' L D B D\' B\' D B D\' B\' L\' D F\' U F D\' F\' U\' F D\' D\' F\' U F D\' F\' U\' F D\'','smart',1),(89,'3x3','cfop',22978,'L\' B B\' D\' B\' R D L B\' F\' D\' U\' B\' U\' B L\' U F\' L\' B B L F U R L B L D','2026-09-11 23:41:58.921602',6,0,84,7059,'B\' F D R R U R U\' F D\' F\' D\' D\' D\' D R D\' R\' D\' L\' D\' L D\' D B\' D\' D\' B D B\' D\' D\' B D\' D\' D F F\' D\' F\' D F L\' L D F L\' F\' L F\' D F D\' D\' B D B\' D\' B D\' B\' L\' D\' L B D B\' F B\' F B\' U F\' B L\' L\' B\' F U B\' F F B\' D','smart',1),(90,'3x3','cfop',20998,'B\' R\' U\' D\' R\' U\' R U\' B\' L\' B R B D\' F U\' R\' D\' F L\'','2026-09-11 23:43:26.417559',6,0,84,6951,'L U\' F B\' U U D\' D L\' D\' D\' L D\' R\' D D R R D R\' D L D L\' R\' B\' L B L\' R D\' D L D\' L\' D L D\' L\' D L D\' L\' D D\' R\' D D R D D D\' D F\' R F R\' D D D\' B\' D\' L\' D L B D R\' R R\' D\' R F R\' D\' R D R F\' R\' R\' D R D','smart',1),(91,'3x3','cfop',18001,'U\' F D\' B U\' R\' L\' D L F\' U L\' B R\' U\' F R F L\' D\'','2026-09-11 23:44:11.220908',6,0,72,10956,'B\' L\' F L B\' B B U U U D\' F\' R\' B R B\' F D\' F\' D\' F D L\' D\' L R\' D D R D R\' D\' R D D F\' D\' F D\' D\' F\' D F F\' R R B R B\' R F D\' D\' F D F\' R\' F D\' D\' F\' D\' D\' F\' R F D F D\' D\' F\' D\'','smart',1),(92,'3x3','cfop',23994,'B R U\' F L F D U\' L\' D\' R\' F\' B\' R\' L\' F L\' R D R','2026-09-11 23:44:59.367156',6,0,100,7952,'L D\' F\' R F F\' F U U B D F\' D\' R F\' R\' F D\' F D F\' U\' D D L D L\' D D R R\' R\' D\' R D B R\' B\' R D\' D\' R\' D R L\' D D L D D\' R\' D R D L\' D\' L D\' D\' L\' D L D\' D D F D\' B\' D L D L\' D\' F\' B D\' D\' R\' D\' R D R R\' U\' R R R\' R D R\' D R D\' R D\' R\' R\' U D\' D\'','smart',1),(93,'3x3','cfop',26998,'F\' L D B D R\' F\' R F\' B\' L\' B F\' R\' F\' B\' U\' B\' R\' U','2026-09-11 23:45:47.341771',6,0,110,4951,'L\' L\' F D\' D\' R R L D B D\' B\' D B D\' B\' F\' D F F\' D D F D\' L D L\' D F\' D\' F D\' L D L\' D D D\' R\' D R D\' D\' R D\' D\' R\' R\' D\' R D\' D D\' D\' R D\' R\' D D\' R\' B R B\' R R\' R D\' R\' D D\' D\' R D\' D\' R\' R\' B R B\' D\' D\' L R\' B R L\' L B\' L\' D\' D\' B R D\' R\' D\' R D R\' B\' R D R\' D\' R\' B R B\' D D','smart',1),(94,'3x3','cfop',26995,'U\' R\' B\' D\' F L\' F B\' L R B U\' L\' U\' F R U\' R F B','2026-09-11 23:46:41.333011',6,0,92,12959,'D\' L L D\' D\' F F U F F U D D D R\' D R D\' D\' F L\' F\' L D D R\' D\' R D R\' D D R D\' F D F\' D D\' B\' D\' D\' B D\' D\' L\' D\' L R D\' D\' R\' D B\' D\' B D R\' B B L B L\' B R D\' D\' D\' D\' D\' R\' D\' R D U\' R R D R\' D R R R\' D\' R D\' R U U\' R U D\'','smart',1),(95,'3x3','cfop',22981,'F B\' F\' L B\' U F U D B U\' L\' B L\' R D\' U L\' D\' R D\'','2026-09-11 23:47:29.641230',6,0,94,8001,'R\' U\' R B D\' D\' F\' F\' U D\' D\' R D R\' D B\' D\' B D F\' D D B F B\' B R F\' R\' F B\' D\' F\' D D F D F\' D\' F D\' D\' B D\' D\' B\' D L\' D\' L D D B F\' D\' R\' D R\' D\' R\' R\' D R R F B\' D D\' D\' D\' L\' L\' F F L D\' D\' L D\' D\' L\' L L\' F L D L\' D\' L\' F L L D\' D\'','smart',1),(96,'3x3','cfop',32040,'F\' B\' D U R\' F\' L F D\' F\' L B F\' R\' L B D\' L\' F\' B\' D','2026-09-11 23:48:31.674756',6,0,124,10950,'F\' F F\' U F U\' U\' F\' U U L U U D\' R\' D R D D L D\' L\' D R\' D R R D\' D\' R\' D R D\' R\' D\' D L B\' L\' B L\' D L B R\' B\' R D R D\' R\' D\' R D R\' D R D R\' B\' R D R\' D\' R\' B R D D\' D R D\' D\' R\' D D D D R D\' R\' D\' R D\' R\' D R D\' R\' D\' L B R\' B\' L\' B R B\' D\' D\' R\' U R R\' U\' R R\' U R D\' R\' U\' R D\' D\' R\' U R D\' R\' U\' R D D','smart',1),(97,'3x3','cfop',26994,'U D\' U\' D U D\' L\' R\' D\' F\' D L\' U\' B\' L\' U\' B F\' U R\' R\' B\' F\' U\' L\'','2026-09-11 23:49:34.824674',6,0,94,8950,'U R U B\' L L D L\' D\' L D\' D\' L\' D L D\' D\' B R\' B\' R D\' D\' D\' D\' D F D\' F\' D\' F D\' F\' D F D\' F\' D\' D\' D D F\' D\' F D\' F\' D\' F D\' R F\' R\' R F R\' R F\' R\' B R F R\' B\' R D F D\' F\' F\' R\' F D F D\' F\' F D F\' R\' F D\' D\' F\' D\' D\' F\' R F D F D\' D\' F\' D','smart',1),(98,'3x3','cfop',23999,'F U R\' F L F U\' R L\' F\' R\' U\' L\' U\' B\' R\' B R D R F','2026-09-11 23:50:23.459655',6,0,92,6050,'D F R B R\' L U D\' D\' D\' R D R\' R\' D\' R D D L\' D L R D R\' D D B\' L B L\' D L D\' L\' D B\' D\' D\' B D\' D\' D\' L D L\' D\' D B\' D B D\' B\' D\' B D\' D D\' D R D F D\' D\' F\' D\' F D D F\' D\' R\' D B D B\' L\' B D\' D\' B\' D\' D\' B\' L B D B D\' D\' B\' D D','smart',1),(99,'3x3','cfop',24982,'L\' F R\' F R\' L\' L\' D L\' U F D\' R D L U L\' B D U B\'','2026-09-11 23:51:08.657081',6,0,94,5000,'D L R\' B\' F\' D\' B R\' B\' R U U U U R\' U U R\' D\' D\' R D\' D\' L D L\' D R D\' R\' D R D\' R\' D\' L\' F\' R F R\' L D D D D\' R D R\' D\' B D B\' D\' D B\' D\' B D D B D\' D\' B\' B\' D\' B B D\' B\' B\' D\' D\' B D D\' D\' B\' U B D\' B\' U\' B D\' D\' B\' U B D\' B\' U\' B D\' D\'','smart',1),(100,'3x3','cfop',21082,'D F\' L\' U\' D\' F D\' U L B\' L\' U R\' D\' F L\' U\' R D B\'','2026-09-11 23:51:47.364951',6,0,94,3950,'R\' F\' L\' U U F\' U D\' F D\' D\' F\' F\' D\' F D\' D\' D D\' R F\' R\' F D D B D\' D\' B\' D\' D\' L\' D\' L B D\' D\' B\' D D\' R D\' D\' R\' D D D\' D R D\' R\' D D D D L\' D L D\' L\' D L D R D\' D\' R\' R\' D\' R R D\' R\' R\' D\' D\' R D\' R\' L L R\' U L\' R B\' B\' L R\' U R\' L L R\'','smart',1),(101,'3x3','cfop',27987,'F B\' U B F R\' F R U\' B\' D R\' D R U B U\' D L D','2026-09-11 23:52:39.548306',6,0,102,8950,'D U\' R F\' R\' R\' U U\' D\' D\' D\' D D B R\' B\' R D D F\' D\' F L B\' L\' L L\' B R\' B\' R D\' L\' D D L D\' D\' L\' D L D\' D\' D\' D\' F D\' F\' B\' L\' F L B F\' D D D F\' R F R\' D\' D\' F D F\' D\' D\' D\' F\' D\' R F\' L\' L R\' F R F\' R\' F D F D F D F\' D\' U F\' F\' D\' F D\' F\' D F\' D F F U\' D','smart',1),(102,'3x3','cfop',19999,'D L\' D F\' U B\' R\' L\' D R D U R B D\' B\' R B\' U F\'','2026-09-11 23:53:22.329130',6,0,82,5000,'R F\' R\' R\' U D\' D D L D\' L\' D\' D\' R\' D R D D D D L D\' L\' L\' D L D\' D\' R D R\' D D D\' L\' D\' L D B\' D\' B D\' D\' L B\' L\' B D\' D D B D\' D\' B\' B\' L B L\' B D\' D\' B\' B\' B\' L L B D\' D\' B D\' D\' B\' L B D B\' D\' B\' L B B','smart',1),(103,'3x3','cfop',20997,'D B F\' U\' F B\' U\' L D\' B D U B\' U R\' L\' F\' U\' L B','2026-09-11 23:54:07.747929',6,0,80,8000,'L\' F L U D\' F\' R U U D\' F D F\' D F\' D\' F D\' D\' F D\' F\' D D R\' B R B\' D\' D\' F D F\' D R\' D\' R L\' D L D L\' D\' L D\' D\' L\' D L F D L D\' L\' F\' D\' R D R\' U D\' R\' R\' D\' R R D\' D R\' D\' D D\' R\' D R\' D R R U\' D','smart',1),(104,'3x3','cfop',21986,'L D\' R\' D F\' B R\' B U\' L D\' B\' L\' D U F\' U\' L\' B\' R\'','2026-09-11 23:54:50.549485',6,0,86,7002,'U U B\' U\' F F D B R\' B\' D D D F\' D\' F U D R D R\' D L\' D\' D\' L D L\' D\' D\' L D\' B D B\' D D D\' D\' D\' L D\' D\' L\' D D\' D\' L D\' D\' L\' D D R\' D\' R D L D\' L\' D L\' D\' L D\' L\' D D L D\' D\' L D L\' F\' L D L\' D\' L\' F L L D\' L\' D\'','smart',1),(105,'3x3','cfop',22949,'U R\' U B\' U L R B L R\' U\' F B D F\' L\' D\' B L\' R\'','2026-09-11 23:55:35.371103',6,0,92,5960,'D R F\' L\' U R U U D L D\' L\' U U D\' D\' U D\' D\' B D B\' U\' F\' D D\' F L\' F L F\' U D\' D B D B\' D\' D D\' D\' B\' D B D\' D\' R D R\' D\' B\' D\' D\' B B D B\' B\' D B D\' D\' B\' L B B R\' B\' B\' L\' B B R B\' B B\' D\' D F\' D\' F L F\' D\' F D F L\' F\' F\' D F','smart',1),(106,'3x3','cfop',31955,'D U F B L U R\' B\' U\' D\' L U D L R F\' D\' R B R','2026-09-11 23:56:29.344639',6,0,114,5950,'U F\' B U F\' U F\' F\' B F\' B U\' U\' F\' B F\' B U U F D D B D\' B\' D B D\' B\' D\' F D\' F\' D D\' B D\' D\' B\' L D L\' D\' D B D\' B\' D\' B D\' B\' D B D\' B\' D D\' R\' D\' D\' R R D R\' R\' D R D D\' D\' D D L B R\' B\' B L\' R L R\' R B\' L\' L B L\' R D R\' D\' L B\' L\' D R D R\' D\' R\' B R R D\' R\' R R\' D\' R D R\' B\' D D','smart',1),(107,'3x3','cfop',19051,'U F B\' U\' R B\' R\' B U D R\' D U\' B\' R\' B\' L U B R\'','2026-09-11 23:57:09.443054',6,0,92,4900,'D\' F\' R D B B D\' F D\' D\' F\' D U\' D B\' D\' B D\' D\' F\' D F D\' D F\' D\' D\' F D\' L D L\' D D\' F D\' D\' F\' D\' L\' D\' L D\' D D\' D\' D D F D\' F\' D F D\' F\' D F D\' F\' F D\' D\' F\' F\' R F R\' F D\' D\' F\' D F\' R F L\' U\' R U U F U\' F\' U\' R\' U U F U\' R\' L D','smart',1),(108,'3x3','cfop',23009,'U\' L U\' F U F L B F\' L\' R B\' R\' F\' L D R F D\' R','2026-09-11 23:57:56.621567',6,0,80,8000,'D B\' L\' F B B D\' R\' R\' D D D\' R\' D R D D L D\' L\' D D B\' D\' B D D D D D\' F D\' D\' F\' B D\' B\' D F D\' F\' D D F D\' F\' D\' D\' D D\' D\' F L\' F\' F\' R F F L F\' F\' R\' F F D F\' R\' F D F\' D\' F\' R F F D\' F\' D D D\'','smart',1),(109,'3x3','layer',20014,'R\' D R F D R\' D\' F\' L D\' B\' L F D\' U\' R D\' B F L','2026-09-12 10:07:00.305629',6,0,82,8001,'U\' R\' L L U U U R\' U U D\' D\' D\' L\' D\' L D R\' D\' R D\' R D\' R\' D B\' D\' B D D D\' F D\' D\' F\' B\' L\' F L F\' B D\' D F D\' D\' F\' D F D\' F\' D F D F\' D F D\' F\' D\' F\' R F R\' D D\' F\' D\' D\' F D\' D\' F\' R F D F\' D\' F\' R\' F F','smart',1),(110,'3x3','cfop',20013,'B\' R F\' L U R\' L\' B L D L\' R F\' R U F\' U\' F\' U R\'','2026-09-12 10:07:47.389254',6,0,88,5005,'D\' R L L U\' R R D L\' D\' L L\' D D L R F L\' F\' R\' L D\' D\' L\' F\' R F R\' L D R D\' D\' R\' D D B\' L B L\' D D B R\' B\' R D\' R D R\' D\' R D R\' D D\' D\' R D R\' D R D\' R\' D\' R\' B R B\' D R R D R\' D R\' D\' R D\' R R D\' U R\' D R U\' D\'','smart',1),(111,'3x3','cfop',20008,'D U\' R U F D\' U\' B\' D L\' R B U L U D\' B\' U\' R\' L\' L\'','2026-09-12 10:08:30.356294',6,0,78,5951,'F\' B D R F F D D U\' D\' B\' D B U D D D R D R\' D\' D R D\' D\' R\' L D\' L\' D\' L\' D D L D\' D\' R D R\' L\' D D L D\' D\' L\' D L D\' R\' D\' R\' B R B\' D R D R\' U R D\' R\' U\' R D\' D\' R\' U R R\' R D\' R\' U\' R D\' D\'','smart',1),(112,'3x3','cfop',19984,'R\' U F L R F U\' B R U\' D\' F L U\' R\' B D\' B\' F U\'','2026-09-12 10:09:15.329627',6,0,90,7001,'B U\' L\' D F F D D\' R\' R\' D F\' D D F B R F\' R\' F B\' D D B D\' B\' D\' B D\' B\' D\' F\' R\' B R F B\' D D\' B\' L B L\' B D\' B\' D D L D L\' D F\' D\' F D D D\' D\' L B\' L\' L\' F L L B L\' L\' F\' L D\' D\' L\' U L D L\' U\' L D\' D\' L\' U L D L\' U\' L D','smart',1),(113,'3x3','cfop',20004,'F\' R B\' D\' F R L D\' R U D R D U\' R\' L\' D\' B\' L\' D\'','2026-09-12 10:11:25.904734',6,0,78,9951,'L B\' U F\' U\' L D\' L\' D\' D B\' D\' B D\' D R F\' R\' F R\' D R D\' D L\' D\' L D\' L D\' L\' D F\' D\' F D\' D\' D L\' D L D\' L\' D\' L D D L D L\' D\' L\' F L L D L\' D\' F\' D\' L\' R R L\' U L R\' F\' F\' R L\' U L\' R R L\' D\' D\'','smart',1),(114,'3x3','cfop',35008,'L R D\' D\' R\' L\' F L D\' L\' D R\' U B\' F L R\' B\' U\' L U D R\' L','2026-09-12 10:13:46.480378',6,0,110,3954,'L U R\' R R\' R R R F\' U F U\' F\' U U D F D F\' D B\' D\' B D L D L\' L\' D L R\' D\' R D B R\' B\' R D D D\' L\' D L D D D\' F D\' F\' D\' B D B\' D D R\' D\' D\' R D R\' D\' R D\' D\' R D\' D\' R\' R\' B R B\' D\' D\' L R\' B R B\' L\' R D R\' D\' D R D\' R\' R D R\' B\' R D\' D\' R\' D\' D\' R\' B R D R D\' D\' R\' D D','smart',1),(115,'3x3','cfop',30025,'U F\' U R D\' F U D R\' U R\' L D\' B U\' D\' B\' U F B\'','2026-09-12 10:14:31.477339',6,0,116,5004,'B F\' U\' U F U\' F\' D D R R U D D\' D\' B\' D B D\' B\' D B D\' R F\' R\' F D\' D\' R D\' R\' D D B\' D\' B F\' D F D D\' D B\' L B L\' D\' L D L\' D\' D\' B D B\' D L\' D\' L D D L L\' D\' L D L\' D L D\' L\' D\' L\' F F F\' F\' L L\' F L F\' D\' D\' D\' L D L\' L\' D\' L\' F L D L D\' F\' D L\' R R L\' U R\' L F\' F\' L\' R U L\' R L\' R D','smart',1),(116,'3x3','cfop',21960,'F B\' D\' R\' F D\' U F\' B\' R F L F U B\' F\' U\' D\' R F','2026-09-12 10:15:09.769540',6,0,80,3005,'B L\' U\' U\' L U U U U U\' D D B D\' B\' U\' D\' B D\' B\' F D\' F\' D D D\' D\' B D B\' D D B D\' B\' D\' D\' D\' D\' R D R\' D R D\' R\' D D D L B R\' B R B\' R\' B R B\' B\' L\' D\' R\' D\' R U\' D R R D R\' D R D\' R D\' R\' R\' U D','smart',1),(117,'3x3','cfop',18001,'L\' F\' L B F L\' F\' R F\' D B\' R D R\' L B L R D F\'','2026-09-12 10:16:48.777716',6,0,84,3950,'R\' F\' D\' D\' R R D\' D\' R D R\' D\' B R\' B\' R D D D F D\' F\' L B\' L\' B D D F\' R F R\' D D D L\' F L F\' D\' D\' L D L\' D L\' L L D\' D\' L\' L\' F L F\' D\' D\' R L\' F L F\' R\' D L\' D\' L D U\' L L L\' L D L\' D L D\' L D\' L\' L\' U D\'','smart',1),(118,'3x3','cfop',33962,'D\' R\' U\' F B\' R D\' F R L F\' D\' L\' L\' R F D U L B D','2026-09-12 10:17:43.805740',6,0,124,7000,'D\' D\' L B\' L\' L\' U U L\' D D\' D D D\' L B\' L\' U U U D\' D R D\' R\' L D\' D\' L\' D D F\' R F R\' D\' D\' L\' D L D\' D\' D D\' L\' D\' D\' L D L\' D\' D\' L D\' D\' R D R\' D D\' D\' D\' L\' L D D D\' D L\' D D L D\' L D\' D\' L\' R\' B\' L B R L\' D L D\' D\' L\' D\' L D L\' D\' L\' F L D L\' F\' L F D\' F\' D\' D\' L L\' L L D L\' D L\' D\' L D\' L L D\' U L\' D L U\'','smart',1),(119,'3x3','cfop',23014,'L F\' B\' R\' D B\' R\' B F L\' R D R U L\' U R\' U D\' B\'','2026-09-12 10:18:33.514516',6,0,86,12950,'B\' U\' B B U U L D R\' R\' U\' B\' D\' D\' B L B\' L\' B L D\' L\' D\' B\' D\' B D\' R\' D\' R D\' D\' R\' D R D\' D\' D L\' U\' L D\' L\' U L D D D B D R D\' D\' R\' D\' R B\' B D D R\' D\' B\' D\' D\' D\' L\' L\' F F L D\' D\' L D\' D\' L\' F L D L\' D\' L\' F L L','smart',1),(120,'3x3','cfop',26999,'B\' L B R\' U\' F U B\' R D D\' F R B\' F\' D R\' L\' F\' B\' R L U\'','2026-09-12 10:19:30.517094',6,0,94,8000,'F U\' L U U F\' U U U D\' L\' D L F L\' F\' L D\' D B\' D\' B B D B\' D D\' D\' F D F\' D D R\' B R B\' D D R\' D R D\' D\' D\' L D L\' D D D\' F D\' F\' D\' D D\' D\' D\' L D B B\' B D\' B\' L\' D\' D D R F D F\' D\' R\' F D F\' U D\' F\' F\' D\' F D\' F\' D F\' D F F U\' D\'','smart',1),(121,'3x3','cfop',30000,'L\' B L R\' F R B F D U\' R B\' R\' D B L\' F B U\' B','2026-09-12 10:20:22.866902',6,0,110,5951,'D\' R\' B D L L D\' R R U\' D\' D B\' D B D\' D L D L\' D D L\' D L D\' D\' D D\' L\' D L D\' R\' R R\' D R D\' R D\' R\' D D\' D\' R D\' D\' R\' D B\' D\' B D L D L\' F\' R F R\' L D\' D\' L\' D F\' D\' F D D\' R F R\' L L\' R F\' R\' R\' B\' R L\' D\' L D R\' B R D\' D L D L\' F\' L D\' D\' L\' D\' D\' L\' F L D L D\' D\' L\' D\'','smart',1),(122,'3x3','cfop',23021,'F R U\' L B F D U F\' L B U\' F\' R B\' L U\' D B\' U\'','2026-09-12 10:21:06.870376',6,0,92,6000,'R D\' D\' D D\' R\' B R D R F\' D L L U\' D D R\' D R D\' D\' R\' D R D\' D\' L D\' L\' D\' D F\' D\' F B\' L B L\' B\' D\' D\' B B D B\' B\' D B D D\' D\' R D\' R\' B R\' B\' R D D\' D\' L\' F\' R F\' R\' F R F\' R\' F\' F\' L D\' R D R\' B\' R D R\' D\' R\' B R R D\' R\' D D D\'','smart',1),(123,'3x3','cfop',25010,'L\' U\' R\' F\' L\' U L\' F\' L D B L R\' F U D B\' D U B\'','2026-09-12 10:21:56.601329',6,0,96,10001,'L B B R\' B\' D\' L\' F L U U D\' D\' D\' R\' B\' L B L\' R D\' D\' D R\' D D R D\' D\' B\' D\' B D L\' L D D\' L D L\' D\' F D F\' D\' D F\' D\' D\' F D D\' F\' D F D\' R\' B\' B\' L L B L\' L\' B R D\' L\' D\' L D\' L\' D D L D L D L\' F\' L D\' D\' L\' D\' D\' L\' F L D L D\' D\' L\' D D','smart',1),(124,'3x3','cfop',25982,'U F\' R B F U\' L\' U\' F\' L D L\' U\' L\' D\' L\' D\' R\' D\' L','2026-09-12 10:22:42.901633',6,0,106,7000,'D U B\' B\' F U B\' D\' D\' D\' D\' B\' D\' D\' B D\' B\' D B D\' D\' D B\' D\' B D D\' D\' B R F\' R\' F B\' B D B\' B D\' B\' D\' R D R\' D D D\' B\' U\' U B D B\' U\' B D\' B\' U B D\' F\' D F D\' D\' F\' D F D\' D D\' D\' D L B\' L\' B D B D B\' D\' B D\' B\' D\' D D\' B\' D B D\' B\' R\' B\' U B\' B\' U\' B\' U B\' U\' R B D','smart',1),(125,'3x3','cfop',22979,'F\' R\' F\' U\' D L R F B\' R U\' D B\' R\' D\' F\' D\' B\' D\' R','2026-09-12 10:23:43.921607',6,0,97,5950,'R U R\' B U L U U D\' D\' R D R\' D L\' D D L D F D F\' D F\' D F B D B\' D D L\' F L F\' D\' B\' D\' B D\' D\' B\' D B D\' D D L\' D L D\' L\' D\' L D D\' D\' L D\' D\' L\' L\' F L F\' D\' D\' R L\' F L F\' R\' D L\' R L\' R U\' L\' R L\' R D\' L\' R F\' F\' L\' R R L\' B\' B\' R L\' D\'','smart',1),(126,'3x3','cfop',21988,'F\' B\' R L\' B\' U F B D F L\' B\' F L\' D\' L D\' B\' F\' L\' L\'','2026-09-12 10:24:35.639394',6,0,80,9002,'D R B B U L L\' D\' D\' B\' L D\' D U\' B\' D\' B D\' B D\' B\' B\' D\' B D U\' D\' F\' D F U R\' R D\' D\' L D L\' D L D\' L\' D\' D\' R\' D R D D L\' F L D L\' F\' L F D\' F\' L\' L D\' L\' U L D L\' U\' L D\' D\' L\' U L D L\' U\' L D\' D\'','smart',1),(127,'3x3','cfop',21005,'B D B R\' D\' B\' L\' F L\' R\' U\' F\' R\' D\' B U R B\' F\' L\' U D L\'','2026-09-12 10:25:23.639541',6,0,76,5950,'F R B D R R U\' U\' R U U D\' D D\' D\' F D\' F\' L\' D\' L D\' D\' D\' F D F\' D D F D\' F\' D D D\' F\' D F D L D L\' R R\' R D\' R\' B R\' B\' R R\' D\' R D\' R\' D D R D\' L\' D\' L B L\' D\' L D L B\' L\' L\' D L D D','smart',1),(128,'3x3','cfop',18957,'F B U\' L\' R D\' F R\' U R F\' D L\' B\' L B\' D\' R\' U\' B D\' L\'','2026-09-12 10:26:07.627853',6,0,88,4001,'R F\' R\' D\' D\' R\' B U\' D D\' D\' R D\' R\' D D B\' D\' B D D\' D D\' L D\' L\' D\' F\' D\' F D B D\' D\' B\' D D\' D\' F D\' F\' D\' L L\' D\' B D B\' D\' D D\' B D\' D D B\' D B D\' D\' B\' L B D B\' D\' L\' D\' D\' B B\' D\' B\' D\' D\' B D\' D\' B\' L B D B\' D\' B\' L\' B B','smart',1),(129,'3x3','cfop',19901,'B F L F\' B R\' B\' L\' B\' L\' D\' R U L B L R\' D\' R\' L','2026-09-12 10:26:47.633698',6,0,84,6052,'U R\' B B U L U D\' D\' D R\' D R D D L\' D L L D\' L\' D\' R\' D R D\' D\' R D R\' D D R D\' R\' D L\' D L D R\' D\' R D D B D\' B\' D\' B D\' B\' D L\' D\' L D F L\' L\' B\' L\' B L\' F\' D B D B\' D\' U B\' B\' D\' B D\' B\' D B\' D B B D\' U\'','smart',1),(130,'3x3','cfop',39063,'R\' D\' L\' B F\' D\' U\' F R U\' B R L\' D F\' L\' D F\' R D','2026-09-12 10:28:49.976330',6,0,94,10957,'D U\' R\' D\' R\' B R R U B U U U\' L D D\' U U F\' R U\' B U U U U D\' R D\' D\' R\' U D D F D F\' D\' U\' U D\' D B D\' B\' L B\' L\' B D\' D\' D\' F\' R\' B R F B\' D D F\' D F D\' F\' D F D F\' D F F\' F D\' D\' D L D\' D\' L\' D D L D\' L\' F L\' F\' R F L F\' R\' D\'','smart',1),(131,'3x3','cfop',17018,'D\' B D\' R\' D\' F\' D\' U F B R\' L D U\' F\' U\' B\' F U\' B','2026-09-12 10:29:43.702440',6,0,70,6951,'U\' F F D\' D\' F\' R\' R\' D B U\' L B D\' B\' D\' D\' F\' D F D\' B D\' D\' B\' F\' R\' B R F B\' D\' L B\' L\' B D\' B D B\' D F D F\' B D\' D\' B\' D\' B D B\' D\' D R R\' L B D B\' D\' R L\' D F D\' F\' R\' D\' D\'','smart',1),(132,'3x3','cfop',19048,'F\' B R F\' D F L\' U U F\' U\' F\' B\' L U\' F R U\' R\' F\' L','2026-09-12 10:30:23.731101',6,0,92,3950,'B\' L F D B B R\' U U D\' F D\' F\' D L B\' L\' B D\' B D B\' D D R D R\' D\' D\' B D\' B\' D L\' D\' L L D\' D\' L\' D D L D\' L\' D\' D\' D\' L D L\' D L D\' L\' D\' L\' F L F\' D\' D\' D\' L D L\' L\' D\' L\' F L D L D\' F\' D L\' U L D\' L\' U\' L D\' D\' L\' U L D\' L\' U\' L','smart',1),(133,'3x3','cfop',20004,'B F\' U B\' D\' F\' D F U\' R\' F\' B D R\' F\' U R D L\' D\'','2026-09-12 10:31:10.878869',6,0,84,3950,'R\' R\' L F\' F\' R F D\' D D L\' D L L L\' D D B\' L B L\' D\' D\' R D R\' D\' F\' D\' F D U\' D\' B\' D B U D D\' D\' R\' B R B\' D D\' F\' D\' F D\' F\' D F D F L\' F\' L D D\' D\' F\' U F D\' F\' U\' F D\' D\' F\' U F D\' F\' U\' F D D D\' D\' D D D','smart',1),(134,'3x3','cfop',18963,'L B\' D\' R\' L\' F R\' U R F B\' D U\' B F L\' U\' F\' L F\'','2026-09-12 10:31:51.036353',6,0,90,6052,'L R B R D\' L\' F L R\' D R U R D\' R\' D L D\' L\' L L\' D L D\' L\' D\' R\' B\' L B L\' R D\' L D\' D\' L\' D D L D\' L\' D\' D\' R\' D R D\' R\' D R D\' R\' D R D\' D R F L\' F L F\' L\' F L F\' F\' R\' D\' D\' D D\' L\' D L D\' L\' B\' L\' U L\' L\' U\' L\' U L\' U\' B L','smart',1),(135,'3x3','cfop',20018,'B\' R U\' D B R L D F B\' D\' B U\' L\' B\' F U\' R F U','2026-09-12 10:32:33.029812',6,0,94,5951,'F U B\' F D\' D\' D\' B D\' D\' B\' D\' D R\' R D\' R\' D\' R D\' D D\' B\' D\' D\' B B D B\' D D B D\' D\' B\' B\' D\' B B D\' D\' B\' B D B\' D\' D B\' U B D\' B\' U\' B D\' D L\' R D\' F\' D F\' D\' F\' F\' D F F R\' L D F B\' B\' F U\' F B\' B\' F D\' F B\' L\' L\' B\' F F B\' R\' R\' B\' F D','smart',1),(136,'3x3','cfop',23103,'R\' L F\' B\' U\' F\' D B\' U B\' U D\' R B\' L\' U\' F\' U\' F\' B','2026-09-12 10:33:41.163200',6,0,96,7951,'D\' R R U U F U\' F D\' D\' F\' F D\' D\' F\' D\' F D\' F\' U U U\' U U D F D F\' D L D L\' D D D\' R D\' D\' R\' D B\' D\' B D\' D L\' F L F\' D D\' D\' D L\' D\' L D\' L\' D L D D B D R D\' R\' B\' D\' L D L\' D\' L\' F L F\' D L\' U L D\' L\' U\' L D\' D\' L\' U L D\' L\' U\' L D D','smart',1),(137,'3x3','cfop',22970,'F\' U\' D\' B U B\' F D R\' B D F\' L\' F\' D U\' F\' U L\' R\'','2026-09-12 10:34:26.817621',6,0,94,7001,'U F\' U U L\' L\' F\' R R F B\' D B D D F D\' F\' D D D D\' R\' B R B\' D\' D\' L D\' L\' B D B\' L D\' L\' D\' L D L\' D L D\' L\' L\' F L F\' L L\' D\' L L\' L L\' D\' D\' F L\' F\' L L D\' D\' L\' L\' D\' L L D\' L\' L\' D\' D\' L D L\' U L D\' L\' U\' L D\' D\' L\' U L D\' L\' U\' L D\'','smart',1),(138,'3x3','layer',24991,'L\' U B R\' U\' F\' B\' D\' R\' B\' L F U B L R\' B R\' B\' L\'','2026-09-12 19:03:18.460492',6,0,94,8000,'B\' L U\' D\' D\' B\' L U\' B\' U U U D\' D\' F\' R\' B R B\' F D\' D\' D\' L\' F L F\' D\' L\' D\' L D\' L\' D L D D L L\' L L\' L D\' L\' D\' L D\' D\' L\' D D R\' D\' R D\' L D\' L\' D F\' D\' F D\' D\' B\' D\' L\' D L B F\' F L\' F L B\' U\' F U U L U\' L\' U\' B\' B F\' U U L U\' B F\' D\'','smart',1),(139,'3x3','layer',38989,'D B\' F L\' F\' L\' B\' U\' F B\' D\' R L\' B\' L\' D F D L\' D','2026-09-12 19:13:14.586114',6,0,120,6954,'R\' B U F D L\' D D L U U U D\' R\' D\' R D R D\' R\' D R D\' R\' D\' L D\' L\' L R\' R\' L U\' U\' L R\' L R\' D D D D D\' D R\' B R B\' D\' D\' R D R\' D D F\' D\' F L B\' L\' B L L\' D D D\' D\' D D L D D D\' B D\' D\' B\' D D D\' L\' D\' F\' D F D\' D\' B D B\' D B\' L B L\' B D\' D\' B\' D D\' D\' B\' U B D\' B\' U\' B D\' D\' B\' U B D\' B\' U\' B D','smart',1),(140,'3x3','layer',28020,'F B\' L B\' R F\' U\' D\' B U\' B\' R U D\' B R L\' U\' F R','2026-09-12 19:16:20.945221',6,0,118,8006,'L\' F F L\' R F\' D\' D\' D R\' R D\' R\' D R L D\' D\' L\' L\' D\' L D D R\' D R L B R\' B\' R L\' D\' D D\' D\' L D\' L\' D R\' D\' R D\' D\' L D\' L\' D F\' D\' F D D B D R D\' R\' B\' L D\' D L\' L L\' D\' L D L\' D\' L\' F L F\' L\' R R L\' U\' L\' R R L\' D\' D\' L\' R R L\' U\' L\' R R L\' D\' D\' D D D L\' R R L\' U\' L R\' F\' F\' R L\' U\' L\' R R L\' D','smart',1),(141,'3x3','layer',23040,'F\' R B\' L\' R\' D F U F B U\' D L\' R\' B\' D\' F D B\' F\'','2026-09-12 19:17:08.891894',6,0,98,6950,'R D F\' F\' U\' F\' D\' D\' L\' L\' D\' D\' F D\' F\' D\' U B D B\' D D D\' D\' D\' F D\' F\' D\' B\' D\' B D\' D\' F\' D\' D\' F D F\' D\' F D\' D D\' B R\' F\' R F R B\' D B R F\' R F R\' R\' B\' D D\' D\' F F\' F\' D\' D\' F D\' D\' F\' R F D F\' D\' F\' F F F\' R\' F D\' D F\' R F F\' F\' F F\' R\' F F D\' D\'','smart',1),(142,'3x3','layer',30029,'B\' F R B L\' R\' L D F\' D\' B D\' B\' U R F\' L\' U R U F','2026-09-12 19:18:04.833251',6,0,108,8001,'D B\' L B U\' L U U F F D U B B D D F\' D F D F\' D F B\' D B D D D\' D\' F\' D F D B D\' B\' D B D\' B\' D B D\' B\' D\' D\' D\' R\' D R D D D R F L\' F\' R\' L L\' F L F\' B R R\' R D R\' D\' B\' D\' L\' D\' D L L L\' L D\' L\' L\' L L D L\' L\' D L D\' L\' L L\' F\' D\' F L D L\' F L\' F\' L D\' L D\' D\'','smart',1),(143,'3x3','layer',17041,'D\' U\' F D\' B L F\' L D\' R\' U L R F L B L\' F\' D\' L\'','2026-09-12 19:20:19.217940',6,0,82,5959,'R\' D\' D\' R\' B D\' F F D D\' F D\' D\' F\' D R\' D\' R D L\' D L R D\' D\' R\' D B\' D\' B D\' D\' B D\' D\' B\' D L\' D\' L D D\' L\' F L F\' L D\' L\' D\' D D L D L\' L\' D\' L\' F L D L D\' F\' D\' D\' L D L\' F\' L D L\' D\' L\' F L L D\' L\' D D','smart',1),(144,'3x3','layer',21030,'B F\' D\' R L D\' U\' L R\' U D L\' U\' R\' L\' B R B R\' B\'','2026-09-12 19:22:08.134087',6,0,88,5005,'L R B\' F U\' F U U D D F\' D F U\' D D L D L\' D\' D\' D B\' D\' B D\' B\' D\' B D\' B D\' B\' D D B D\' B\' D D D R\' D R D\' D\' D D\' D\' R\' D R D\' R\' D R D\' R\' D R B D\' F\' D R D R\' D\' F B\' D L\' U L D\' L\' U\' L D\' D\' L\' U L D\' L\' U\' L D','smart',1),(145,'3x3','layer',18961,'L B L\' R D R D R U D\' F D B\' D L U\' D\' L\' D R\'','2026-09-12 19:23:04.797076',6,0,88,5954,'R F B U\' B R D B\' D B F D F\' B D\' B\' D\' D\' F\' D F D\' D\' L D D\' L\' D F D F\' D D B\' D B D\' D B\' D D B D\' D\' B\' D B L D\' L\' D L D\' D\' L\' D L D\' L\' D L D L\' D\' L\' F L L D L\' D\' F\' L\' R L\' R U\' R\' L F\' F\' L\' R U\' R L\' L\' R','smart',1),(146,'3x3','layer',20999,'F\' B\' R U R\' F\' L D\' B F R B\' R\' L\' F\' U\' D\' F B\' D\' B U\' R\' D\' B\'','2026-09-12 19:24:51.388897',6,0,92,6955,'U\' D L\' D\' L\' F D\' D\' B\' B\' U\' D R\' D R L B R\' B\' L\' R D\' D L\' D\' L D\' L D\' L\' D D R\' D\' R D L\' D\' L D\' L D\' L\' D F\' D\' F D\' L\' D\' D\' L D\' B D B\' D D\' D\' D D R R\' R\' B\' R L\' D\' L D R\' B R D\' L\' D\' D\' L D\' D\' L\' F L D L\' D\' L\' F\' L L D\' D\'','smart',1),(147,'3x3','layer',21989,'R U F L\' D\' F\' D B\' L\' F\' D\' F\' L\' F\' L\' U F\' L U F','2026-09-12 19:26:17.418574',6,0,100,5009,'B R D F\' U U R U F\' B F\' B U\' U\' B F\' F\' B U U F\' D\' D\' F D\' D\' F\' D F D D D\' D D\' F D F\' B D B\' D\' F F\' D B\' D\' B F D\' D\' F\' D D F D\' F\' D\' D D B\' D B D\' B\' D B D\' B\' D B D B R F\' R\' B\' R F R\' D\' D\' F\' D\' F D U\' F F D F\' D F D\' F D\' F\' F\' U D\' D\'','smart',1),(148,'3x3','layer',19978,'D R U B L\' U\' L F\' U\' L\' L\' R\' U\' B F U L D F L\' B','2026-09-12 19:26:57.851722',6,0,86,8000,'D F\' R F F U U F F D D D\' D D B D B\' F\' D\' D\' F R F\' R\' F D D D\' D\' D\' R D R\' D B\' D\' B F\' D B B B\' B\' F B D B\' D D L\' F L F\' D L\' D L D\' L\' D\' L R F L\' F\' R\' F L F\' D R L\' L\' R U\' R\' L F\' F\' L\' R U\' R L\' L\' R','smart',1),(149,'3x3','cfop',18030,'B\' F\' R F\' L B\' U R\' D F\' L F\' D U\' L\' F L\' D\' U\' R','2026-09-14 16:03:34.837535',6,0,84,8003,'L\' R F D\' L L L B\' L\' U D\' L D\' D D L\' L\' D\' L D\' D\' L D\' D\' L\' D R D R\' R\' D D R D\' F D F\' D D D D\' D\' L\' F L F\' L D\' L\' D D\' D\' L D\' D\' L\' L\' F L F\' D\' D\' R L\' F L F\' R\' L D L\' F\' L D L\' D\' L\' F L L D\' L\' D\' D\'','smart',1),(150,'3x3','cfop',30001,'R B F\' R\' B\' D\' B D\' B L\' D\' B R\' B R\' B\' D\' L\' D\' R','2026-09-14 16:04:33.500894',6,0,110,5961,'R\' B\' U\' B R\' R F\' R\' U\' D D B\' D\' B D\' R D R\' D D\' R\' D D R D\' D\' L D L\' D D R\' D R L\' L B D B\' L L\' F F\' L L B D\' B\' B R F\' R\' F B\' D\' F\' D F D\' F\' D F D\' L B\' L\' B D D D\' D D F\' D D F D\' D\' F\' D\' F R D\' L\' D F D F\' D\' L R\' D D\' D\' B\' U B D\' B\' U\' B D\' D\' B\' U B D\' B\' U\' B','smart',1),(151,'3x3','cfop',24000,'R L\' B\' L L R\' B\' F\' L\' U B U R\' D B\' R B\' U\' D\' L F','2026-09-14 16:05:21.592697',6,0,98,6001,'U R\' L D F\' B B B U B\' U\' B U D\' D F\' D\' F B D\' D\' B\' D D B D\' B\' F\' D F D D R\' R R\' D R D\' D\' R\' D R R D R\' D R D\' R\' D D\' D L D\' D\' L\' D\' D\' L D L\' D B D R D\' R\' B\' D\' L D L\' D\' L\' F L F\' D\' L\' R L\' R R\' L R L\' U R\' L F\' F\' L\' R U L\' R L\' R','smart',1),(152,'3x3','cfop',19020,'R\' F\' D R F\' L\' L\' F\' D\' U\' R B\' L\' R\' B U R\' F B U\' D','2026-09-14 16:06:01.611855',6,0,96,6956,'R\' L B\' L B B\' U\' B D B\' D\' F\' D F F\' F D\' F\' D F D\' F\' D F D\' D\' B D\' D\' B\' D D B D\' B\' D\' D\' R D\' R\' D D\' D\' L\' F\' R F R\' L D D\' R\' B R B\' R D R\' D\' D\' L B R\' B\' L\' R D R D\' R\' D\' R D R\' D R D R\' B\' R D R\' D\' R\' B R R D\' R\' D D R D\' R\' D\' D\'','smart',1),(153,'3x3','cfop',20969,'B F\' U\' L\' B\' L R F L B\' D\' U U L D\' F U R B\' U F\'','2026-09-14 16:06:39.645545',6,0,88,4002,'L B\' R\' U B\' D D\' D\' B D\' B\' R D R\' F L\' F\' D D\' D\' L D\' L\' D\' D\' F D F\' D B D\' B\' D B D\' B\' D L\' F L F\' D\' B D\' D\' B\' D\' B D B\' D\' D D B D\' D\' B\' B\' L B L\' D\' D\' D D B D\' D\' B\' D\' B\' D B D\' B\' R\' B\' U B\' B\' U\' B\' U B\' U\' R B D\'','smart',1),(154,'3x3','cfop',18991,'D\' U\' F\' U\' F B R\' B\' U\' D F\' D R D\' R F R U\' D L\'','2026-09-14 16:07:15.630084',6,0,90,5008,'U U R F U U D\' D\' D\' L\' D L D\' L\' D\' L U U\' D\' D\' U U D L D\' L\' U\' D L D\' L\' U\' D\' D D F\' D F D\' F\' D\' F R\' B R B\' R\' D\' D\' R R D R\' R\' D R L B R\' B\' L R\' R\' L F R F\' R\' F\' R\' L D D\' R\' L L R\' U\' L\' R B\' B\' L R\' U\' R\' L L R\' D\'','smart',1),(155,'3x3','cfop',24989,'U F L\' F\' D\' D\' B\' U\' F D F D U\' L\' F B\' R\' B L U\' B\'','2026-09-14 16:08:16.947329',6,0,98,10960,'U U R\' U U R\' R D\' R R U R U\' U U D D L\' D D L D\' D\' R D R\' D D B D B\' U\' L\' F L F\' U D\' D\' D\' B D\' B\' D D\' D\' B D B\' D\' R\' D\' R D\' D\' B D B\' D L\' D\' L D D\' B D R D\' R\' B\' D L L\' F L D L\' D\' F\' D\' F L D\' L\' D\' L D L\' F\' L D L\' D\' L\' F L F\' D','smart',1),(156,'3x3','cfop',23969,'D\' R\' U\' L\' U\' F\' D B L\' F\' D R U L\' F\' R\' F\' D R\' D\'','2026-09-14 16:08:58.650664',6,0,102,5001,'D R F\' B\' B\' U U D D B\' D B D D\' F D F\' D\' R D R\' D D L\' D\' L D\' L D\' D D L\' D D F\' R F R\' D D\' L\' D\' D\' L D L\' D\' D\' L D\' B D B\' D D D\' L D L\' D F\' D\' F D D\' F L\' F\' F\' R F F L F\' F\' R\' F D\' D\' F\' F D\' F\' F\' R R F D\' D\' F D\' D\' F\' R F D F\' D\' F\' R F F','smart',1),(157,'3x3','cfop',14970,'R\' L U B F L\' R D\' L B U\' B R B R D F L F B','2026-09-14 16:09:34.698572',6,0,74,4964,'U\' F B\' U\' F D\' D\' L D\' D\' L\' L\' D\' L D D\' L D L\' D F\' D\' F D B\' D B D\' R D R\' D\' D\' F D\' F\' D D F D\' F\' D F D F\' D F D\' F\' D\' F\' R F R\' D D\' F\' D\' D\' F D\' D\' F\' R F D F\' D\' F\' R\' F F D\' D\'','smart',1),(158,'3x3','cfop',20969,'L B\' L U R U D\' F U F D\' F U F\' D\' U L\' D\' U F\'','2026-09-14 16:10:26.686330',6,0,94,5952,'B U\' L U\' L B B D D\' B D B\' D D D\' D\' F\' R\' B R F B\' D D\' D\' B D B\' D D\' D D\' D R\' D R D\' D\' L D L\' D D D\' D L\' U L D\' L\' U\' L D\' D\' D D L D\' D\' L\' L\' F L F\' D\' D\' D D L D\' D\' L\' D\' D\' L\' F L B\' U\' F U U L U\' L\' U\' F\' U U L U\' B F\' D\'','smart',1),(159,'3x3','cfop',17009,'B\' F\' D\' F D\' U\' R\' U\' L\' F\' D\' F\' B U R\' L\' U L\' R\' D','2026-09-14 16:11:05.061457',6,0,76,7959,'U L B\' L\' L\' U U\' U L L D D\' L L\' D\' B\' D\' B D D\' L\' D L D R\' D\' R D\' D L\' D L F L\' F\' L D\' L\' D\' D\' L D L\' D\' L D\' B D\' F\' D R D R\' D\' B\' F D\' D\' L D L\' U D\' L\' L\' D\' L D\' L\' D L\' D L L U\' D\'','smart',1),(160,'3x3','cfop',24960,'B\' F\' U\' F\' B U L\' D\' F\' R\' F\' R U R L U R D\' R\' F B\' B\'','2026-09-14 16:11:58.729945',6,0,92,7007,'R\' F D R R B U\' L U L U U D L\' F L F\' D D\' L\' D\' L D\' R\' D R D\' D R D\' R\' D D L\' D L D R\' D\' R D D\' D\' L\' D\' L D\' L\' D L D R\' R D\' R D R\' D\' R\' B R B\' D\' R\' R B R\' B\' L B R B\' L\' D R\' L R\' L U L\' R B\' B\' L R\' U R\' L L R\' D\' D\'','smart',1),(161,'3x3','cfop',32010,'D U\' R U R\' L U\' D\' F B\' R\' B\' D\' U\' F B U\' R\' F R\'','2026-09-14 16:12:48.766254',6,0,126,5001,'D\' B R\' D\' L R F\' R\' F D D D\' D\' F\' D F D\' D\' R D R\' D B\' D\' B D\' D D D D B D B\' D\' L D L\' R L\' L\' R U\' U\' R L\' L\' R L\' F\' L D\' D L B\' L\' R D R\' D\' R D\' R\' D D\' D\' L\' D\' L D\' D\' D D\' R D R\' D B\' D\' B D D\' D\' L B R\' B\' L\' B R D R D\' R\' B\' B R\' B\' R D R D\' R\' D\' L R\' L R\' U L\' R B\' B\' R\' L L R\' L\' R U L R\' R\' L D\' D\' D\'','smart',1),(162,'3x3','cfop',20008,'F\' D\' B D L F\' B\' U R F L\' R B D D R\' U\' F\' D F L','2026-09-14 16:13:31.791658',6,0,88,9002,'U D\' F F U F U\' D D B\' D B D\' F\' D F D\' D F\' D\' D\' F F D F\' D D\' R D R\' D D R D\' R\' D\' D\' D\' L D\' L\' L D\' D\' L\' D D D\' F\' D\' F D\' F B\' D\' L\' D L\' D\' L\' D D\' L\' D L L B F\' R R D R\' D R\' D\' R D\' R R D\' U R\' D R U\' D\' D D','smart',1),(163,'3x3','cfop',21962,'L U B\' R\' B D L F\' D\' F\' D U R\' B D U\' L\' R\' F\' B\'','2026-09-14 16:15:55.324165',6,0,106,5001,'F\' D\' R R U D B\' D B F D F\' D D F D\' F\' D D D L D\' L\' R D\' D\' R\' D D B\' L F B F\' L\' R D R\' R\' R D D D\' D\' D B\' D\' D\' B D\' D\' D\' L D L\' D\' D\' R D\' D\' R\' D B\' D\' B D D\' D\' R D\' D\' R\' R\' B R B\' D\' D\' D D R D\' D\' R\' D\' D\' D R D R\' B\' R D R\' D\' R\' R R\' B R R D\' R\' D D\' D\'','smart',1),(164,'3x3','cfop',18032,'R B\' U D\' R F\' U D\' R\' L U\' F\' L\' F B\' R\' F B\' R U\'','2026-09-14 16:16:34.880654',6,0,84,8002,'R U L\' B R U U U\' D B\' D\' D D B D\' D\' R F\' R\' F D B\' D B D D R D R\' D\' D\' D\' D D\' F L B\' L\' B F\' D\' D\' D\' L D L\' D F\' D\' F D\' D\' D\' B\' L\' F L\' F\' L\' L\' B D\' D F\' F\' R R F D\' D\' F D\' D\' F\' R F D F\' D\' F\' R F F D\'','smart',1),(165,'3x3','cfop',27927,'D R\' D U B\' D L B\' D F L\' B F R F U L B\' L\' D','2026-09-14 16:34:17.119844',6,0,84,8101,'L B\' U F U\' F L\' F\' L L\' U U D D R\' D R U U D D\' L\' D L D D\' D L\' F L F\' D\' D\' D F D F\' D\' D\' D L D\' L\' D\' D\' R R\' R D\' R\' B R\' B\' R D B R\' B\' R D R D\' R\' D\' D\' D R\' U R D R\' U\' R D\' D\' R\' U R D R\' U\' R D\' D\'','smart',1),(166,'3x3','cfop',16950,'L\' R\' U\' L\' B\' F R F D\' F\' D\' F B\' U R U\' D F\' U\' R\'','2026-09-14 16:46:17.187894',6,0,80,7008,'B\' B\' L\' F R\' R\' D\' L L D\' D\' F\' D D F D\' B\' D\' B F\' D F D B D B\' D D R\' D R D\' D\' R\' D R D L D\' L\' D L D\' L\' D L D\' L\' D D\' R F L\' F L F\' F\' R\' L\' R L\' R U\' L\' R L\' R D\' D\' L\' R R L\' U\' L\' R L\' R D\' D\'','smart',1),(167,'3x3','cfop',22101,'R\' F2 U D\' B D2 F D B U D2 F\' D2 L\' B2 L D\' F2 D\' L\' D\'','2026-09-14 16:52:54.118128',6,0,NULL,NULL,NULL,'manual',NULL),(168,'3x3','layer',20871,'L\' U2 D L2 R L D L R D2 U2 B\' L F2 L2 F R\' F\' B\' F D2','2026-09-14 23:05:26.648505',6,0,NULL,NULL,NULL,'manual',NULL),(169,'3x3','cfop',17010,'R\' L F R\' D B D R\' U L\' F\' U D R\' F\' B\' U\' B\' U L\'','2026-09-14 23:08:25.235575',6,0,72,6900,'R F U\' F D D\' R\' D D R D\' F L\' F\' L D D\' D D B D\' B\' U F D F\' U\' D F\' U\' F D\' F\' U F D D\' D\' F L\' F\' F\' R F F L F\' F\' R\' F D\' F\' D\' F\' U\' F D\' F\' U F D F\' U\' F D F\' U F D\' D F D\'','smart',1),(170,'3x3','cfop',26069,'L D R\' U\' B\' R\' L B D\' F D\' U\' B\' R L U D\' L\' L\' D R\' U\'','2026-09-14 23:19:06.984128',6,0,98,8952,'D\' B L R\' F F B U U U\' D\' U D B R\' B\' R U\' D\' F\' D\' F D\' B D\' B\' D D\' D\' B D\' D\' B\' D L\' D\' L D\' D R\' D R D\' D\' F L\' F\' L D\' R\' D R D R\' D R D\' R\' D R D D B D R D\' R\' B\' L D\' D L\' D\' L D L\' D\' L\' F L F\' D R L\' L\' R U L R\' F\' F\' R L\' U L\' R L\' R','smart',1),(171,'3x3','cfop',35039,'D\' U F\' U L L D B\' D U R L\' D\' R\' L F\' L\' R D\' B\' F\'','2026-09-14 23:20:17.844668',6,0,110,6955,'B L\' B\' L L U D D\' B\' F F B\' U\' U\' B\' F F B\' D\' D\' D D\' B D\' B\' F D\' F\' D D\' D\' B B\' B\' D\' B B\' D\' B D L L\' F\' D F D\' B\' D\' D\' B D\' R D R\' D D D D\' D\' D\' D D L B B\' L\' D\' D\' L\' D D L D\' L\' D L D\' L\' D\' L D\' L\' D\' D\' L F L D L\' D\' F\' D\' D\' L\' D L D\' L\' B\' L\' U L\' L\' U\' L\' U L\' U\' B L','smart',1),(172,'3x3','cfop',24960,'U R\' F\' U L F\' L\' R D\' F D U\' L B\' U\' F\' D R\' L\' L\' F\'','2026-09-14 23:21:24.820585',6,0,76,17001,'D U\' B R\' R\' U\' D R F D\' D\' F\' U\' D\' D D F D\' F\' D\' B\' D\' B D\' D\' D L\' D\' L D\' D\' R D\' R\' D\' L D L\' D\' D D D R\' U\' R D\' R\' U R F\' D\' R\' D R F D\' D\' R D R\' B\' R D\' D\' R\' D\' D\' R\' B R D R D\' D\' R\' D','smart',1),(173,'3x3','cfop',29018,'L\' D B\' L B R U D\' B\' F R D F\' L F R D\' F\' D\' L U','2026-09-15 15:10:57.990082',6,0,112,5951,'U F\' R D\' D\' R R D D\' U R R R R\' L\' U\' L U D D D\' L\' L D L\' D L R D R\' D D R\' D R L D L\' D D F\' R F R\' D\' L L\' L\' D\' L D D L\' U\' L D\' L\' U L D\' L D L\' D\' L\' F L F\' D L\' R R L\' U\' U\' L\' R R L\' D\' D\' L\' R L\' R U\' U\' L\' R R L\' D\' D\' L\' R R L\' U\' L R\' F\' F\' R L\' U\' L\' R R L\' D\' D\' D\'','smart',1),(174,'3x3','cfop',19144,'B F L\' U B\' F\' D R\' F D F D B U B\' L\' F\' L F L','2026-09-15 15:12:02.114583',6,0,90,9901,'F D\' L L U U F F F L\' F\' D D L\' L L D\' D\' L\' D\' R D\' R\' D L D\' D\' L\' D D R\' D\' R D L\' U\' L D\' L\' U L D L\' L D\' B D B\' D D\' D\' L\' L L D\' D\' L\' L\' F L F\' D\' D\' R L\' F L F\' R\' D\' D\' D\' L\' D\' D\' L D\' D\' L\' F L D L\' D\' L\' F\' B\' B L L','smart',1),(175,'3x3','cfop',24033,'D F\' U\' D\' R\' B\' L\' U\' R F U D R B F\' R F D\' B L L','2026-09-15 15:12:52.047082',6,0,94,8951,'D B L R\' U\' R\' U B D B R\' D\' D\' R U\' R\' D\' D\' R D\' D\' L D L\' D D\' D R D\' D\' R\' D R D\' R\' D D D\' D D\' R\' D R L\' D D\' L D F D F\' D\' L\' D L D\' B R\' B\' R D R D\' R\' R D R\' D R D\' R\' D R D\' D\' R\' R\' D\' D\' R D\' D\' R\' B R D R\' D\' R\' B\' R R D\' D\'','smart',1),(176,'3x3','cfop',25019,'L R B\' D\' U F R U F R L D L F U D B\' U L F\'','2026-09-15 15:13:39.099637',6,0,108,8951,'R U U F R U\' B D D B\' L B U U U\' B\' D\' B D\' B D B\' D D B D\' B\' D F F\' B\' D B D F D F\' D\' D\' R\' D\' R D\' F\' D F B D\' D\' B\' B\' D\' B B D\' B\' D\' D\' F\' D F D\' F\' D F D\' F\' D F D D\' B D B\' D\' B D\' B\' L\' D\' L B D B\' D\' D\' D D\' L B D\' B\' D\' B D B\' B B\' L\' B D B\' D\' B\' L B L\' D','smart',1),(177,'3x3','cfop',26009,'D\' L B B\' R\' L\' D U R\' F L\' F F U\' F D R F D\' U L B\' L\' D U','2026-09-15 15:15:07.809534',6,0,94,10054,'B B B B\' F F L\' F\' U\' U D R\' D L\' D\' L R\' D R R\' D\' R U D B\' D B D F\' D F D D L\' D\' L D R\' R D\' F D F\' D L\' D\' D\' L L D L\' L\' D L L D L\' D D R D\' R\' D\' D\' L D L\' F L\' F\' R F L F\' R\' D\' D\' D L\' U L D L\' U\' L D\' D\' L\' U L D L\' U\' L','smart',1),(178,'3x3','cfop',19978,'D L R\' B U\' R\' B L U\' R\' L\' D B F\' D U\' B\' D\' L\' U\'','2026-09-15 15:15:50.075083',6,0,82,6950,'B\' R R D\' L\' F U D\' R\' D\' R D\' B\' D\' B D R\' D R L D L\' R\' B\' L B L\' R D\' D\' D L D\' L\' D L D\' L\' D F\' R F R\' D\' D L D\' L\' D\' D\' B\' D\' L\' D L B D L\' F L B\' U\' F U U L U\' U\' U L\' U\' U U\' F\' U U L U\' B F\' D\' D\'','smart',1),(179,'3x3','cfop',28081,'F\' B R D B F R\' B\' F\' L U L\' R F D\' B D L\' R\' F','2026-09-15 15:16:39.568438',6,0,96,5850,'F\' R\' L U\' L U L D\' L\' D D\' D D F\' D\' F F\' D D F B R F\' R\' B\' F D F\' D D F D D B D B\' D\' D\' D\' R D\' D\' R\' L L L\' D\' L\' D\' R D\' R\' D R D\' R\' D R\' D\' D R D\' R D R\' R\' D\' R\' B R R R\' D R D\' B\' D\' D L\' L D L\' D\' L B L\' D\' L D L B\' L\' L\' D L D','smart',1),(180,'3x3','cfop',17877,'L\' B\' R\' L B R L F\' B R U L R\' D R\' D\' R F\' U L\'','2026-09-15 15:17:27.126755',6,0,82,9153,'F\' U\' F U\' F D D D B\' D B B D\' B\' D\' D\' F D\' D\' F\' D\' D\' L D L\' D F D\' D\' F\' D R\' B R B\' D F D\' D\' F\' D D F D\' F\' D\' L R\' D\' B\' D B\' D\' B\' B\' D B B L\' R D D\' F\' F\' R R F D\' D\' F D\' D\' F\' R F D F\' D\' F\' R F F','smart',1),(181,'3x3','cfop',18030,'B\' D R\' U D\' F L R B\' L F\' D\' F\' D\' R\' F D R\' D\' F\' L','2026-09-20 12:22:06.178919',6,0,88,6951,'U U F\' U\' B\' D\' R D\' R\' D B\' D\' B D\' D\' B D B\' D B D B\' D B R F\' R\' F B\' D D\' B D\' B\' D\' F\' D\' F D B D\' B\' D D L\' D\' L D\' L D L\' D\' L\' F L L D L\' D\' F\' D R L\' L\' R U\' L\' R L\' R D\' R L\' F\' F\' L\' R R L\' B\' B\' L\' R R L\' L R\' D','smart',1),(182,'3x3','cfop',22045,'U\' F D L U\' R\' F\' L\' D\' B L B\' R\' D\' F L U L D\' U\'','2026-09-20 12:22:53.072525',6,0,84,8010,'F\' L\' U U D L B\' U U D F\' D F B R F\' R\' F B\' D\' D D D\' B D\' D\' B\' D D B D\' B\' D B\' B D\' R D R\' D D D\' F\' D F D D B D B\' D B D\' D\' B\' L B D B\' D\' L\' D D\' D\' B\' B B\' D B D\' B\' R\' B\' U B\' B\' U\' B\' U B\' U\' R B D\'','smart',1),(183,'3x3','cfop',23908,'D\' L\' R\' U\' L D\' U L B\' U B F D U\' B\' U\' D F\' B L','2026-09-20 12:25:18.093368',6,0,96,6058,'U R\' U D\' D\' R\' B U\' D D D L\' D L D\' D\' B R\' B\' R D F D F\' D D F\' D D F D\' D\' F\' D F D\' D\' B D\' D\' B\' D\' B D B\' D F D F\' D F D\' F\' D D D\' D D\' D\' L\' R D F D\' F D F\' F\' F F\' D\' F F R\' L D\' D\' D B B D B\' D B\' D\' B D\' B B D\' U B\' D B U\' D','smart',1),(184,'3x3','cfop',26999,'F L R U\' R\' D F D\' U\' R B F\' U\' D B\' D L\' U F U','2026-09-20 12:26:10.140377',6,0,106,5961,'R U\' L F B D\' D D L\' D L D R D R\' D D R\' D R D D F\' B D\' D B\' F F\' D\' F L\' D L D L\' D L D\' D L\' D D L D\' D\' L\' D L D D D\' R\' D\' D R D D R F D\' D R\' D D F D\' F\' D\' R F\' R\' D\' D\' D\' D\' R\' B\' L B\' L\' B L B\' L\' B\' B\' R D\' L D L\' D\' L\' F L L D\' L\' D\' L D L\' F\' D D','smart',1),(185,'3x3','cfop',20999,'U\' D\' R\' B\' R\' L F L U\' L\' B\' U\' F U\' D R\' L B D\' B','2026-09-20 12:26:52.019180',6,0,86,5951,'F U U L U U L\' U U D D\' L\' F L F\' D B\' D B D\' D\' F\' R\' B R B\' F F D F\' D\' B D\' B\' L B\' L\' B D\' D D\' D R\' D R D\' R\' D\' R D D\' F D L D\' L\' F\' D\' R D R\' D\' R\' B R B\' D D\' R\' D R D\' R\' F\' R\' U R\' R\' U\' R\' U R\' U\' F R D\'','smart',1),(186,'3x3','cfop',25052,'U\' R D F\' B\' U R D R\' B\' L\' D D L D\' U\' B\' L R\' B\' R\'','2026-09-21 14:07:11.302824',6,0,98,5956,'B U\' B\' D\' B\' L R\' D\' B D\' D\' B\' D D R D R\' D D\' D\' L D L\' D D\' D\' L\' D\' D\' L L D L\' D D D R\' D R D R\' D\' R D D R\' D\' R D D\' D\' L\' L D D\' D\' B D B\' D B D\' B\' D F L B\' L\' B\' B B F\' D B D\' B\' D\' B\' B\' L L B D\' D\' B D\' D\' B\' L B D B\' D\' B\' L B B D','smart',1),(187,'3x3','cfop',28051,'D L\' B\' R U F\' L R F L\' U\' D R L\' L\' U\' F\' L\' F D\' L','2026-09-21 23:02:59.777909',6,0,93,8958,'R\' R\' F\' R\' R U R\' D B B U U U D D\' R\' D R D\' D\' D L D\' L\' D L D\' L\' D D L\' D L D D\' F\' F D\' L D L\' D\' R R\' R\' D\' R D\' R\' D R D D R D\' R\' D\' R D\' R\' D D L\' D\' L B R\' B\' R D\' R D R\' D\' R D R\' D\' D\' R\' D\' B R\' B\' R B R\' B\' R D R D D','smart',1),(188,'3x3','cfop',30000,'F\' R\' F D\' U L U\' L\' F D F R\' L D\' F U\' L\' D\' R D\'','2026-09-21 23:05:20.839359',6,0,102,13001,'L U D\' D R R F\' R\' D\' D R D\' R\' D R\' D\' R R D R\' D\' F\' F D D B\' D\' B D D\' B D B\' D D L\' F L F\' D\' D D\' D\' F F\' D\' D B D\' D B\' D\' F F\' D D D\' B D\' B\' F L\' B\' L B L F\' D D\' B\' D\' B D\' B\' D B D B R\' B\' R D\' D\' D\' D B\' U B D B\' U\' B D\' D\' B\' U B D B\' U\' B D\'','smart',1),(189,'3x3','cfop',26018,'D\' F D B\' L B R\' L\' B U\' L\' L\' D\' R F\' L B D B\' R\' D U R B\'','2026-09-21 23:06:54.078481',6,0,110,7000,'U D\' U B\' U U U\' L U D F\' D D F D D L\' D\' L L D L\' D D R D\' R\' D\' D D R\' D\' R D\' L L\' D D\' L D\' D\' L\' D D L D\' L\' D\' D\' D\' B B\' D\' B D B\' D\' B D B\' D\' D\' D\' B D L U U\' L\' B\' D\' B\' B D B D\' B\' B D B\' D\' D B\' D\' B\' L B D B D\' L\' D D\' D\' B\' D\' D\' B D\' D\' B\' L B D B\' D\' B\' L\' B B','smart',1),(190,'3x3','cfop',33981,'R\' F D\' R U B R L B F R\' F B D R\' R\' D\' L R U F D\'','2026-09-21 23:09:38.467482',6,0,120,32000,'D B\' U B U B D\' B\' U\' R\' D D R R\' R D D R\' D\' R D\' D\' D\' F F R\' D D R D L D\' L\' D B\' D B D F D F\' D F\' R R F D B\' L\' F L L\' F\' L F F\' B D D F D\' F\' D\' D\' B D B\' B D\' B\' D\' R D R\' D D D\' B D\' B\' D B D B\' D D\' D\' B\' D\' L B\' L\' B L B\' L\' B D B D\' D F\' F F\' D\' F B\' B L F\' D\' F D F L\' F\' F\' D F D','smart',1),(191,'3x3','cfop',31970,'F\' B\' D\' B\' L F U R\' U\' L F\' U F R\' U\' F R\' L F\' R','2026-09-21 23:10:42.951385',6,0,120,11952,'L D\' U\' F L\' D\' F F U U F F D\' D D D B\' D\' B D\' D\' F D F\' D D D D L D\' L\' R\' D\' D\' R D\' D\' L D L\' D\' D\' R\' D R D D L\' D L D L\' D D D L D\' D\' L\' L B R\' B\' R D L\' D L D\' D\' B D B\' D\' D F D L D\' L\' F\' D\' D D L B R\' B\' R\' U U\' R L\' B R B\' F L D L\' D\' F\' D D\' R\' D\' D\' R D\' D\' R\' B R D R\' D\' R\' B\' R R','smart',1),(192,'3x3','cfop',23010,'U B L U L B F R\' B R B F\' L D\' U\' F\' B\' U B\' F','2026-09-26 14:00:55.273827',6,0,89,8958,'R\' U L F\' R\' B R U\' R\' B R B\' U D\' R\' D R D F L\' F\' L D\' L D L\' D\' L D L\' D R\' D R B D B\' D2 R\' D R D\' R\' D R F\' R F R\' F\' D2 F2 D F2 D F D2 D\' F\' D\' F D\' F\' D F D F L\' F\' L D R F D\' F\' D\' F D F\' R\' F D F\' D\' F\' R F R\' D','smart',1),(193,'3x3','cfop',22980,'L\' R\' B F\' U\' B U D\' U B\' D U R\' D\' F F U R D F R\' D','2026-09-26 14:02:18.930697',6,0,81,5960,'U F\' R F\' U B F D2 F\' U D\' F D F\' D B D2 B\' D D2 R\' D\' R D\' F\' D F D D\' F\' D D\' F D2 L\' D\' L R D2 R\' D R R\' D R D\' R\' L\' L2 D2 L2 D\' L2 D\' L\' D\' D2 L B L\' R D R\' D\' L B\' L\' D\' L R2 L U L\' R B2 R\' L U L R2 L','smart',1),(194,'3x3','cfop',25050,'F\' L B\' R L B D R B L\' R F\' U L R\' U\' L\' B\' F\' U\' R\' B','2026-09-26 14:03:16.244746',6,0,79,13950,'F\' R\' B D F2 F D\' F\' U U2 D2 B\' D B D R F\' R\' D2 R\' D2 R D2 D F D F\' D\' F\' D\' F B D2 B\' D2 B D\' B\' D2 D D2 D L D L\' D2 L D\' L\' D\' D2 B D R D2 R\' D\' R D2 R\' D\' B\' D D2 D R\' D\' R F R\' D\' R D R F\' R2 D R D2','smart',1),(195,'3x3','cfop',21990,'D\' L F\' D U\' R\' D L\' F\' D U L B R F\' D\' L D L U\' U\'','2026-09-26 14:04:21.937559',6,0,75,7952,'R\' U L\' U2 L\' U2 L D2 L\' U\' F D F\' D\' L\' D L D\' B D B\' D\' D2 F\' D F D2 B\' D B D2 R D R\' D2 L D2 L\' D\' L D L\' D D2 D2 R\' B\' R L\' D\' L D R\' B R D\' L\' L D\' L2 F2 L D2 L D2 L\' F L D L\' D\' L\' F L2 D\'','smart',1),(196,'3x3','cfop',26998,'L\' U R F\' U\' R\' B D\' B\' D F\' R D L U D\' L\' L\' R D\' B\'','2026-09-26 14:05:47.601051',6,0,86,5953,'R L F\' U2 F\' L D D\' D2 L D\' L\' R\' D2 R D2 U2 D2 R D R\' D2 D F\' D F B R F\' R\' F B\' D F\' D2 F D2 B D B\' D D2 D2 F\' R\' D2 D2 R F D L D2 L\' D L D\' L\' D D\' L D L2 D\' L\' F L D L D\' F\' D L D L\' F\' L D L\' D\' L\' F L2 D\' L\' D\' D','smart',1),(199,'3x3','cfop',22981,'B\' U\' F\' L D\' F B\' U\' D L\' F U F D\' R L\' F\' D R D','2026-09-26 15:19:41.654296',6,0,69,12955,'F2 U B\' D\' U2 B\' L U2 D F\' D2 F B R F\' R\' F B\' D\' D2 F\' D\' F D\' B D B2 D\' B D2 D\' F L\' B\' L B L F\' D2 B D B\' D\' B D\' B\' L\' D\' L B D B\' D\' B D B\' L\' B D2 B\' D2 B\' L B D B D2 B\' D','smart',1),(200,'3x3','cfop',27091,'L\' U\' R U D\' R\' D L D F D R\' U\' B R L\' B U\' L\' R\'','2026-09-26 15:20:40.542477',6,0,80,10951,'D\' R F\' D\' U R\' B R U D2 R\' B R B\' D\' B D B\' D\' U\' D R D\' R\' U D\' R D R\' D R D\' R\' D\' F\' D\' F D\' F\' D F D F\' D\' F D\' D L\' R D F D\' F D F\' D\' D F\' D\' F2 R\' L D\' B\' D B D\' B\' R\' B\' U B2 U\' B\' U B\' U\' R B D2','smart',1),(201,'3x3','cfop',23999,'D L\' D L R\' B F\' D\' U\' B\' U D\' R\' L\' D\' F U\' D\' F\' L\'','2026-09-26 15:23:45.225505',6,0,84,9958,'F\' U L\' F2 R U2 D F\' D\' F D\' F D F\' B D\' B\' D2 F D\' F\' D D\' L D L\' B\' D B D\' F D2 F\' D\' F D F\' F D\' F\' D2 B\' D2 B D2 R F\' R\' F D\' D2 R D R\' D R D\' R\' D2 F D L D\' L\' F\' D2 B R D\' R\' D\' R D R\' B\' R D R\' D\' R\' B R B\' D\'','smart',1),(202,'3x3','cfop',19020,'R B U R\' D F\' B\' L B\' F R F\' R U\' B L R\' U\' R F','2026-09-26 15:25:59.249168',6,0,68,11954,'F2 B\' R\' D\' B2 U2 D\' B R F\' R\' B\' F B\' D B D2 R D R\' D\' F\' D2 F D2 D\' B\' D B D L\' D\' L D\' L\' F L F\' L D\' L\' F L\' F\' L D L D\' L\' D\' D L2 D L2 L D L\' D\' L D\' L2 D\' U L\' D L U\' D2','smart',1),(203,'3x3','cfop',25050,'L R\' D R\' B R U\' D R\' U D L B D B\' D F\' L B\' L\'','2026-09-26 15:26:52.573784',6,0,73,7005,'B L F R2 U R\' U D\' U F D\' F\' U\' D\' D R\' D\' R D\' L D L2 D\' L D\' D R\' D R D2 R\' D R D2 D\' L D\' L\' D2 L D\' L\' D2 R\' B\' R L\' D\' L D R\' B R D R L2 R U\' L\' R L\' R D\' R L\' F2 L\' R2 L\' B2 L\' R D2','smart',1),(204,'3x3','cfop',28950,'F R\' U\' L\' U\' L D L B F\' F L U\' F R\' B\' U F U\' F\' R','2026-09-26 15:30:56.019331',6,0,74,7958,'D B\' L B2 R\' U D\' F\' U2 U F\' D\' F D\' F D\' F2 D\' F D\' D2 B D\' B2 D B L\' D L2 D\' L\' D\' D2 F D F\' D2 L\' D\' L D2 L\' D L D\' D2 R\' D\' R D\' R\' D R D R F\' R\' F D2 R\' U R D R\' U\' R D2 R\' U R D R\' U\' R','smart',1),(205,'3x3','cfop',29912,'D\' L\' F R U D R\' F\' U\' L\' B L F\' R\' L\' D L\' F D\' B\' F','2026-09-26 15:36:22.318299',6,0,94,8955,'L2 U2 L\' D F2 D\' D B\' D B D2 B\' D B R D R\' U\' R D\' R\' F U F\' U\' F U F D F\' U\' D F\' D F D\' L D L\' D\' D F D\' F\' D F D\' F\' D F D\' F\' L\' D L B\' L B L\' D D2 D\' R D2 R2 B R B\' D2 L R\' B R B\' L\' D L R2 L U\' L R2 L D\' L R\' B2 R\' L2 R\' F2 R\' L D2','smart',1),(207,'3x3','cfop',27000,'B U\' D\' B R L D\' B U R B\' U D\' R B R\' D\' R\' U\' L\'','2026-09-26 15:53:29.904448',6,0,95,8002,'R2 D D\' F D F L\' D D\' L D L\' L D\' L\' D\' B D B\' D2 R\' D R L D2 L\' D F\' D\' F D\' F D\' F\' D2 B\' D\' B R D R\' R2 D\' R\' D2 L R\' B2 R L\' D\' B R2 B\' D\' F D F\' D R\' D\' R D F D L D\' L\' F\' D\' R D R\' D\' R\' B R B\' D R D R\' B\' R D2 R\' D2 R\' B R D R D2 R\' D','smart',1),(208,'3x3','cfop',24963,'D\' U L\' D\' U B\' R L U L U\' L D U\' R D B\' L R\' B\'','2026-09-26 15:54:18.855373',6,0,70,11007,'D\' F R\' B L\' U B\' U\' L D\' L\' D\' R D\' R\' D2 B\' D\' B D2 D\' B D B\' D2 R\' R D2 L D L\' R\' D R D D\' F L D2 L\' F\' F L L\' L D L\' D\' L D L\' D\' F\' D\' D L\' U L D\' L\' U\' L D2 L\' U L D\' L\' U\' L','smart',1),(209,'3x3','cfop',24090,'B U\' B D\' R\' F U F\' U R L\' D\' R\' F L\' D R F\' R\' F\'','2026-09-26 15:55:06.980661',6,0,73,7954,'D\' F L\' B\' U2 L U2 D\' U B D B\' U\' U L B\' L\' B U\' R\' D2 R D R\' D\' R D2 R D\' R\' L\' D2 L2 D L2 D L D\' D2 L B R\' B\' R L\' D2 L D2 L2 F L F\' L D2 L\' D2 D L2 D L\' D L\' D\' L D\' L2 D\' U L\' D L U\' D','smart',1),(210,'3x3','cfop',30990,'F\' L F\' R U\' L B D\' B\' D\' R\' D\' L\' R\' F D U\' L U L','2026-09-26 15:56:05.887945',6,0,87,11952,'B R F\' L\' F\' R F D\' D2 L\' D\' L R D R\' D\' R D D\' R\' R D R\' U L\' D\' L U\' D L\' D2 L U\' D2 R D R\' U B D\' B\' D B D\' B\' U\' D2 B D\' B\' L B\' L\' B D D\' B D B\' D B D\' B\' D B D2 B\' D\' B\' D\' B\' U\' B D\' B\' U B D B\' U\' B D B\' U B2 D2 D\'','smart',1),(211,'3x3','cfop',25020,'B L U D B\' L\' F\' B L B L U\' B\' U R\' F B\' D R\' U\'','2026-09-26 15:57:02.944977',6,0,86,13009,'U\' D2 L B2 U2 B\' U R\' D2 R D\' F D F\' D2 D\' D L\' L D L\' D\' L R F L\' F\' L R\' U D R D\' R\' U\' R D\' R\' D R D2 R\' D R D\' R\' D\' R D R\' D\' R\' B R B\' D\' B R D R\' D\' F B\' D L D\' L\' F\' D R D R\' B\' R D2 R\' D2 R\' B R D R D2 R\' D D2','smart',1),(212,'3x3','cfop',20970,'R\' F\' L\' R\' D\' B F R\' L\' U F U B\' D\' U F R\' L B\' D','2026-09-26 15:58:00.990966',6,0,72,13005,'D U\' L R\' B R2 D\' R\' D2 R D\' U F D F\' D D\' B\' D B D R D R\' D2 D F\' D2 F L\' D\' L D L D\' L\' D F\' D\' F D D2 F D2 F2 R F R\' D2 B F\' R F R\' B\' R F D\' F\' D\' F D F\' R\' F D F\' D\' F\' R F R\'','smart',1),(213,'3x3','cfop',28918,'U\' B F R F B\' L B\' L\' F L\' F\' R\' L\' B D\' U L D\' U','2026-09-26 15:58:52.965409',6,0,86,7008,'U D\' B L F2 B2 U F U D B\' L B L\' D\' L D L\' D D\' L\' F\' R F R\' L D2 R D R\' L B\' L\' B L\' D L2 L\' L D\' L\' D\' L D D\' L\' L D\' L\' D F\' D\' F D F D F\' D\' F\' R F2 D F\' D\' R\' D2 F F\' F2 F2 F2 D F\' D F\' D\' F D\' F2 D\' U F\' D F U\' D\'','smart',1),(214,'3x3','cfop',27959,'R\' F\' B\' U R D B\' L\' L\' R D B\' L\' U F R F L\' B L\' D\'','2026-09-26 16:01:45.153462',6,0,102,8006,'F D U2 F\' U2 D2 B D\' B\' F2 R F D B\' D B F D2 F\' D R\' D\' R D D2 B\' D B D\' B\' D B D\' D2 F\' D F D2 D\' B\' D B D\' B\' D B D\' B\' D B D R L\' F2 R\' L D\' L D2 L2 F L F\' D2 L\' F L F\' L D2 D2 L2 D\' F L\' F\' L F L\' F\' L D L L\' R L\' R U\' L\' R2 L\' D2 L\' R L\' R U\' R L\' R L\' D2','smart',1),(215,'3x3','cfop',21998,'B\' U\' F U\' D F B\' U R\' B U\' D\' F\' L\' R\' F D F L\' D\'','2026-09-26 16:02:36.103623',6,0,71,6051,'B\' R D B2 U2 B\' D\' L D\' L\' D D\' D D\' R\' D R D D2 B D B\' D\' D U\' D R D\' R\' U D R D\' R\' B R\' B\' R D D\' R\' D\' R D\' R\' D R D R F\' R\' F D R\' B R F\' U\' B U2 R U\' R\' U\' B\' U2 R U\' F B\' D','smart',1),(216,'3x3','cfop',30989,'R U B\' D\' F\' B\' R\' D\' L F D\' U R\' L D\' B R\' D\' L F','2026-09-26 16:03:41.123416',6,0,88,9950,'R2 F2 B\' D\' B\' L U\' D2 F\' D2 F2 D F\' D U B\' D\' U\' B B\' B U B\' U\' U B2 B\' U\' B U B\' U\' B\' U U\' B D\' B\' D\' F\' D\' F D2 B\' D B L B\' L\' B R D F D\' F\' R\' D L B D B\' D\' L\' D\' B D B\' D B D B\' L\' B D B\' D\' B\' L B2 B\' B D\' B\' D2 B D\' B\' D2','smart',1),(217,'3x3','cfop',21000,'U\' L F\' U\' R\' B\' L R\' B\' L\' B\' U\' R F R\' F L B\' D U\'','2026-09-26 16:04:26.069647',6,0,73,7009,'U D\' F\' L\' R\' B D2 F D\' F\' U D2 R D R\' D R\' D R D2 L D L\' D2 F D2 F\' D B D B\' D F\' U\' F D\' F\' U F D\' F\' D\' R F\' R\' F R F\' R\' F D F L\' D\' F\' D F L D\' F\' B2 F\' U F B\' R2 B F\' U F\' B2 F\' D2','smart',1),(218,'3x3','cfop',0,'D R D\' B\' D\' L\' F\' U\' F\' L\' L\' R\' D\' U\' F\' B R\' D\' F B\' L','2026-09-26 16:04:58.184282',6,1,0,15007,'','smart',1),(219,'3x3','cfop',22979,'U R F\' R\' U\' F\' L\' R B\' F\' L\' R\' F D\' U B\' U R\' B D\'','2026-09-26 16:07:25.551906',6,0,88,8011,'D2 R\' B R2 L U U2 F R\' U F\' U D\' B\' D B D\' B\' D B D\' B\' B B\' D B D2 F D2 F\' D B D B\' D L D\' L\' D\' L D\' L\' D2 R\' D\' R D\' L D2 L\' D\' L D L\' D2 D2 R F L\' F\' R\' F L F\' B R D R\' D\' B\' L\' D\' L\' U\' L D\' L\' U L D L\' U\' L D L\' U L2 D\'','smart',1),(220,'3x3','cfop',22140,'U\' D R\' F B R\' D B\' R U\' R L\' U\' R\' F\' R\' D F\' R\' L','2026-09-26 16:08:10.235490',6,0,80,6958,'D F D2 F\' R F2 R\' R B U\' L U2 U D\' B D2 B\' D\' R\' D\' R D F\' D2 F D R D R\' D2 B D B\' D L\' D\' L L\' D2 L2 D L2 D L D2 L D L\' D\' L\' F L F\' D\' F L\' F\' R F L F\' R\' D\' L\' D L D\' L\' B\' L\' U L2 U\' L\' U L\' U\' B L D2','smart',1),(221,'3x3','cfop',36989,'U\' R\' U\' B F\' U\' R\' U L\' U F R L\' U\' L U L\' U\' R\' L\'','2026-09-26 16:09:11.221972',6,0,96,10051,'U L F L2 B\' D R\' U F\' U\' U2 D2 D\' D F\' D F D F D F\' D2 L D L\' R D\' R\' D\' L D\' L\' D2 L D\' D D\' L\' L2 D2 L2 D2 L2 B D B\' D\' B D\' D B\' D\' B D\' B\' D2 L D L\' D B D2 B\' D L\' D\' L D\' L D L2 D\' L\' F L D L D\' F\' D\' L2 F2 L D2 L D2 L\' F L D L\' D\' L\' F L2 D','smart',1),(222,'3x3','cfop',24027,'F\' L U\' R L\' B\' D B U R D R\' L\' D R U\' B\' F U\' L\'','2026-09-26 16:09:57.184117',6,0,87,7003,'D\' R\' B R2 L\' U B\' D\' B D B\' F\' D\' F D\' B D2 B\' D L\' D\' L D2 R\' D\' R D F\' D\' F R F\' F F\' R\' F B\' D B D2 D B\' D2 B D\' B\' D B D2 F D F\' D\' F\' R F R\' D\' R F\' R\' B R F R\' F\' F B\' D2 F\' R F L\' U\' R U2 F U\' F\' U\' R\' U2 F U\' L R\' D\'','smart',1),(223,'3x3','cfop',24006,'U L\' U F\' D U F U\' R B L\' R\' U L F B\' L F\' B U B\'','2026-09-26 16:10:40.474223',6,0,84,4950,'F\' U\' U L\' U\' B U2 F\' R\' F R U D D\' F D\' F\' D F\' D\' F D2 B\' D B D\' B\' D B D\' B\' D B D\' D U2 D U2 D2 F D\' F\' D R\' D\' R L\' D L D L\' D\' L D2 L\' D L F D L D2 L\' L L\' D\' L D2 L\' D\' F\' R\' L2 R\' U R L\' B2 L R\' U L R\' L R\'','smart',1),(224,'3x3','cfop',0,'L U\' B\' U L R D\' F\' D F R D\' F\' L\' L\' D\' U\' F U F\' U D\' R B\'','2026-09-26 16:22:01.277104',6,1,0,15007,'','smart',1),(225,'3x3','cfop',31023,'F\' U D\' B U\' F U L R B\' R L D U B L F\' L B\' D','2026-09-26 16:23:34.596645',6,0,84,10951,'D\' F\' R L U2 F U U\' U F\' F D F\' D\' F\' D F U R\' D\' R D2 D2 F\' D F D2 L B\' L\' L B L\' R\' L B\' L\' B L B R B\' L\' L D2 L\' D F\' D\' F D\' D R\' B\' R D\' L\' D L D\' L\' D L R\' B R B\' B D2 R\' L2 R\' U\' L\' R B2 L R\' U2 U R\' L2 R\' D\'','smart',1),(226,'3x3','cfop',22909,'L\' U\' L\' B F\' D L\' D U\' F U\' D L\' F U R\' L\' U R\' F\'','2026-09-26 16:24:28.346830',6,0,76,10050,'U2 B2 L2 D L\' F L U\' F\' D2 F D F\' D\' F D\' B\' D2 B D2 B\' D B D2 B D2 B\' F D\' F\' D B D\' B\' D2 B D\' B\' B D B\' D\' B\' L B L\' D2 D D\' B D B\' D B\' L B L\' D2 B\' L B L\' D2 D\' B\' D\' L B\' L\' B L B\' L\' B D B','smart',1),(227,'3x3','cfop',20040,'D B F\' U\' L B F L U D R B R L D\' R B\' F L D\'','2026-09-26 16:26:14.086415',6,0,73,8953,'U\' L B\' L\' D\' L\' U F U2 U\' D2 R\' D\' R D\' L\' D2 L2 D L\' D\' L\' D L L\' D\' L R D\' R\' D R\' D R D D\' B D B\' D\' F D2 F\' D2 F D\' F\' D F2 U\' F D2 F\' U F D2 F D2 F D F\' D\' F\' R F2 D\' F\' D\' F D F\' R\' D','smart',1),(228,'3x3','cfop',28980,'R\' U D\' R\' B L\' D F R D\' F\' D U F\' U B L\' D F R','2026-09-26 16:30:25.887092',6,0,91,7957,'F\' R D2 F\' U2 R F\' U2 U\' D\' R F\' R\' F D\' D F\' U F D\' F\' U\' F D2 B\' L\' F L B F\' D2 D2 L\' D\' L D2 L\' D L D2 F D L D\' L\' F\' D B R D R\' D\' B\' D\' F B\' L F\' B D\' R L\' F R\' L D F B\' L F\' B D2 D\' B\' L B R\' U\' L U2 B U\' B\' U\' L\' U2 B U\' L\' R D','smart',1),(229,'3x3','cfop',17971,'R L\' D L\' D U B F R\' D\' L\' D R L\' B\' R F R F L\'','2026-09-26 16:31:04.453463',6,0,75,6953,'R2 D\' L\' F D\' D2 F D\' F\' D\' U\' F\' D2 F D\' L D L\' D2 D\' L\' D L D\' L\' D L D\' L\' D L D2 D\' F D F2 F D R\' D\' R D B R\' B\' R D R D R\' D\' R D\' R\' D\' D R\' L2 R\' U R L\' B\' L R\' R L\' B\' L R\' U R\' L2 R\' D2','smart',1),(230,'3x3','cfop',20042,'R D\' U\' B R\' B\' D L F\' L F\' D\' R\' U\' B F L\' F D F','2026-09-26 16:31:47.804360',6,0,75,7006,'B2 U2 D\' L B\' L2 D2 R2 U2 R D\' R\' U2 D R D\' R\' U2 D\' R D2 R\' L\' F\' R F R\' L D\' D D\' R D R\' D\' B R\' B\' R D2 L\' D\' L D B\' L B L\' F D L D\' L\' D L D\' L\' F\' D R\' U R D\' R\' U\' R D2 R\' U R D\' R\' U\' R D\'','smart',1),(231,'3x3','cfop',19949,'L F\' U R B\' U D\' R B\' F D\' B R U\' F\' L B\' U B\' R','2026-09-26 16:32:37.483865',6,0,64,5951,'D\' B R\' D2 L2 D D\' F D\' F\' B D\' B\' D\' D D\' F\' D F D L D L\' D D\' F D F\' D\' R D R\' F D\' F\' R\' D\' R D\' R\' B R2 F\' R2 B\' R2 F R\' D\' D R\' L2 R\' U R L\' B2 L R\' U R\' L2 R\' D\'','smart',1),(232,'3x3','cfop',22020,'R F R D\' F\' L\' F D\' B\' D\' L\' F U R D\' R U F B\' U','2026-09-26 16:33:19.543942',6,0,76,3953,'D\' L B\' L\' D\' L\' F D2 D R\' R D R\' D\' U L\' D L D2 F D\' F\' D2 D\' F\' D2 F D F\' D2 F D\' L D L\' D\' D R D\' R\' D\' R D\' R\' D R D\' R\' B D R D\' R2 B\' R D R D\' R\' D2 D\' R2 B2 R D2 R D2 R\' B R D R\' D\' R\' B R2','smart',1),(233,'3x3','cfop',24058,'L\' U F\' L R\' B D F L\' R B\' F\' L\' B\' D F R B\' U\' R\'','2026-09-26 16:35:19.745533',6,0,90,4003,'D\' L B\' L\' D L\' L U\' L\' F U L\' D L F\' D\' F D2 R\' D\' R L\' D L D2 R D\' R\' D\' R D\' R\' D D\' D R D\' R\' D2 F D F\' L L\' L R\' B R L\' F D\' F\' D\' F D F\' D2 F D\' F\' D\' D B R F\' R F R\' F\' R F R2 B\' D2 F D F\' U D\' F2 D\' F D\' F\' D F\' D F2 D U\'','smart',1),(234,'3x3','cfop',27000,'D\' F\' U D R\' F\' D B U F L\' R U\' R F\' U L\' D\' L D\'','2026-09-26 16:36:11.516037',6,0,109,6912,'R\' B R\' B\' B U2 D\' R D D\' B F2 B U2 B F2 B U2 D F L B\' L\' F\' B D2 F D\' F\' D\' F D\' F\' B\' L\' F L B F\' D\' D B\' D\' B D\' D D\' F D F\' D2 F D\' F\' D F D\' F\' R D R\' B\' L B L\' D\' B R\' B\' R F\' D F L\' F L F2 B R B B\' B R B\' R\' F B2 L B L\' D\' L B D\' B\' D\' B D B\' L\' B D B\' D\' B\' L B L\' D','smart',1),(235,'3x3','cfop',21989,'R F\' U\' L R\' B\' R\' L\' B F\' U F R D F L\' R F D L\'','2026-09-26 16:36:52.545261',6,0,70,5955,'U F U\' R R\' U2 R D2 B2 D B\' L B U2 D2 R\' D\' R D F\' D2 F D\' L D L\' D\' R D2 R\' D R D\' R\' D D\' L\' D L B\' L B L\' R D R\' D\' R\' B R B\' D R\' B R F\' U\' B U2 R U\' R\' U\' B\' U2 R U\' F B\' D2','smart',1),(236,'3x3','cfop',26040,'L R U\' L\' R F R\' L F\' U D\' L U F B\' R\' F U B F\'','2026-09-26 16:37:39.566158',6,0,88,6901,'B2 L B U\' R D\' U2 U\' U2 F\' D F D2 F L B\' L\' B F\' D\' D F\' D F D\' F\' D2 F D F\' D2 F D B\' B F D\' F\' D\' B\' D\' B D2 R\' D2 R D R\' D2 R D F D L D\' L\' F\' D\' B R R\' B\' D2 B R D R\' D\' B\' D D\' R\' D R D\' R\' F\' R\' U R2 U\' R\' U R\' U\' F R D2','smart',1),(237,'3x3','cfop',22921,'U\' L\' U\' F\' R\' U\' L B\' D\' F B D B\' R\' D\' L F R L\' U\'','2026-09-26 16:38:23.540458',6,0,77,6060,'B D U B R\' B2 F U\' R U\' D2 L D2 L\' D\' B\' D\' B D\' D R\' D R L\' D L2 L2 D2 L D\' F L\' F\' L D D\' R\' D R D R\' D\' R L\' D2 L D L\' D\' L D2 R F2 L\' F\' L F\' R\' D\' L\' F L B\' U\' F U2 L U\' L\' U\' F\' U2 L U\' F\' B D','smart',1),(238,'3x3','cfop',19891,'F\' U\' L\' U\' B\' R D B\' D\' F\' L B\' F U\' B R L\' L\' B\' F\' R','2026-09-26 16:39:02.841681',6,0,69,6102,'B2 F\' R F U2 R D2 F D\' F\' D\' U\' D L D L\' D2 R D\' R\' D2 B\' D\' B D D\' D2 F D F\' D\' D D2 B D\' B\' L B\' L\' B D2 D2 D2 F F2 R\' F B\' D\' B D F\' R F F\' F D\' B D\' B D B D B D\' B\' D\' B2 D2','smart',1),(239,'3x3','cfop',19079,'U\' D R U\' D L\' B\' F R\' D R D\' R\' B F R\' D\' L\' R B','2026-09-26 16:39:40.630177',6,0,68,5959,'D\' B\' R\' B\' F U B D2 B B\' D\' L B\' L\' B D2 L D\' L\' D\' B\' D\' B D\' D D2 L D L\' D L D\' L\' D2 D R\' D\' R D\' R\' D\' R D2 F L\' F\' L D L D L\' D\' L D\' L\' D L D\' L D L D L D\' L\' D\' L2 D\'','smart',1),(240,'3x3','cfop',58980,'R B F\' L F R\' F B\' R D\' R U F L D L D B\' L\' R\'','2026-09-26 17:10:58.214782',6,0,129,10003,'B R\' B\' U B U\' R U2 U2 U U\' R\' U\' R U2 U D D2 D\' L\' D L D2 B\' L B L\' D L D L\' D L\' F\' R F R\' L L\' R F\' R\' L D R R\' D\' L\' D R F R\' F\' D F D\' L\' D\' L D F B\' L2 B F\' D2 D D\' B\' D B D B\' D B D\' B\' D B F D F\' D\' F\' R F R\' D2 F D F\' D F\' R F R\' F D2 F\' D2 F D F2 D\' F\' R F D F D\' R\' D F D F\' D\' F\' R F2 D\' F\' F F\' D\' F D F\' R\' D2','smart',1),(241,'3x3','cfop',20999,'D\' F L D B\' U L B\' D F U D\' F\' R U\' D\' R\' B\' L\' R','2026-09-27 13:58:37.032980',6,0,71,7951,'B\' L\' F D\' B2 D\' L D\' L\' D2 L\' D\' L R\' D2 R D2 D\' D B D\' B\' D B D\' B\' B B\' D B D\' B\' D2 D\' D2 R D R\' D2 F\' D\' F D2 F\' D F D B\' L B2 R\' B2 L\' B2 R B\' D\' D2 F\' D\' F L F\' D\' F D F L\' F2 D F','smart',1),(242,'3x3','cfop',19401,'U R\' L\' D2 L U\' L2 F2 R\' L R2 F B2 F2 U\' D2 B2 U2 F D R\'','2026-09-27 14:01:39.717547',6,0,NULL,NULL,NULL,'manual',NULL),(243,'3x3','cfop',17970,'D\' L F R L\' B R\' L F L F U R F\' B R L\' U\' R U','2026-11-06 11:52:56.358780',6,0,64,7006,'L U F2 D\' L2 D2 D L\' D L D2 L D2 L2 D\' L F L\' F\' L D2 F D\' F\' R\' D\' R D2 D\' R\' B R B\' R D R\' R D R\' D R D\' R\' D R D2 R\' D R2 D R\' D R\' D\' R D\' R2 D\' U R\' D R U\' D\'','smart',1),(244,'3x3','cfop',22020,'D\' B R\' D U\' R D L\' D U B D\' L\' B\' L\' F\' U D L\' F\'','2026-11-06 11:55:42.856945',6,0,79,8952,'R\' B F\' L\' B\' L2 B D\' B\' D\' B D B\' U F D\' F\' D L B\' L\' B D\' B\' D B D\' L D2 L\' D L L\' F\' D\' F B\' D\' B D2 D\' R D2 R\' D2 R R\' R D\' R\' D\' D L B R\' B R B\' R\' B R B2 L\' D\' R D R\' D\' R\' B R2 D\' R\' D\' R D R\' B\' D','smart',1),(245,'3x3','cfop',27000,'R B F\' L\' B R B D\' R F\' D U\' L\' R U D\' F\' R\' U\' R\'','2026-11-06 11:56:39.971297',6,0,86,9007,'R\' U\' R B F2 U2 R D2 R\' D R D\' R\' D2 F\' D\' F D2 D B D2 B\' D\' L\' F\' F L R\' D\' R D\' B D B\' D2 F\' D\' F D D\' B D\' B\' L\' D\' L D D2 D2 L B\' L\' B D B D\' B\' D\' B2 U\' B D2 B\' U B D2 B D D\' B\' D B D\' B\' R\' B\' U B2 U\' B\' U B\' U\' R B D2','smart',1),(246,'3x3','cfop',27061,'R F R\' D L\' B\' D B\' F L\' U F\' B\' L\' F\' L\' F\' R\' L\' D','2026-11-06 11:58:38.186712',6,0,103,6951,'F\' R U R D2 R\' B R U\' D\' D L D\' L\' D B\' D\' B D\' D B D B\' D\' L B\' L\' B D2 L D\' L\' D D2 L D2 L\' D F\' D\' F D\' F\' R F R\' F D F\' D F\' D\' F\' R F R\' D F D F D2 F2 D\' F2 D\' F2 D2 F D\' D F\' U F D F\' U\' F D2 F\' U F F\' F D F\' U\' F F\' U F D F\' U\' F D2 F\' U F D F\' U\' F D\'','smart',1),(247,'3x3','cfop',20540,'R2 B\' L\' R2 U\' L B\' F2 D R2 B D L2 F2 R2 D2 L U2 L B2 F\'','2026-11-17 12:25:45.321224',6,0,NULL,NULL,NULL,'manual',NULL),(248,'3x3','cfop',21037,'L\' F\' B D L\' B U\' B R D\' L\' F\' R B\' R\' B\' R D\' F L\'','2026-11-17 12:33:30.862558',6,0,73,6006,'B R\' U B2 R\' L U\' F D F\' D\' F D2 F\' D F D B D\' B\' D\' B D\' B\' D B D\' B\' D D\' D D\' R\' D R R\' D R D\' R D2 R\' L\' F\' R F L R\' D2 D\' R D\' R\' D2 R D\' R\' D2 R\' D\' B R\' B\' R D R D2 F\' D\' R\' D R F','smart',1),(249,'3x3','cfop',27001,'R\' D L\' U D B L R B\' F R B\' U L B R\' U\' R F\' B\'','2026-11-17 12:34:41.859820',6,0,82,8012,'F B R\' F\' U2 U F U2 F D2 D\' R\' D R D\' D R D\' R\' D D\' D2 F\' R F R\' D L L\' D\' B D B\' D\' D F\' D2 F D2 F\' D F D F D2 F\' D F D\' F\' D\' F D F\' D\' F\' R F R\' D\' F\' D\' F D\' F\' D2 F D2 D B\' D\' B R B\' D\' B D B R\' B2 D B','smart',1),(250,'3x3','cfop',16248,'U2 L\' B2 R\' D B L\' B R F R B D F B\' F\' R2 B L U B2','2026-11-17 14:46:31.749305',6,0,NULL,NULL,NULL,'manual',NULL),(251,'3x3','cfop',34003,'U R2 F2 U2 D2 B2 U2 L F R2 D F B F2 D2 B2 D2 U F L2 B','2026-11-17 23:04:24.216702',6,0,135,NULL,'F\' R\' L\' D\' D\' F F U U F D\' F\' F\' F U F L B\' L\' F\' B D R D R\' F D\' F\' D\' F D F\' D D F F\' F D\' F\' D\' D D D\' D\' F\' D\' F D\' F\' D F D D D R\' L D\' D D\' B\' D B\' D\' B\' B\' D B B R L\' D\' R F\' R\' F D F D\' F\' F D\' D\' F\' F\' R F F F\' F\' F R\' F D\' D\' F\' D R F\' R\' F D F D\' F\' F D\' D\' F\' F\' D\' F F D\' F\' F\' D\' D\' F D\' F\' U F D F\' U\' F D\' D\' F\' U F D F\' U\' F','smart',NULL),(252,'3x3','cfop',23031,'F\' B2 U B2 U2 B\' F\' B\' F2 L2 R L2 R2 D\' R2 F\' L D2 R2 U2 D2','2026-11-17 23:35:47.381820',6,0,77,NULL,'L U\' F F L F\' R\' B R R D R\' U\' L\' D D\' L B\' L B L\' U D D\' U F D F\' U\' F D\' F\' D D R\' D\' R D\' R\' D R D\' D R R\' D R D R\' D R D\' R\' D\' R\' B R B\' D R\' D\' R D U\' R R D R\' D R D\' R D\' R\' R\' U D\'','smart',NULL),(253,'3x3','cfop',20475,'B2 D\' R\' L F2 R2 D2 U2 B F2 D\' R B2 F2 R B2 L2 B D\' R2 D\'','2026-12-04 11:25:48.366886',6,0,NULL,NULL,NULL,'manual',NULL),(254,'3x3','cfop',18029,'U D F\' B\' U B\' F U\' L\' R\' F B R B\' U\' F\' U B F D\'','2026-12-10 15:20:59.821104',6,0,76,9960,'U\' D\' B\' L B2 U\' B U2 D B D B\' U D\' L D L\' D\' R D R\' D2 L\' D\' L D R\' D\' R D\' R\' D R D2 D R D\' R\' D B R\' B\' R D R D\' R\' R D\' R\' R D\' R2 D\' R2 D\' R2 D2 R D R\' D\' R D U\' R2 D R\' D R D\' R D\' R2 U D','smart',1),(255,'3x3','cfop',40979,'D F\' R B\' F\' U B\' R D\' B\' L R\' F L B L R\' F\' B D','2026-12-10 15:27:26.292684',6,0,133,7001,'U L\' F B\' L D2 L U\' B\' D L2 U2 D B\' D B D2 B\' D2 B D2 B\' D B D F\' D F D2 F\' D F D2 D2 D L\' D2 L D2 D\' F D F\' D D2 D B B\' D2 L\' D2 L D\' D B\' D2 B2 D B2 D B D L B\' L\' B D B D\' B\' D2 B\' D B D\' B\' D B D\' B\' D B D\' B\' D B D\' B\' D B D\' B\' B D B\' B2 D\' D B\' D\' B\' D B D\' B\' D\' B B\' B D\' B\' D2 B D2 L B D\' B\' D\' B2 B\' D B\' L\' B D B\' D\' B\' L B L\' D2','smart',1),(256,'3x3','cfop',20011,'F\' B\' R\' F\' R\' F L\' B\' F\' U B\' U\' L\' B L B R L\' D F','2026-12-30 19:58:23.568366',6,0,72,6001,'F2 L F\' R B D2 B R2 B\' D\' F D\' F\' D2 F D\' F\' D\' D R F\' R\' F D F D\' F\' D2 B R F\' R\' B\' R F R\' D2 D2 D2 B D\' B\' D2 B D\' B\' D2 B D B\' D2 D\' B D2 B\' D2 B\' F2 B\' U F\' B L2 F B\' U B\' F B\' F D2 D\'','smart',1);
/*!40000 ALTER TABLE `timer_record` ENABLE KEYS */;
UNLOCK TABLES;

--
-- Dumping routines for database 'icube_db'
--
/*!40103 SET TIME_ZONE=@OLD_TIME_ZONE */;

/*!40101 SET SQL_MODE=@OLD_SQL_MODE */;
/*!40014 SET FOREIGN_KEY_CHECKS=@OLD_FOREIGN_KEY_CHECKS */;
/*!40014 SET UNIQUE_CHECKS=@OLD_UNIQUE_CHECKS */;
/*!40101 SET CHARACTER_SET_CLIENT=@OLD_CHARACTER_SET_CLIENT */;
/*!40101 SET CHARACTER_SET_RESULTS=@OLD_CHARACTER_SET_RESULTS */;
/*!40101 SET COLLATION_CONNECTION=@OLD_COLLATION_CONNECTION */;
/*!40111 SET SQL_NOTES=@OLD_SQL_NOTES */;

-- Dump completed on 2027-01-01 22:00:15
