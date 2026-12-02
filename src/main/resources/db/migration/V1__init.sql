-- =====================================================================
-- V1: Initial schema for MealPlannerApp
-- =====================================================================


-- ---------------------------------------------------------------------
-- Users
-- ---------------------------------------------------------------------

CREATE TABLE user (
                      id          BIGINT        NOT NULL AUTO_INCREMENT,
                      auth_id     VARCHAR(255)  NOT NULL,
                      username    VARCHAR(255)  NOT NULL,
                      nickname    VARCHAR(50),
                      birth_date  DATE,
                      height      DECIMAL(5,2),
                      sex         ENUM('FEMALE','MALE'),
                      gender      ENUM('ENBY','FEMALE','MALE'),

                      CONSTRAINT pk_user          PRIMARY KEY (id),
                      CONSTRAINT uk_user_auth_id  UNIQUE (auth_id),
                      CONSTRAINT uk_user_username UNIQUE (username)
) ENGINE=InnoDB;


-- ---------------------------------------------------------------------
-- Foods
-- ---------------------------------------------------------------------

CREATE TABLE food (
                      id                 BIGINT        NOT NULL AUTO_INCREMENT,
                      name               VARCHAR(50)   NOT NULL,
                      brand              VARCHAR(20),
                      calories_per_100g  DECIMAL(6,2)  NOT NULL,
                      protein_per_100g   DECIMAL(6,2)  NOT NULL,
                      carbs_per_100g     DECIMAL(6,2)  NOT NULL,
                      fat_per_100g       DECIMAL(6,2)  NOT NULL,
                      fiber_per_100g     DECIMAL(6,2)  NOT NULL,
                      edible_ratio       DECIMAL(3,2)  NOT NULL,
                      user_id            BIGINT        NOT NULL,

                      CONSTRAINT pk_food      PRIMARY KEY (id),
                      CONSTRAINT fk_food_user FOREIGN KEY (user_id) REFERENCES user (id)
) ENGINE=InnoDB;

-- @ElementCollection: units a food can be measured in
CREATE TABLE reference_unit (
                                food_id  BIGINT        NOT NULL,
                                name     VARCHAR(10)   NOT NULL,
                                grams    DECIMAL(6,2)  NOT NULL,

                                CONSTRAINT UniqueUnitNamePerFood  UNIQUE (food_id, name),
                                CONSTRAINT fk_reference_unit_food FOREIGN KEY (food_id) REFERENCES food (id)
) ENGINE=InnoDB;

-- @ElementCollection: where a food is bought and at what price
CREATE TABLE vendor_data (
                             food_id         BIGINT        NOT NULL,
                             name            VARCHAR(10)   NOT NULL,
                             purchase_grams  DECIMAL(6,2)  NOT NULL,
                             purchase_price  DECIMAL(5,2)  NOT NULL,

                             CONSTRAINT UniqueVendorNamePerFood UNIQUE (food_id, name),
                             CONSTRAINT fk_vendor_data_food     FOREIGN KEY (food_id) REFERENCES food (id)
) ENGINE=InnoDB;


-- ---------------------------------------------------------------------
-- Exercises
-- ---------------------------------------------------------------------

CREATE TABLE exercise (
                          id       BIGINT       NOT NULL AUTO_INCREMENT,
                          name     VARCHAR(50)  NOT NULL,
                          user_id  BIGINT       NOT NULL,

                          CONSTRAINT pk_exercise      PRIMARY KEY (id),
                          CONSTRAINT fk_exercise_user FOREIGN KEY (user_id) REFERENCES user (id)
) ENGINE=InnoDB;

-- @ElementCollection: effort levels and their burn rates per exercise
CREATE TABLE effort_level (
                              exercise_id  BIGINT        NOT NULL,
                              name         VARCHAR(10)   NOT NULL,
                              burn_rate    DECIMAL(5,2)  NOT NULL,

                              CONSTRAINT UniqueLevelNamePerExercise UNIQUE (exercise_id, name),
                              CONSTRAINT fk_effort_level_exercise   FOREIGN KEY (exercise_id) REFERENCES exercise (id)
) ENGINE=InnoDB;


-- ---------------------------------------------------------------------
-- Plans and days
-- ---------------------------------------------------------------------

