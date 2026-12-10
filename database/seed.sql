-- ZakFit : données fictives pour tester (à lancer après schema.sql)
-- Comptes de test : issa@zakfit.fr et sarah@zakfit.fr, mot de passe : Password123
SET NAMES utf8mb4;
-- Les ids sont des UUID convertis en binaire (16 octets), comme les stocke Vapor.
-- Taille, poids, date de naissance et sexe sont laissés vides : ils sont chiffrés par l'API,
-- donc à remplir depuis l'écran Profil de l'app.
USE `zakfit`;

-- Utilisateurs
INSERT INTO `user` (`id_user`,`lastname_user`,`firstname_user`,`email_user`,`password_user`,`health_goal_user`,`activity_level_user`,`reminder_time_user`) VALUES
(UNHEX(REPLACE('485d38ab-8a55-5116-8027-a265828fde61','-','')),'Test','Issa','issa@zakfit.fr','$2b$12$y7bSIGlgw/xXg1OSk6ENte7jBOGKVEvhohZUhqFCyNy5AzRIVibre','prise de masse','modéré','18:00:00'),
(UNHEX(REPLACE('6be50cef-eb8e-5857-b475-2146805675e5','-','')),'Martin','Sarah','sarah@zakfit.fr','$2b$12$y7bSIGlgw/xXg1OSk6ENte7jBOGKVEvhohZUhqFCyNy5AzRIVibre','perte de poids','léger','19:30:00');

-- Préférences alimentaires
INSERT INTO `preference` (`id_preference`,`name_preference`) VALUES
(UNHEX(REPLACE('f80be3d6-7dcd-5dd5-af74-83f5ea09a818','-','')),'végétarien'),
(UNHEX(REPLACE('246cac41-9b82-5513-a395-c51168cd1f37','-','')),'végan'),
(UNHEX(REPLACE('243b77c3-e560-5d9b-93ab-83359b0b36fd','-','')),'sans lactose');

INSERT INTO `user_preference` (`id_user_preference`,`user_id_user_preference`,`preference_id_user_preference`) VALUES
(UNHEX(REPLACE('f536d7be-1706-52bd-b2a2-d38641d22e4e','-','')),UNHEX(REPLACE('6be50cef-eb8e-5857-b475-2146805675e5','-','')),UNHEX(REPLACE('f80be3d6-7dcd-5dd5-af74-83f5ea09a818','-','')));

-- Objectifs (mode manuel)
INSERT INTO `goal` (`id_goal`,`user_id_goal`,`calorie_mode_goal`,`daily_calories_goal`,`proteins_goal`,`carbs_goal`,`fats_goal`,`weekly_sessions_goal`,`calories_burned_goal`,`daily_minutes_goal`,`session_calories_goal`,`activity_type_goal`) VALUES
(UNHEX(REPLACE('4a0e8eb2-8d39-5f72-ab74-001ef72c4b3d','-','')),UNHEX(REPLACE('485d38ab-8a55-5116-8027-a265828fde61','-','')),'manuel',2600,150.0,320.0,80.0,4,400,45,350,'musculation'),
(UNHEX(REPLACE('cf5da8f5-bf67-5fff-8b8e-68659448ab23','-','')),UNHEX(REPLACE('6be50cef-eb8e-5857-b475-2146805675e5','-','')),'manuel',1800,100.0,200.0,60.0,3,300,30,250,'cardio');

