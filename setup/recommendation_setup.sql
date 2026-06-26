-- Run this once before using recipe recommendations.
-- These columns let each recipe match against user preferences.

ALTER TABLE recipe
    ADD COLUMN IF NOT EXISTS DietaryGoal VARCHAR(50) NULL,
    ADD COLUMN IF NOT EXISTS PreferenceType VARCHAR(50) NULL,
    ADD COLUMN IF NOT EXISTS PreferredCuisine VARCHAR(50) NULL,
    ADD COLUMN IF NOT EXISTS MealType VARCHAR(50) NULL;

CREATE TABLE IF NOT EXISTS recommendation_preferences (
    PreferenceID INT AUTO_INCREMENT PRIMARY KEY,
    UserID VARCHAR(50) NOT NULL,
    DietaryGoal VARCHAR(50),
    PreferenceType VARCHAR(50),
    PreferredCuisine VARCHAR(50),
    MealType VARCHAR(50),
    Allergies VARCHAR(255),
    ActivityLevel VARCHAR(50)
);

-- Example recipe tagging:
-- UPDATE recipe
-- SET DietaryGoal = 'Weight Loss',
--     PreferenceType = 'Halal',
--     PreferredCuisine = 'Malaysian',
--     MealType = 'Lunch'
-- WHERE recipeID = 1;
