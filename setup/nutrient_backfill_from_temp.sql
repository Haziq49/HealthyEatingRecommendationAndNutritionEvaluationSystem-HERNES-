-- Backfill ingredientnutrients from temp_myfcd + ingredient_mapping
-- Run this in database: pita

USE pita;

-- Optional: normalize ingredient.normalized_name for better matching
UPDATE ingredient
SET normalized_name = LOWER(TRIM(IngredientName))
WHERE normalized_name IS NULL OR TRIM(normalized_name) = '';

-- Optional: explicit known alias mapping
-- Helps ingredients like "laksa" map to a specific MyFCD row.
INSERT INTO ingredient_mapping (ingredient_name, mapped_food_name)
SELECT 'laksa', 'laksa sarawak'
WHERE NOT EXISTS (
    SELECT 1
    FROM ingredient_mapping
    WHERE LOWER(TRIM(ingredient_name)) = 'laksa'
      AND LOWER(TRIM(mapped_food_name)) = 'laksa sarawak'
);

-- Energy (SubNutrientID = 1)
INSERT INTO ingredientnutrients (IngredientID, SubNutrientID, value_per_100g)
SELECT
    i.IngredientID,
    1,
    MAX(t.energy) AS value_per_100g
FROM ingredient i
LEFT JOIN ingredient_mapping im
       ON LOWER(TRIM(im.ingredient_name)) = LOWER(TRIM(i.IngredientName))
       OR LOWER(TRIM(im.ingredient_name)) = LOWER(TRIM(i.normalized_name))
       OR LOWER(TRIM(im.mapped_food_name)) = LOWER(TRIM(i.IngredientName))
       OR LOWER(TRIM(im.mapped_food_name)) = LOWER(TRIM(i.normalized_name))
LEFT JOIN temp_myfcd t
       ON LOWER(TRIM(t.food_name)) <> 'food_name'
      AND (
           LOWER(TRIM(t.food_name)) = LOWER(TRIM(i.IngredientName))
        OR LOWER(TRIM(t.food_name)) = LOWER(TRIM(i.normalized_name))
        OR LOWER(TRIM(t.food_name)) = LOWER(TRIM(im.mapped_food_name))
        OR LOWER(TRIM(t.food_name)) LIKE CONCAT('%', LOWER(TRIM(i.IngredientName)), '%')
        OR LOWER(TRIM(t.food_name)) LIKE CONCAT('%', LOWER(TRIM(i.normalized_name)), '%')
        OR LOWER(TRIM(t.food_name)) LIKE CONCAT('%', LOWER(TRIM(im.mapped_food_name)), '%')
      )
GROUP BY i.IngredientID
HAVING MAX(t.energy) IS NOT NULL
ON DUPLICATE KEY UPDATE value_per_100g = VALUES(value_per_100g);

-- Protein (SubNutrientID = 2)
INSERT INTO ingredientnutrients (IngredientID, SubNutrientID, value_per_100g)
SELECT
    i.IngredientID,
    2,
    MAX(t.protein) AS value_per_100g
FROM ingredient i
LEFT JOIN ingredient_mapping im
       ON LOWER(TRIM(im.ingredient_name)) = LOWER(TRIM(i.IngredientName))
       OR LOWER(TRIM(im.ingredient_name)) = LOWER(TRIM(i.normalized_name))
       OR LOWER(TRIM(im.mapped_food_name)) = LOWER(TRIM(i.IngredientName))
       OR LOWER(TRIM(im.mapped_food_name)) = LOWER(TRIM(i.normalized_name))
LEFT JOIN temp_myfcd t
       ON LOWER(TRIM(t.food_name)) <> 'food_name'
      AND (
           LOWER(TRIM(t.food_name)) = LOWER(TRIM(i.IngredientName))
        OR LOWER(TRIM(t.food_name)) = LOWER(TRIM(i.normalized_name))
        OR LOWER(TRIM(t.food_name)) = LOWER(TRIM(im.mapped_food_name))
        OR LOWER(TRIM(t.food_name)) LIKE CONCAT('%', LOWER(TRIM(i.IngredientName)), '%')
        OR LOWER(TRIM(t.food_name)) LIKE CONCAT('%', LOWER(TRIM(i.normalized_name)), '%')
        OR LOWER(TRIM(t.food_name)) LIKE CONCAT('%', LOWER(TRIM(im.mapped_food_name)), '%')
      )
GROUP BY i.IngredientID
HAVING MAX(t.protein) IS NOT NULL
ON DUPLICATE KEY UPDATE value_per_100g = VALUES(value_per_100g);

-- Fat (SubNutrientID = 3)
INSERT INTO ingredientnutrients (IngredientID, SubNutrientID, value_per_100g)
SELECT
    i.IngredientID,
    3,
    MAX(t.fat) AS value_per_100g