-- Base d'aliments pré-remplie (valeurs moyennes pour 100 g, arrondies ; poids d'une unité quand l'aliment se compte)
INSERT INTO `food` (`id_food`,`user_id_food`,`name_food`,`calories_food`,`proteins_food`,`carbs_food`,`fats_food`,`unit_weight_food`) VALUES
(UNHEX(REPLACE('b4b22b49-7273-5382-8b1b-f5c32b2bd914','-','')),NULL,'Poulet rôti',165,31,0,3.6,NULL),
(UNHEX(REPLACE('c9b8cb3b-7a02-52c6-a0d9-cb017769e34a','-','')),NULL,'Riz blanc cuit',130,2.7,28,0.3,NULL),
(UNHEX(REPLACE('9c6b7c4e-6f71-5aa4-bd22-f4062fa424f8','-','')),NULL,'Pâtes cuites',158,5.8,31,0.9,NULL),
(UNHEX(REPLACE('897d8431-0394-595b-bcde-73516f950bef','-','')),NULL,'Oeuf',155,13,1.1,11,50),
(UNHEX(REPLACE('6c30bda4-10a2-5bdb-a625-5c1bdf5f3709','-','')),NULL,'Pain blanc',265,9,49,3.2,30),
(UNHEX(REPLACE('ab4184a6-983e-5961-8b45-a6571fb0c478','-','')),NULL,'Pomme',52,0.3,14,0.2,150),
(UNHEX(REPLACE('80702494-06ce-5302-b961-2be560bc1e6d','-','')),NULL,'Banane',89,1.1,23,0.3,120),
(UNHEX(REPLACE('44c3ba54-bacb-5d7d-bd8e-f7d364737694','-','')),NULL,'Saumon',208,20,0,13,NULL),
(UNHEX(REPLACE('20f54704-a7b4-5158-9384-d34c226bc7c8','-','')),NULL,'Brocoli',34,2.8,7,0.4,NULL),
(UNHEX(REPLACE('c3e83ba4-db5f-5d4a-8a96-37649d1d95c6','-','')),NULL,'Avocat',160,2,9,15,150),
(UNHEX(REPLACE('cadeaeca-8aff-5f42-a5f0-421424943e9d','-','')),NULL,'Lait demi-écrémé',46,3.3,4.8,1.6,NULL),
(UNHEX(REPLACE('520175ce-5d36-51b9-805a-c9ecf2ce7057','-','')),NULL,'Yaourt nature',61,3.5,4.7,3.3,125),
(UNHEX(REPLACE('09ebf200-26bd-558f-8814-d9debe5e1139','-','')),NULL,'Flocons d''avoine',389,16.9,66,6.9,NULL),
(UNHEX(REPLACE('3c673f49-9c2c-5177-ab98-41fdc8cb4542','-','')),NULL,'Amandes',579,21,22,50,NULL),
(UNHEX(REPLACE('ae0a53ee-a125-50f2-ae23-2e769f41f819','-','')),NULL,'Lentilles cuites',116,9,20,0.4,NULL),
(UNHEX(REPLACE('c623e36e-8788-572c-856a-38b219848c45','-','')),NULL,'Steak haché 5 %',137,21,0,5,100),
(UNHEX(REPLACE('0bfe64ce-0e5a-5b26-9f5e-3bafd4c4140a','-','')),NULL,'Tomate',18,0.9,3.9,0.2,120),
(UNHEX(REPLACE('29a6d8e4-9e63-5095-8a21-7b51f15a66a3','-','')),NULL,'Pomme de terre cuite',87,1.9,20,0.1,150),
(UNHEX(REPLACE('c87ae868-fe3c-533c-b152-61da772fe1bc','-','')),NULL,'Thon au naturel',116,26,0,1,NULL),
(UNHEX(REPLACE('579e9e6f-4437-5c00-b915-b996c11b3e70','-','')),NULL,'Fromage blanc 0 %',45,8,4,0.1,NULL),
(UNHEX(REPLACE('91986eb5-eb91-5e95-81ca-22931f7267a1','-','')),UNHEX(REPLACE('485d38ab-8a55-5116-8027-a265828fde61','-','')),'Smoothie maison',70,3,13,1,250);

