-- Run this script to update database schema for the enhancements
ALTER TABLE recommendation_preferences
    ADD COLUMN IF NOT EXISTS Age INT NULL,
    ADD COLUMN IF NOT EXISTS Height DOUBLE NULL,
    ADD COLUMN IF NOT EXISTS Weight DOUBLE NULL,
    ADD COLUMN IF NOT EXISTS Gender VARCHAR(10) NULL;

ALTER TABLE recipe
    ADD COLUMN IF NOT EXISTS verificationFeedback VARCHAR(255) NULL;