FROM ingredient i
LEFT JOIN ingredient_mapping im
       ON LOWER(TRIM(im.ingredient_name)) = LOWER(TRIM(i.IngredientName))
       OR LOWER(TRIM(im.ingredient_name)) = LOWER(TRIM(i.normalized_name))
       OR LOWER(TRIM(im.mapped_food_name)) = LOWER(TRIM(i.IngredientName))
       OR LOWER(TRIM(im.mapped_food_name)) = LOWER(TRIM(i.normalized_name))
LEFT JOIN temp_myfcd t
       ON LOWER(TRIM(t.food_name)) <> 'food_name'
      AND (
           LOWER(TRIM(t.food_name)) = LOWER(TRIM(i.IngredientName))
        OR LOWER(TRIM(t.food_name)) = LOWER(TRIM(i.normalized_name))
        OR LOWER(TRIM(t.food_name)) = LOWER(TRIM(im.mapped_food_name))
        OR LOWER(TRIM(t.food_name)) LIKE CONCAT('%', LOWER(TRIM(i.IngredientName)), '%')
        OR LOWER(TRIM(t.food_name)) LIKE CONCAT('%', LOWER(TRIM(i.normalized_name)), '%')
        OR LOWER(TRIM(t.food_name)) LIKE CONCAT('%', LOWER(TRIM(im.mapped_food_name)), '%')
      )
GROUP BY i.IngredientID
HAVING MAX(t.fat) IS NOT NULL
ON DUPLICATE KEY UPDATE value_per_100g = VALUES(value_per_100g);

-- Carbohydrate (SubNutrientID = 4)
INSERT INTO ingredientnutrients (IngredientID, SubNutrientID, value_per_100g)
SELECT
    i.IngredientID,
    4,
    MAX(t.carbs) AS value_per_100g
FROM ingredient i
LEFT JOIN ingredient_mapping im
       ON LOWER(TRIM(im.ingredient_name)) = LOWER(TRIM(i.IngredientName))
       OR LOWER(TRIM(im.ingredient_name)) = LOWER(TRIM(i.normalized_name))
       OR LOWER(TRIM(im.mapped_food_name)) = LOWER(TRIM(i.IngredientName))
       OR LOWER(TRIM(im.mapped_food_name)) = LOWER(TRIM(i.normalized_name))
LEFT JOIN temp_myfcd t
       ON LOWER(TRIM(t.food_name)) <> 'food_name'
      AND (
           LOWER(TRIM(t.food_name)) = LOWER(TRIM(i.IngredientName))
        OR LOWER(TRIM(t.food_name)) = LOWER(TRIM(i.normalized_name))
        OR LOWER(TRIM(t.food_name)) = LOWER(TRIM(im.mapped_food_name))
        OR LOWER(TRIM(t.food_name)) LIKE CONCAT('%', LOWER(TRIM(i.IngredientName)), '%')
        OR LOWER(TRIM(t.food_name)) LIKE CONCAT('%', LOWER(TRIM(i.normalized_name)), '%')
        OR LOWER(TRIM(t.food_name)) LIKE CONCAT('%', LOWER(TRIM(im.mapped_food_name)), '%')
      )
GROUP BY i.IngredientID
HAVING MAX(t.carbs) IS NOT NULL
ON DUPLICATE KEY UPDATE value_per_100g = VALUES(value_per_100g);

-- Diagnostic 1: ingredients still without all 4 nutrient rows
SELECT
    i.IngredientID,
    i.IngredientName
FROM ingredient i
LEFT JOIN ingredientnutrients e ON e.IngredientID = i.IngredientID AND e.SubNutrientID = 1
LEFT JOIN ingredientnutrients p ON p.IngredientID = i.IngredientID AND p.SubNutrientID = 2
LEFT JOIN ingredientnutrients f ON f.IngredientID = i.IngredientID AND f.SubNutrientID = 3
LEFT JOIN ingredientnutrients c ON c.IngredientID = i.IngredientID AND c.SubNutrientID = 4
WHERE e.IngredientID IS NULL
   OR p.IngredientID IS NULL
   OR f.IngredientID IS NULL
   OR c.IngredientID IS NULL
ORDER BY i.IngredientName;

-- Diagnostic 2: ingredient links per recipe (useful if UI still reports no ingredient/nutrient)
SELECT
    r.recipeID,
    r.RecipeName,
    i.IngredientName,
    ri.Quantity,
    ri.Unit
FROM recipe r
JOIN recipeingredient ri ON ri.RecipeID = r.recipeID
JOIN ingredient i ON i.IngredientID = ri.IngredientID
ORDER BY r.recipeID, i.IngredientName;
