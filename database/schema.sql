-- ZakFit : création de la base (MySQL 8, InnoDB, utf8mb4)
SET NAMES utf8mb4;
CREATE DATABASE IF NOT EXISTS `zakfit` CHARACTER SET utf8mb4;
USE `zakfit`;

-- Supprime les tables si elles existent déjà, pour pouvoir relancer le script
DROP TABLE IF EXISTS `meal_food`, `meal`, `food`, `activity`, `goal`, `user_preference`, `preference`, `user`;

CREATE TABLE `user` (
  `id_user` varbinary(16) NOT NULL,
  `lastname_user` varchar(50) NOT NULL,
  `firstname_user` varchar(50) NOT NULL,
  `email_user` varchar(255) NOT NULL,
  `password_user` varchar(255) NOT NULL,
  `birthdate_user` varchar(255) NULL,
  `gender_user` varchar(255) NULL,
  `height_user` varchar(255) NULL,
  `weight_user` varchar(255) NULL,
  `health_goal_user` varchar(20) NULL,
  `activity_level_user` varchar(20) NULL,
  `reminder_time_user` time NOT NULL DEFAULT '18:00:00',
  PRIMARY KEY (`id_user`),
  UNIQUE (`email_user`)
);

CREATE TABLE `preference` (
  `id_preference` varbinary(16) NOT NULL,
  `name_preference` varchar(50) NOT NULL,
  PRIMARY KEY (`id_preference`),
  UNIQUE (`name_preference`)
);

CREATE TABLE `user_preference` (
  `id_user_preference` varbinary(16) NOT NULL,
  `user_id_user_preference` varbinary(16) NOT NULL,
  `preference_id_user_preference` varbinary(16) NOT NULL,
  PRIMARY KEY (`id_user_preference`),
  UNIQUE (`user_id_user_preference`, `preference_id_user_preference`)
);

CREATE TABLE `goal` (
  `id_goal` varbinary(16) NOT NULL,
  `user_id_goal` varbinary(16) NOT NULL,
  `calorie_mode_goal` varchar(20) NOT NULL,
  `daily_calories_goal` int NULL,
  `proteins_goal` decimal(6,1) NULL,
  `carbs_goal` decimal(6,1) NULL,
  `fats_goal` decimal(6,1) NULL,
  `weekly_sessions_goal` int NULL,
  `calories_burned_goal` int NULL,
  `daily_minutes_goal` int NULL,
  `session_calories_goal` int NULL,
  `activity_type_goal` varchar(20) NULL,
  PRIMARY KEY (`id_goal`),
  UNIQUE (`user_id_goal`)
);

CREATE TABLE `activity` (
  `id_activity` varbinary(16) NOT NULL,
  `user_id_activity` varbinary(16) NOT NULL,
  `type_activity` varchar(20) NOT NULL,
  `duration_activity` int NOT NULL,
  `calories_burned_activity` int NULL,
  `date_activity` date NOT NULL,
  PRIMARY KEY (`id_activity`)
);

CREATE TABLE `food` (
  `id_food` varbinary(16) NOT NULL,
  `user_id_food` varbinary(16) NULL,
  `name_food` varchar(100) NOT NULL,
  `calories_food` decimal(6,1) NOT NULL,
  `proteins_food` decimal(6,1) NOT NULL,
  `carbs_food` decimal(6,1) NOT NULL,
  `fats_food` decimal(6,1) NOT NULL,
  `unit_weight_food` decimal(6,1) NULL,
  PRIMARY KEY (`id_food`)
);

CREATE TABLE `meal` (
  `id_meal` varbinary(16) NOT NULL,
  `user_id_meal` varbinary(16) NOT NULL,
  `type_meal` varchar(20) NOT NULL,
  `date_meal` date NOT NULL,
  PRIMARY KEY (`id_meal`)
);

CREATE TABLE `meal_food` (
  `id_meal_food` varbinary(16) NOT NULL,
  `meal_id_meal_food` varbinary(16) NOT NULL,
  `food_id_meal_food` varbinary(16) NOT NULL,
  `quantity_meal_food` decimal(6,1) NOT NULL,
  `unit_meal_food` varchar(10) NOT NULL,
  PRIMARY KEY (`id_meal_food`),
  UNIQUE (`meal_id_meal_food`, `food_id_meal_food`)
);

-- Clés étrangères
ALTER TABLE `user_preference`
  ADD CONSTRAINT `fk_user_preference_user`
    FOREIGN KEY (`user_id_user_preference`)
    REFERENCES `user` (`id_user`)
    ON DELETE CASCADE
    ON UPDATE NO ACTION,
  ADD CONSTRAINT `fk_user_preference_preference`
    FOREIGN KEY (`preference_id_user_preference`)
    REFERENCES `preference` (`id_preference`)
    ON DELETE CASCADE
    ON UPDATE NO ACTION;

ALTER TABLE `goal`
  ADD CONSTRAINT `fk_goal_user`
    FOREIGN KEY (`user_id_goal`)
    REFERENCES `user` (`id_user`)
    ON DELETE CASCADE
    ON UPDATE NO ACTION;

ALTER TABLE `activity`
  ADD CONSTRAINT `fk_activity_user`
    FOREIGN KEY (`user_id_activity`)
    REFERENCES `user` (`id_user`)
    ON DELETE CASCADE
    ON UPDATE NO ACTION;

ALTER TABLE `food`
  ADD CONSTRAINT `fk_food_user`
    FOREIGN KEY (`user_id_food`)
    REFERENCES `user` (`id_user`)
    ON DELETE CASCADE
    ON UPDATE NO ACTION;

ALTER TABLE `meal`
  ADD CONSTRAINT `fk_meal_user`
    FOREIGN KEY (`user_id_meal`)
    REFERENCES `user` (`id_user`)
    ON DELETE CASCADE
    ON UPDATE NO ACTION;

ALTER TABLE `meal_food`
  ADD CONSTRAINT `fk_meal_food_meal`
    FOREIGN KEY (`meal_id_meal_food`)
    REFERENCES `meal` (`id_meal`)
    ON DELETE CASCADE
    ON UPDATE NO ACTION,
  ADD CONSTRAINT `fk_meal_food_food`
    FOREIGN KEY (`food_id_meal_food`)
    REFERENCES `food` (`id_food`)
    ON DELETE CASCADE
    ON UPDATE NO ACTION;