-- Activités sur les 14 derniers jours (dont une sans calories)
INSERT INTO `activity` (`id_activity`,`user_id_activity`,`type_activity`,`duration_activity`,`calories_burned_activity`,`date_activity`) VALUES
(UNHEX(REPLACE('3c12f827-a504-557a-b030-8448604fa4bb','-','')),UNHEX(REPLACE('485d38ab-8a55-5116-8027-a265828fde61','-','')),'musculation',60,350,DATE_SUB(CURDATE(), INTERVAL 0 DAY)),
(UNHEX(REPLACE('ba9a43f6-0705-5714-be92-f1f2f26b4d7b','-','')),UNHEX(REPLACE('485d38ab-8a55-5116-8027-a265828fde61','-','')),'cardio',30,280,DATE_SUB(CURDATE(), INTERVAL 1 DAY)),
(UNHEX(REPLACE('053fb8af-fdb0-55af-8e18-1e448331bf1d','-','')),UNHEX(REPLACE('485d38ab-8a55-5116-8027-a265828fde61','-','')),'musculation',75,420,DATE_SUB(CURDATE(), INTERVAL 3 DAY)),
(UNHEX(REPLACE('dc8f16ce-19e1-59a1-ae36-ad92dc075d09','-','')),UNHEX(REPLACE('485d38ab-8a55-5116-8027-a265828fde61','-','')),'natation',45,400,DATE_SUB(CURDATE(), INTERVAL 5 DAY)),
(UNHEX(REPLACE('7080ac12-c8c3-5ed1-a077-fb6ea3b82c24','-','')),UNHEX(REPLACE('485d38ab-8a55-5116-8027-a265828fde61','-','')),'marche',40,NULL,DATE_SUB(CURDATE(), INTERVAL 8 DAY)),
(UNHEX(REPLACE('bef71465-491a-5be3-9f9a-e331cc0b5db6','-','')),UNHEX(REPLACE('485d38ab-8a55-5116-8027-a265828fde61','-','')),'musculation',60,360,DATE_SUB(CURDATE(), INTERVAL 10 DAY)),
(UNHEX(REPLACE('2fae6569-22a4-5060-a607-92489241d65d','-','')),UNHEX(REPLACE('485d38ab-8a55-5116-8027-a265828fde61','-','')),'cardio',25,240,DATE_SUB(CURDATE(), INTERVAL 13 DAY)),
(UNHEX(REPLACE('12e9363f-cb31-5501-bcac-e590b4b409fa','-','')),UNHEX(REPLACE('6be50cef-eb8e-5857-b475-2146805675e5','-','')),'cardio',35,300,DATE_SUB(CURDATE(), INTERVAL 0 DAY)),
(UNHEX(REPLACE('282f026b-ad0c-563c-aa51-2bcd2d17e1c8','-','')),UNHEX(REPLACE('6be50cef-eb8e-5857-b475-2146805675e5','-','')),'marche',50,180,DATE_SUB(CURDATE(), INTERVAL 2 DAY)),
(UNHEX(REPLACE('d1d264fa-c345-5a59-a4f5-cf0132de432d','-','')),UNHEX(REPLACE('6be50cef-eb8e-5857-b475-2146805675e5','-','')),'natation',30,250,DATE_SUB(CURDATE(), INTERVAL 6 DAY)),
(UNHEX(REPLACE('203de525-69ec-53bb-a128-e84cee683a7a','-','')),UNHEX(REPLACE('6be50cef-eb8e-5857-b475-2146805675e5','-','')),'cardio',20,NULL,DATE_SUB(CURDATE(), INTERVAL 9 DAY));