CREATE TABLE plan (
                      id                   BIGINT        NOT NULL AUTO_INCREMENT,
                      name                 VARCHAR(50)   NOT NULL,
                      start_weight         DECIMAL(5,2)  NOT NULL,
                      desired_weight_loss  DECIMAL(3,2)  NOT NULL,
                      activity_level       ENUM('ACTIVE','INTENSE','LIGHT','MODERATE','SEDENTARY') NOT NULL,
                      protein_ratio        DECIMAL(3,2)  NOT NULL,
                      carbs_ratio          DECIMAL(3,2)  NOT NULL,
                      fat_ratio            DECIMAL(3,2)  NOT NULL,
                      target_calories      DECIMAL(8,2)  NOT NULL,
                      target_protein       DECIMAL(6,2)  NOT NULL,
                      target_carbs         DECIMAL(6,2)  NOT NULL,
                      target_fat           DECIMAL(6,2)  NOT NULL,
                      user_id              BIGINT        NOT NULL,

                      CONSTRAINT pk_plan      PRIMARY KEY (id),
                      CONSTRAINT fk_plan_user FOREIGN KEY (user_id) REFERENCES user (id)
) ENGINE=InnoDB;

CREATE TABLE day (
                     id               BIGINT        NOT NULL AUTO_INCREMENT,
                     position         INTEGER       NOT NULL,
                     target_calories  DECIMAL(6,2)  NOT NULL,
                     target_protein   DECIMAL(5,2)  NOT NULL,
                     target_carbs     DECIMAL(5,2)  NOT NULL,
                     target_fat       DECIMAL(5,2)  NOT NULL,
                     target_fiber     DECIMAL(4,2)  NOT NULL,
                     plan_id          BIGINT        NOT NULL,

                     CONSTRAINT pk_day             PRIMARY KEY (id),
                     CONSTRAINT UniqueIndexPerPlan UNIQUE (plan_id, position),
                     CONSTRAINT fk_day_plan        FOREIGN KEY (plan_id) REFERENCES plan (id)
) ENGINE=InnoDB;


-- ---------------------------------------------------------------------
-- Entries (JOINED inheritance: entry -> food_entry / exercise_entry)
-- ---------------------------------------------------------------------

CREATE TABLE entry (
                       id        BIGINT        NOT NULL AUTO_INCREMENT,
                       name      VARCHAR(75)   NOT NULL,
                       category  TINYINT       NOT NULL,  -- ordinal enum, used for sorting
                       position  INTEGER       NOT NULL,
                       calories  DECIMAL(6,2)  NOT NULL,
                       protein   DECIMAL(5,2)  NOT NULL,
                       carbs     DECIMAL(5,2)  NOT NULL,
                       fat       DECIMAL(5,2)  NOT NULL,
                       fiber     DECIMAL(4,2)  NOT NULL,
                       price     DECIMAL(5,2)  NOT NULL,
                       day_id    BIGINT        NOT NULL,

                       CONSTRAINT pk_entry                        PRIMARY KEY (id),
                       CONSTRAINT ck_entry_category               CHECK (category BETWEEN 0 AND 4),
                       CONSTRAINT UniquePositionPerDayAndCategory UNIQUE (day_id, category, position),
                       CONSTRAINT fk_entry_day                    FOREIGN KEY (day_id) REFERENCES day (id)
) ENGINE=InnoDB;

CREATE TABLE food_entry (
                            id             BIGINT        NOT NULL,
                            grams          DECIMAL(6,2)  NOT NULL,
                            unit_name      VARCHAR(10),
                            unit_quantity  DECIMAL(6,2),
                            vendor_name    VARCHAR(10),
                            food_id        BIGINT,

                            CONSTRAINT pk_food_entry       PRIMARY KEY (id),
                            CONSTRAINT fk_food_entry_entry FOREIGN KEY (id)      REFERENCES entry (id),
                            CONSTRAINT fk_food_entry_food  FOREIGN KEY (food_id) REFERENCES food (id) ON DELETE SET NULL
) ENGINE=InnoDB;

CREATE TABLE exercise_entry (
                                id           BIGINT        NOT NULL,
                                duration     DECIMAL(5,2)  NOT NULL,
                                level_name   VARCHAR(10),
                                exercise_id  BIGINT,

                                CONSTRAINT pk_exercise_entry          PRIMARY KEY (id),
                                CONSTRAINT fk_exercise_entry_entry    FOREIGN KEY (id)          REFERENCES entry (id),
                                CONSTRAINT fk_exercise_entry_exercise FOREIGN KEY (exercise_id) REFERENCES exercise (id) ON DELETE SET NULL
) ENGINE=InnoDB;