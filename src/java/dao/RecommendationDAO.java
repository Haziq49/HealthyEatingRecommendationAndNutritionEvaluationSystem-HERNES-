package dao;

import java.sql.Connection;
import java.sql.PreparedStatement;
import java.sql.ResultSet;
import java.sql.SQLException;
import java.util.ArrayList;
import java.util.List;
import model.Recipe;
import util.DBConnection;

public class RecommendationDAO {

    public List<Recipe> getRecommendedRecipes(String userID) {
        List<Recipe> recipes = new ArrayList<>();

        String scoreSql =
                "(CASE WHEN TRIM(COALESCE(p.DietaryGoal, '')) <> '' "
              + "AND LOWER(TRIM(COALESCE(r.DietaryGoal, ''))) = LOWER(TRIM(p.DietaryGoal)) THEN 30 ELSE 0 END + "
              + "CASE WHEN TRIM(COALESCE(p.PreferenceType, '')) <> '' "
              + "AND LOWER(TRIM(COALESCE(r.PreferenceType, ''))) = LOWER(TRIM(p.PreferenceType)) THEN 25 ELSE 0 END + "
              + "CASE WHEN TRIM(COALESCE(p.PreferredCuisine, '')) <> '' "
              + "AND LOWER(TRIM(COALESCE(r.PreferredCuisine, ''))) = LOWER(TRIM(p.PreferredCuisine)) THEN 20 ELSE 0 END + "
              + "CASE WHEN TRIM(COALESCE(p.MealType, '')) <> '' "
              + "AND LOWER(TRIM(COALESCE(r.MealType, ''))) = LOWER(TRIM(p.MealType)) THEN 15 ELSE 0 END)";

        String sql =
                "SELECT r.recipeID, r.RecipeName, r.Instructions, "
              + "r.DietaryGoal, r.PreferenceType, r.PreferredCuisine, r.MealType, "
              + scoreSql + " AS matchScore "
              + "FROM recipe r "
              + "JOIN recommendation_preferences p ON p.UserID = ? "
              + "WHERE p.PreferenceID = ("
              + "    SELECT MAX(p2.PreferenceID) "
              + "    FROM recommendation_preferences p2 "
              + "    WHERE p2.UserID = ?"
              + ") "
              + "AND NOT EXISTS ("
              + "    SELECT 1 "
              + "    FROM recipeingredient ri "
              + "    JOIN ingredient i ON i.IngredientID = ri.IngredientID "
              + "    WHERE ri.RecipeID = r.recipeID "
              + "    AND TRIM(COALESCE(p.Allergies, '')) <> '' "
              + "    AND LOWER(p.Allergies) LIKE CONCAT('%', LOWER(i.IngredientName), '%')"
              + ") "
              + "HAVING matchScore > 0 "
              + "ORDER BY matchScore DESC, r.recipeID DESC "
              + "LIMIT 10";

        try (Connection conn = DBConnection.getConnection();
             PreparedStatement ps = conn.prepareStatement(sql)) {

            ps.setString(1, userID);
            ps.setString(2, userID);

            try (ResultSet rs = ps.executeQuery()) {
                while (rs.next()) {
                    Recipe recipe = new Recipe();
                    recipe.setRecipeID(rs.getInt("recipeID"));
                    recipe.setRecipeName(rs.getString("RecipeName"));
                    recipe.setInstruction(rs.getString("Instructions"));
                    recipe.setDietaryGoal(rs.getString("DietaryGoal"));
                    recipe.setPreferenceType(rs.getString("PreferenceType"));
                    recipe.setPreferredCuisine(rs.getString("PreferredCuisine"));
                    recipe.setMealType(rs.getString("MealType"));
                    recipe.setMatchScore(rs.getInt("matchScore"));
                    recipes.add(recipe);
                }
            }
        } catch (SQLException e) {
            e.printStackTrace();
        }

        return recipes;
    }
}