-- Repas (aujourd'hui et jours précédents)
INSERT INTO `meal` (`id_meal`,`user_id_meal`,`type_meal`,`date_meal`) VALUES
(UNHEX(REPLACE('2827530c-4a42-50af-8970-6135c5ad9d09','-','')),UNHEX(REPLACE('485d38ab-8a55-5116-8027-a265828fde61','-','')),'petit-déjeuner',DATE_SUB(CURDATE(), INTERVAL 0 DAY)),
(UNHEX(REPLACE('3c65fef5-3fc7-5bb8-b118-9d5580257342','-','')),UNHEX(REPLACE('485d38ab-8a55-5116-8027-a265828fde61','-','')),'déjeuner',DATE_SUB(CURDATE(), INTERVAL 0 DAY)),
(UNHEX(REPLACE('db4b3fea-eeb6-5a35-b612-abe2967b6b85','-','')),UNHEX(REPLACE('485d38ab-8a55-5116-8027-a265828fde61','-','')),'collation',DATE_SUB(CURDATE(), INTERVAL 0 DAY)),
(UNHEX(REPLACE('afe34d8f-5423-5979-907a-0829e260c72c','-','')),UNHEX(REPLACE('485d38ab-8a55-5116-8027-a265828fde61','-','')),'dîner',DATE_SUB(CURDATE(), INTERVAL 1 DAY)),
(UNHEX(REPLACE('0cd22393-fcb6-524e-b60b-a89efca7bf3f','-','')),UNHEX(REPLACE('485d38ab-8a55-5116-8027-a265828fde61','-','')),'petit-déjeuner',DATE_SUB(CURDATE(), INTERVAL 2 DAY)),
(UNHEX(REPLACE('34eaca99-f261-5dd2-adaf-a146a38f6baa','-','')),UNHEX(REPLACE('485d38ab-8a55-5116-8027-a265828fde61','-','')),'déjeuner',DATE_SUB(CURDATE(), INTERVAL 6 DAY)),
(UNHEX(REPLACE('dc6ca458-1d5e-5b49-9ea9-07c0c40c3f73','-','')),UNHEX(REPLACE('6be50cef-eb8e-5857-b475-2146805675e5','-','')),'petit-déjeuner',DATE_SUB(CURDATE(), INTERVAL 0 DAY)),
(UNHEX(REPLACE('701de7d4-3e31-5d80-8802-141b0d281539','-','')),UNHEX(REPLACE('6be50cef-eb8e-5857-b475-2146805675e5','-','')),'déjeuner',DATE_SUB(CURDATE(), INTERVAL 0 DAY)),
(UNHEX(REPLACE('b2220b35-8956-5b66-82ad-5e3a0992fda8','-','')),UNHEX(REPLACE('6be50cef-eb8e-5857-b475-2146805675e5','-','')),'dîner',DATE_SUB(CURDATE(), INTERVAL 3 DAY));

-- Aliments de chaque repas
INSERT INTO `meal_food` (`id_meal_food`,`meal_id_meal_food`,`food_id_meal_food`,`quantity_meal_food`,`unit_meal_food`) VALUES
(UNHEX(REPLACE('846b3e92-7c39-5d98-a05b-a1514e75c252','-','')),UNHEX(REPLACE('2827530c-4a42-50af-8970-6135c5ad9d09','-','')),UNHEX(REPLACE('09ebf200-26bd-558f-8814-d9debe5e1139','-','')),80,'g'),
(UNHEX(REPLACE('e8cba65d-3dbf-547d-a922-df39311ac315','-','')),UNHEX(REPLACE('2827530c-4a42-50af-8970-6135c5ad9d09','-','')),UNHEX(REPLACE('cadeaeca-8aff-5f42-a5f0-421424943e9d','-','')),250,'g'),
(UNHEX(REPLACE('d6a856b4-5b0b-580c-b7e6-1312e2cf461a','-','')),UNHEX(REPLACE('2827530c-4a42-50af-8970-6135c5ad9d09','-','')),UNHEX(REPLACE('80702494-06ce-5302-b961-2be560bc1e6d','-','')),1,'unité'),
(UNHEX(REPLACE('5d681941-97f0-5951-98e5-a46222861f6e','-','')),UNHEX(REPLACE('3c65fef5-3fc7-5bb8-b118-9d5580257342','-','')),UNHEX(REPLACE('b4b22b49-7273-5382-8b1b-f5c32b2bd914','-','')),200,'g'),
(UNHEX(REPLACE('56040a84-5759-5837-9243-c730f4160a51','-','')),UNHEX(REPLACE('3c65fef5-3fc7-5bb8-b118-9d5580257342','-','')),UNHEX(REPLACE('c9b8cb3b-7a02-52c6-a0d9-cb017769e34a','-','')),250,'g'),
(UNHEX(REPLACE('9bb384c1-1c2f-53c0-9f67-90748d753c52','-','')),UNHEX(REPLACE('3c65fef5-3fc7-5bb8-b118-9d5580257342','-','')),UNHEX(REPLACE('20f54704-a7b4-5158-9384-d34c226bc7c8','-','')),150,'g'),
(UNHEX(REPLACE('50c2e9bc-1155-52a4-b9bc-e23ef51235ff','-','')),UNHEX(REPLACE('db4b3fea-eeb6-5a35-b612-abe2967b6b85','-','')),UNHEX(REPLACE('91986eb5-eb91-5e95-81ca-22931f7267a1','-','')),1,'unité'),
(UNHEX(REPLACE('7398f675-319a-597d-ae48-b345803a8ad5','-','')),UNHEX(REPLACE('db4b3fea-eeb6-5a35-b612-abe2967b6b85','-','')),UNHEX(REPLACE('3c673f49-9c2c-5177-ab98-41fdc8cb4542','-','')),30,'g'),
(UNHEX(REPLACE('07e11abb-683c-5bec-9221-87b7fcf2eff8','-','')),UNHEX(REPLACE('afe34d8f-5423-5979-907a-0829e260c72c','-','')),UNHEX(REPLACE('44c3ba54-bacb-5d7d-bd8e-f7d364737694','-','')),180,'g'),
(UNHEX(REPLACE('b1cdb107-15b5-592b-b45b-830d842ede40','-','')),UNHEX(REPLACE('afe34d8f-5423-5979-907a-0829e260c72c','-','')),UNHEX(REPLACE('29a6d8e4-9e63-5095-8a21-7b51f15a66a3','-','')),2,'unité'),
(UNHEX(REPLACE('dc1c5b5b-3868-5728-80cb-104ba1574e4b','-','')),UNHEX(REPLACE('afe34d8f-5423-5979-907a-0829e260c72c','-','')),UNHEX(REPLACE('0bfe64ce-0e5a-5b26-9f5e-3bafd4c4140a','-','')),1,'unité'),
(UNHEX(REPLACE('ea46a067-d9cd-5668-8fa2-b1b2b1fd9f89','-','')),UNHEX(REPLACE('0cd22393-fcb6-524e-b60b-a89efca7bf3f','-','')),UNHEX(REPLACE('897d8431-0394-595b-bcde-73516f950bef','-','')),3,'unité'),
(UNHEX(REPLACE('6e95a43d-3241-5096-a937-971d12ffc2ff','-','')),UNHEX(REPLACE('0cd22393-fcb6-524e-b60b-a89efca7bf3f','-','')),UNHEX(REPLACE('6c30bda4-10a2-5bdb-a625-5c1bdf5f3709','-','')),2,'unité'),
(UNHEX(REPLACE('de39b2cb-550c-5cc5-9223-9fc2c302c31b','-','')),UNHEX(REPLACE('34eaca99-f261-5dd2-adaf-a146a38f6baa','-','')),UNHEX(REPLACE('c623e36e-8788-572c-856a-38b219848c45','-','')),1,'unité'),
(UNHEX(REPLACE('a2325441-dee2-588c-a30f-fb69b83d85d3','-','')),UNHEX(REPLACE('34eaca99-f261-5dd2-adaf-a146a38f6baa','-','')),UNHEX(REPLACE('9c6b7c4e-6f71-5aa4-bd22-f4062fa424f8','-','')),200,'g'),
(UNHEX(REPLACE('6d761986-91d5-54f0-a4f2-11295e7a6586','-','')),UNHEX(REPLACE('dc6ca458-1d5e-5b49-9ea9-07c0c40c3f73','-','')),UNHEX(REPLACE('520175ce-5d36-51b9-805a-c9ecf2ce7057','-','')),1,'unité'),
(UNHEX(REPLACE('5738ed75-74a6-51ab-90bc-3665c8049f47','-','')),UNHEX(REPLACE('dc6ca458-1d5e-5b49-9ea9-07c0c40c3f73','-','')),UNHEX(REPLACE('ab4184a6-983e-5961-8b45-a6571fb0c478','-','')),1,'unité'),
(UNHEX(REPLACE('955f2f4d-1f26-5099-ac3d-c66616ee99d5','-','')),UNHEX(REPLACE('701de7d4-3e31-5d80-8802-141b0d281539','-','')),UNHEX(REPLACE('ae0a53ee-a125-50f2-ae23-2e769f41f819','-','')),200,'g'),
(UNHEX(REPLACE('b773f285-bad4-5d00-9429-d770e2b7eced','-','')),UNHEX(REPLACE('701de7d4-3e31-5d80-8802-141b0d281539','-','')),UNHEX(REPLACE('c3e83ba4-db5f-5d4a-8a96-37649d1d95c6','-','')),1,'unité'),
(UNHEX(REPLACE('7ade5f70-ed1d-54ef-895c-bab397f2d034','-','')),UNHEX(REPLACE('701de7d4-3e31-5d80-8802-141b0d281539','-','')),UNHEX(REPLACE('0bfe64ce-0e5a-5b26-9f5e-3bafd4c4140a','-','')),1,'unité'),
(UNHEX(REPLACE('3d8e1361-1eac-5fb0-9edf-1053a1cb3c60','-','')),UNHEX(REPLACE('b2220b35-8956-5b66-82ad-5e3a0992fda8','-','')),UNHEX(REPLACE('579e9e6f-4437-5c00-b915-b996c11b3e70','-','')),200,'g'),
(UNHEX(REPLACE('a15b5c26-b18b-5552-a4ff-ecdc3d0df483','-','')),UNHEX(REPLACE('b2220b35-8956-5b66-82ad-5e3a0992fda8','-','')),UNHEX(REPLACE('20f54704-a7b4-5158-9384-d34c226bc7c8','-','')),200,'g');
